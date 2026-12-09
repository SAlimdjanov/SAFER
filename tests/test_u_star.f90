! File:        test_u_star.f90
!
! Author:      Sean S. Alimdjanov, B.Eng.
! Created:     2026-12-09
! Updated:     2026-12-09
!
! Version:     v0.1.0
!
! Brief:       Horizontal fully-developed laminar flow with Bernoulli equation, to test the initial
!              build of the u* solver.

program test_u_star

    use core_types, only: dp
    use th_types, only: th_case, solution_grid
    use th_calculations, only: pipe_area, hagen_poiseuille_velocity
    use th_driver, only: th_run_case

    implicit none

    real(dp), parameter :: solver_tol = 1.0e-10_dp
    real(dp), parameter :: velocity_atol = 1.0e-9_dp
    type(th_case) :: case_input
    type(solution_grid) :: grid
    real(dp) :: delta_p, flow_resistance, u_ref, max_u_error
    real(dp) :: max_dp_error

    case_input%solver = 'u_star'
    case_input%n_nodes = 25
    case_input%geometry%length = 4.0_dp
    case_input%geometry%diameter = 0.012_dp
    case_input%geometry%area = pipe_area(case_input%geometry%diameter)
    case_input%geometry%axial_gravity = 0.0_dp
    case_input%props%rho = 1000.0_dp
    case_input%props%mu = 0.001_dp
    case_input%bc%p_in = 100010.0_dp
    case_input%bc%p_out = 100000.0_dp
    case_input%bc%reverse_flow = .false.
    case_input%controls%u_relax = 0.5_dp
    case_input%controls%tol = solver_tol
    case_input%controls%max_iters = 500

    call th_run_case(case_input, grid)
    if (.not. case_input%controls%is_converged) error stop 'Solver did not converge'

    delta_p = case_input%bc%p_in - case_input%bc%p_out
    flow_resistance = 32.0_dp*case_input%props%mu*case_input%geometry%length/ &
                 case_input%geometry%diameter**2
    u_ref = delta_p/flow_resistance

    max_u_error = maxval(abs(grid%u - u_ref))
    max_dp_error = maxval(abs(delta_p - flow_resistance*grid%u))

    write (*, '(a,es12.4,a)') 'Reference velocity =', u_ref, ' m/s'
    write (*, '(a,es12.4,a)') 'Maximum face velocity error =', max_u_error, ' m/s'
    write (*, '(a,es12.4,a)') 'Maximum equivalent pressure loss error =', max_dp_error, ' Pa'

    if (max_u_error > velocity_atol) &
        error stop 'Face velocity does not match the laminar pipe flow solution'

    write (*, '(a)') 'PASS: u_star horizontal laminar pipe flow'

end program test_u_star
