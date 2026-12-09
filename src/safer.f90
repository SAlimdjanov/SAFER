! Project:     SAFER - Safety Analysis Framework for Engineering Reactors
!
! File:        safer.f90
!
! Author:      Sean S. Alimdjanov, B.Eng.
! Created:     2026-06-12
! Updated:     2026-12-09
!
! Version:     v0.1.0
!
! Brief:       Initializes and runs SAFER, a reactor safety analysis framework. The current version
!              is capable of solving for a steady 1D velocity profile, given an inlet and outlet
!              pressure.
!
! Disclaimer:  For educational and research use only. Not for licensing or critical reactor safety
!              analyses.

program safer

    use, intrinsic :: iso_fortran_env, only: error_unit

    use safer_utils, only: get_path
    use th_types, only: solution_grid, th_case
    use th_driver, only: th_run_case
    use read_inputs, only: read_modules, read_deck
    use generate_outputs, only: write_report

    implicit none

    character(:), allocatable :: deck_path, report_path, modules

    if (command_argument_count() /= 2) &
        error stop 'Usage: ./safer INPUT.inp OUTPUT.txt'

    deck_path = get_path(1)
    report_path = get_path(2)

    call read_modules(deck_path, modules)

    select case (modules)
    case ('thermal_hydraulics')
        block
            type(solution_grid) :: grid
            type(th_case) :: case_input

            call read_deck(deck_path, case_input)
            call th_run_case(case_input, grid)
            call write_report(report_path, deck_path, grid, case_input%geometry, &
                              case_input%bc, case_input%props, case_input%controls)

            write (*, '(a)') 'Report written to '//report_path
            if (.not. case_input%controls%is_converged) error stop 'Program did not converge'
        end block

    case default
        write (error_unit, '(a)') 'Unknown module(s): "'//modules//'"'
        error stop 1
    end select

end program safer
