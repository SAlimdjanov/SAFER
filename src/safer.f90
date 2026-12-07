! Project:     SAFER - Safety Analysis Framework for Engineering Reactors
!
! File:        safer.f90
!
! Author:      Sean S. Alimdjanov, B.Eng.
! Created:     2026-06-12
! Updated:     2026-12-07
!
! Version:     v0.1.0
!
! Brief:       Initializes and runs SAFER, a reactor safety analysis framework. The
!              current version is capable of solving a BWR single-channel
!              thermal-hydraulics model, with planned expansion to kinetics, fuel
!              performance, and coupled reactor safety analysis.
!
! Disclaimer:  For educational and research use only. Not for licensing or
!              safety-critical reactor analysis.

program safer

    use core_types, only: dp, convergence
    use safer_utils, only: get_path
    use th_types, only: solution_grid, pipe_geometry, boundary_conditions, fluid_props
    use th_initialize, only: init_pressure
    use th_solvers, only: solver_u_star
    use read_inputs, only: read_deck
    use generate_outputs, only: write_report

    implicit none

    type(solution_grid) :: grid
    type(pipe_geometry) :: geometry
    type(fluid_props) :: props
    type(boundary_conditions) :: bc
    type(convergence) :: controls
    character(:), allocatable :: deck_path, report_path
    integer :: n_nodes

    if (command_argument_count() /= 2) &
        error stop 'Usage: ./safer INPUT.inp OUTPUT.txt'

    deck_path = get_path(1)
    report_path = get_path(2)

    call read_deck(deck_path, n_nodes, geometry, bc, props, controls)
    call init_pressure(grid, geometry, bc, n_nodes)

    grid%u = 0.0_dp

    if (bc%reverse_flow) grid%p_star(2) = bc%p_in + 5.0_dp

    call solver_u_star(grid, geometry, props, controls)
    call write_report(report_path, deck_path, grid, geometry, bc, props, controls)

    write (*, '(a)') 'Report written to '//report_path
    if (.not. controls%achieved) error stop 'Velocity prediction did not converge'

end program safer
