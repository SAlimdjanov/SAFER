! File:        th_types.f90
!
! Author:      Sean S. Alimdjanov, B.Eng.
! Created:     2026-06-12
! Updated:     2026-12-09
!
! Version:     v0.1.0
!
! Brief:       Contains custom data types specific to the Thermal-Hydraulics module.

module th_types

    use core_types, only: dp, sim_controls

    implicit none

    type :: solution_grid
        integer :: n_nodes, n_centers
        real(dp) :: dx
        real(dp), allocatable :: grid_p(:), grid_u(:), p_star(:), u(:)
    end type

    type :: pipe_geometry
        real(dp) :: length, diameter, area, axial_gravity
    end type

    type :: fluid_props
        real(dp) :: mu, rho
    end type

    type :: boundary_conditions
        real(dp) :: p_in, p_out
        logical :: reverse_flow
    end type

    type :: th_case
        character(:), allocatable :: solver
        integer :: n_nodes
        type(pipe_geometry) :: geometry
        type(boundary_conditions) :: bc
        type(fluid_props) :: props
        type(sim_controls) :: controls
    end type

end module th_types
