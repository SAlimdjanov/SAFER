! File:        th_driver.f90
!
! Author:      Sean S. Alimdjanov, B.Eng.
! Created:     2026-12-09
! Updated:     2026-12-09
!
! Version:     v0.1.0
!
! Brief:       Runs the thermal-hydraulics solver selected in the input deck.

module th_driver

    use, intrinsic :: iso_fortran_env, only: error_unit

    use core_types, only: dp
    use th_types, only: th_case, solution_grid
    use th_initialize, only: init_pressure
    use th_solvers, only: solver_u_star

    implicit none

    private
    public :: th_run_case

contains

    subroutine th_run_case(case_input, grid)
        type(th_case), intent(inout) :: case_input
        type(solution_grid), intent(out) :: grid

        select case (case_input%solver)
        case ('u_star')
            call init_pressure(grid, case_input%geometry, case_input%bc, case_input%n_nodes)
            grid%u = 0.0_dp
            if (case_input%bc%reverse_flow) grid%p_star(2) = case_input%bc%p_in + 5.0_dp
            call solver_u_star(grid, case_input%geometry, case_input%props, case_input%controls)
        case default
            write (error_unit, '(a)') 'Unknown solver: "'//case_input%solver//'"'
            error stop 1
        end select
    end subroutine th_run_case

end module th_driver
