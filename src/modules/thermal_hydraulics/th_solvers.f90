! File:        th_solvers.f90
!
! Author:      Sean S. Alimdjanov, B.Eng.
! Created:     2026-06-12
! Updated:     2026-12-09
!
! Version:     v0.1.0
!
! Brief:       Contains code for the various solvers implemented in the TH module.

module th_solvers

    use, intrinsic :: ieee_arithmetic, only: ieee_is_finite

    use core_types, only: dp, sim_controls
    use core_math, only: solve_tridiagonal
    use th_types, only: solution_grid, pipe_geometry, fluid_props, boundary_conditions
    use th_initialize, only: init_momentum
    use th_closures, only: laminar_wall_drag_coeff

    implicit none

    private :: momentum_residual
    public :: solver_u_star

contains

    subroutine solver_u_star(grid, geometry, props, controls)
        type(solution_grid), intent(inout) :: grid
        type(pipe_geometry), intent(in) :: geometry
        type(fluid_props), intent(in) :: props
        type(sim_controls), intent(inout) :: controls

        real(dp) :: a_prev(grid%n_centers), diag(grid%n_centers)
        real(dp) :: a_next(grid%n_centers), rhs(grid%n_centers)
        real(dp) :: u_candidate(grid%n_centers)
        real(dp) :: update_error, momentum_error, momentum_rhs_scale, wall_drag
        integer :: n

        n = grid%n_centers
        wall_drag = laminar_wall_drag_coeff(props%mu, geometry%diameter)
        controls%is_converged = .false.
        controls%iter_count = 0

        do while (controls%iter_count < controls%max_iters)
            controls%iter_count = controls%iter_count + 1

            call init_momentum(grid, geometry, props%rho, props%mu, geometry%axial_gravity, &
                               a_prev, diag, a_next, rhs)
            momentum_rhs_scale = max(maxval(abs(rhs)), wall_drag*controls%tol)

            call solve_tridiagonal(a_prev, diag, a_next, rhs, u_candidate)
            if (.not. all(ieee_is_finite(u_candidate))) return

            update_error = maxval(abs(u_candidate - grid%u))
            grid%u = controls%u_relax*u_candidate + (1.0_dp - controls%u_relax)*grid%u

            if (update_error > controls%tol) cycle

            call init_momentum(grid, geometry, props%rho, props%mu, geometry%axial_gravity, &
                               a_prev, diag, a_next, rhs)
            momentum_error = momentum_residual(grid%u, a_prev, a_next, rhs, wall_drag)

            if (momentum_error <= 1.0e-9_dp*momentum_rhs_scale + wall_drag*controls%tol) then
                controls%is_converged = .true.
                return
            end if
        end do

    end subroutine solver_u_star

    pure function momentum_residual(u, a_prev, a_next, rhs, wall_drag) result(norm)
        real(dp), intent(in) :: u(:), a_prev(:), a_next(:), rhs(:), wall_drag
        real(dp) :: norm, residual(size(u))
        integer :: n

        n = size(u)
        residual = wall_drag*u - rhs
        residual(2:) = residual(2:) + a_prev(2:)*(u(:n - 1) - u(2:))
        residual(:n - 1) = residual(:n - 1) + a_next(:n - 1)*(u(2:) - u(:n - 1))
        norm = maxval(abs(residual))
    end function momentum_residual

end module th_solvers
