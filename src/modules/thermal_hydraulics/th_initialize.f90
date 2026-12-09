! File:        th_initialize.f90
!
! Author:      Sean S. Alimdjanov, B.Eng.
! Created:     2026-06-12
! Updated:     2026-12-09
!
! Version:     v0.1.0
!
! Brief:       Contains initialization subroutines needed to run the TH module.

module th_initialize

    use, intrinsic :: ieee_arithmetic, only: ieee_is_finite
    use core_types, only: dp, sim_controls
    use th_types, only: solution_grid, pipe_geometry, boundary_conditions
    use th_closures, only: laminar_wall_drag_coeff

    implicit none

    private
    public :: init_pressure, init_momentum

contains

    subroutine init_pressure(grid, geometry, bc, n_nodes)
        type(solution_grid), intent(out) :: grid
        type(pipe_geometry), intent(in) :: geometry
        type(boundary_conditions), intent(in) :: bc
        integer, intent(in) :: n_nodes
        integer :: j, n_centers

        if (n_nodes < 2 .or. geometry%length <= 0.0_dp) &
            error stop 'Invalid pressure grid'

        n_centers = n_nodes - 1
        grid%n_nodes = n_nodes
        grid%n_centers = n_centers
        grid%dx = geometry%length/real(n_centers, dp)

        allocate (grid%grid_p(n_nodes), grid%grid_u(n_centers), &
                  grid%p_star(n_nodes), grid%u(n_centers))

        do j = 1, n_nodes
            grid%grid_p(j) = geometry%length*real(j - 1, dp)/real(n_centers, dp)
        end do

        grid%grid_u = 0.5_dp*(grid%grid_p(:n_centers) + grid%grid_p(2:))
        grid%p_star = (1.0_dp - grid%grid_p/geometry%length)*bc%p_in &
                      + (grid%grid_p/geometry%length)*bc%p_out
        grid%p_star(1) = bc%p_in
        grid%p_star(n_nodes) = bc%p_out
    end subroutine init_pressure

    subroutine init_momentum(grid, geometry, rho, mu, axial_gravity, a_prev, diag, a_next, rhs)
        type(solution_grid), intent(in) :: grid
        type(pipe_geometry), intent(in) :: geometry
        real(dp), intent(in) :: rho, mu, axial_gravity
        real(dp), intent(out) :: a_prev(:), diag(:), a_next(:), rhs(:)
        real(dp) :: axial_diffusion, wall_drag
        integer :: m

        m = grid%n_centers
        axial_diffusion = mu/grid%dx**2
        wall_drag = laminar_wall_drag_coeff(mu, geometry%diameter)

        a_prev = -(axial_diffusion + rho*max(grid%u, 0.0_dp)/grid%dx)
        a_next = -(axial_diffusion + rho*max(-grid%u, 0.0_dp)/grid%dx)
        rhs = (grid%p_star(:m) - grid%p_star(2:))/grid%dx + rho*axial_gravity

        a_prev(1) = 0.0_dp
        a_next(m) = 0.0_dp
        diag = wall_drag - a_prev - a_next
    end subroutine init_momentum

end module th_initialize
