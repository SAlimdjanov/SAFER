! File:        read_inputs.f90
!
! Author:      Sean S. Alimdjanov, B.Eng.
! Created:     2026-06-12
! Updated:     2026-12-07
!
! Version:     v0.1.0
!
! Brief:       Contains subroutines for input deck handling.

module read_inputs

    use, intrinsic :: ieee_arithmetic, only: ieee_is_finite
    use core_types, only: dp, convergence
    use safer_utils, only: check_io
    use th_types, only: solution_grid, pipe_geometry, boundary_conditions, fluid_props
    use th_calculations, only: pipe_area

    implicit none

    private
    public :: read_deck

contains

    subroutine read_deck(path, n_nodes, geometry, bcs, props, controls)
        character(*), intent(in) :: path
        integer, intent(out) :: n_nodes
        type(pipe_geometry), intent(out) :: geometry
        type(boundary_conditions), intent(out) :: bcs
        type(fluid_props), intent(out) :: props
        type(convergence), intent(out) :: controls
        real(dp) :: length, diameter, p_in, p_out, axial_gravity, u_relax, tol, rho, mu
        integer :: unit, ios, max_iters
        logical :: reverse_flow
        character(512) :: message
        namelist /safer_input/ n_nodes, max_iters, length, diameter, rho, mu, p_in, p_out, &
            axial_gravity, reverse_flow, u_relax, tol

        open (newunit=unit, file=path, status='old', action='read', &
              iostat=ios, iomsg=message)
        call check_io(ios, path, message)
        read (unit, nml=safer_input, iostat=ios, iomsg=message)
        call check_io(ios, path, message)
        close (unit, iostat=ios, iomsg=message)
        call check_io(ios, path, message)

        if (.not. all(ieee_is_finite([length, diameter, rho, mu, p_in, p_out, &
                                      axial_gravity, u_relax, tol]))) &
            error stop 'Input deck contains a nonfinite value'
        if (n_nodes < 2) error stop 'n_nodes must be at least 2'
        if (min(length, diameter, rho, mu, p_in, p_out) <= 0.0_dp) &
            error stop 'Length, diameter, density, viscosity, and pressures must be positive'
        if (u_relax <= 0.0_dp .or. u_relax > 1.0_dp) &
            error stop 'u_relax must be in (0, 1]'
        if (tol <= 0.0_dp .or. max_iters < 1) &
            error stop 'Tolerance and max_iters must be positive'

        geometry%length = length
        geometry%diameter = diameter
        geometry%area = pipe_area(diameter)
        geometry%axial_gravity = axial_gravity
        bcs%p_in = p_in
        bcs%p_out = p_out
        bcs%reverse_flow = reverse_flow
        props%mu = mu
        props%rho = rho
        controls%u_relax = u_relax
        controls%tol = tol
        controls%max_iters = max_iters
        controls%iter_count = 0
        controls%achieved = .false.

    end subroutine read_deck

end module read_inputs
