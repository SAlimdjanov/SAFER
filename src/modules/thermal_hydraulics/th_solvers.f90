! File:        th_solvers.f90
!
! Author:      Sean S. Alimdjanov, B.Eng.
! Created:     2026-06-12
! Updated:     2026-12-07
!
! Version:     v0.1.0
!
! Brief:       Contains code for the various solvers implemented in the TH module.

module th_solvers

    use, intrinsic :: ieee_arithmetic, only: ieee_is_finite
    use core_types, only: dp, convergence
    use th_types, only: solution_grid, pipe_geometry, fluid_props, boundary_conditions
    use th_initialize, only: init_momentum
    use th_closures, only: laminar_wall_drag_coeff

    implicit none

    private
    public :: solver_u_star

contains

    subroutine solver_u_star(grid, geometry, props, conv_params)
        type(solution_grid), intent(inout) :: grid
        type(pipe_geometry), intent(in) :: geometry
        type(fluid_props), intent(in) :: props
        type(convergence), intent(inout) :: conv_params

        real(dp) :: a_prev(grid%n_centers), diag(grid%n_centers)
        real(dp) :: a_next(grid%n_centers), rhs(grid%n_centers)
        real(dp) :: u_candidate(grid%n_centers)
        real(dp) :: factor, update_error, momentum_error, momentum_rhs_scale, wall_drag
        integer :: n, j

        n = grid%n_centers
        wall_drag = laminar_wall_drag_coeff(props%mu, geometry%diameter)
        conv_params%achieved = .false.
        conv_params%iter_count = 0

        do while (conv_params%iter_count < conv_params%max_iters)
            conv_params%iter_count = conv_params%iter_count + 1
            call init_momentum(grid, geometry, props%rho, props%mu, geometry%axial_gravity, &
                               a_prev, diag, a_next, rhs)
            momentum_rhs_scale = max(maxval(abs(rhs)), wall_drag*conv_params%tol)

            do j = 2, n
                factor = a_prev(j)/diag(j - 1)
                diag(j) = diag(j) - factor*a_next(j - 1)
                rhs(j) = rhs(j) - factor*rhs(j - 1)
            end do

            u_candidate(n) = rhs(n)/diag(n)

            do j = n - 1, 1, -1
                u_candidate(j) = (rhs(j) - a_next(j)*u_candidate(j + 1))/diag(j)
            end do

            if (.not. all(ieee_is_finite(u_candidate))) return

            update_error = maxval(abs(u_candidate - grid%u))
            grid%u = conv_params%u_relax*u_candidate + (1.0_dp - conv_params%u_relax)*grid%u

            if (update_error > conv_params%tol) cycle

            call init_momentum(grid, geometry, props%rho, props%mu, geometry%axial_gravity, &
                               a_prev, diag, a_next, rhs)
            rhs = wall_drag*grid%u - rhs
            rhs(2:) = rhs(2:) + a_prev(2:)*(grid%u(:n - 1) - grid%u(2:))
            rhs(:n - 1) = rhs(:n - 1) + a_next(:n - 1)*(grid%u(2:) - grid%u(:n - 1))
            momentum_error = maxval(abs(rhs))

            if (momentum_error <= 1.0e-9_dp*momentum_rhs_scale + wall_drag*conv_params%tol) then
                conv_params%achieved = .true.
                return
            end if

        end do

    end subroutine solver_u_star

end module th_solvers
