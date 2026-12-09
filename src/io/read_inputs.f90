! File:        read_inputs.f90
!
! Author:      Sean S. Alimdjanov, B.Eng.
! Created:     2026-06-12
! Updated:     2026-12-09
!
! Version:     v0.1.0
!
! Brief:       Contains subroutines for input deck handling.

module read_inputs

    use core_types, only: dp
    use safer_utils, only: check_io
    use th_types, only: th_case, pipe_geometry, boundary_conditions, fluid_props
    use th_calculations, only: pipe_area

    implicit none

    private :: open_deck
    public :: read_modules, read_deck

contains

    integer function open_deck(path) result(unit)
        character(*), intent(in) :: path
        character(512) :: message
        integer :: io_status

        open (newunit=unit, file=path, status='old', action='read', &
              iostat=io_status, iomsg=message)
        call check_io(io_status, path, message)
    end function open_deck

    subroutine read_modules(path, selected_modules)
        character(*), intent(in) :: path
        character(:), allocatable, intent(out) :: selected_modules

        character(64) :: modules
        character(512) :: message
        integer :: unit, io_status

        namelist /run/ modules

        modules = ''

        unit = open_deck(path)
        read (unit, nml=run, iostat=io_status, iomsg=message)
        call check_io(io_status, path, message)
        close (unit, iostat=io_status, iomsg=message)
        call check_io(io_status, path, message)

        selected_modules = trim(adjustl(modules))
    end subroutine read_modules

    subroutine read_deck(path, case_input)
        character(*), intent(in) :: path
        type(th_case), intent(out) :: case_input
        real(dp) :: length, diameter, p_in, p_out, axial_gravity, u_relax, tol, rho, mu
        integer :: unit, io_status, n_nodes, max_iters
        logical :: reverse_flow
        character(512) :: message, solver
        namelist /inputs/ solver, n_nodes, max_iters, length, diameter, rho, mu, p_in, p_out, &
            axial_gravity, reverse_flow, u_relax, tol

        unit = open_deck(path)
        read (unit, nml=inputs, iostat=io_status, iomsg=message)
        call check_io(io_status, path, message)
        close (unit, iostat=io_status, iomsg=message)
        call check_io(io_status, path, message)

        case_input%solver = trim(adjustl(solver))
        case_input%n_nodes = n_nodes
        case_input%geometry = pipe_geometry(length, diameter, pipe_area(diameter), axial_gravity)
        case_input%bc = boundary_conditions(p_in, p_out, reverse_flow)
        case_input%props = fluid_props(mu, rho)
        case_input%controls%u_relax = u_relax
        case_input%controls%tol = tol
        case_input%controls%max_iters = max_iters
    end subroutine read_deck

end module read_inputs
