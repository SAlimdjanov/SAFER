! File:        generate_outputs.f90
!
! Author:      Sean S. Alimdjanov, B.Eng.
! Created:     2026-06-12
! Updated:     2026-12-09
!
! Version:     v0.1.0
!
! Brief:       Handles simulation results and produces an output .txt file.

module generate_outputs

    use core_types, only: dp, sim_controls
    use safer_utils, only: check_io
    use th_types, only: solution_grid, pipe_geometry, boundary_conditions, fluid_props
    use th_calculations, only: mass_flow_rate, reynolds_number, hagen_poiseuille_velocity

    implicit none

    private
    public write_report

contains

    subroutine write_report(path, deck_path, grid, geometry, bc, props, controls)
        character(*), intent(in) :: path, deck_path
        type(solution_grid), intent(in) :: grid
        type(pipe_geometry), intent(in) :: geometry
        type(boundary_conditions), intent(in) :: bc
        type(fluid_props), intent(in) :: props
        type(sim_controls), intent(in) :: controls
        integer :: unit, io_status, i
        character(512) :: message
        real(dp) :: effective_delta_p, u_ref, re_max
        real(dp) :: m_dot(size(grid%u))

        m_dot = mass_flow_rate(props%rho, grid%u, geometry%area)
        re_max = maxval(reynolds_number(props%rho, grid%u, geometry%diameter, props%mu))
        effective_delta_p = bc%p_in - bc%p_out &
                            + props%rho*geometry%axial_gravity*geometry%length
        u_ref = hagen_poiseuille_velocity(effective_delta_p, geometry%diameter, &
                                          props%mu, geometry%length)

        open (newunit=unit, file=path, status='new', action='write', iostat=io_status, &
              iomsg=message)
        call check_io(io_status, path, message)

        write (unit, '(a)') 'SAFER V0.1.0 RESULTS', '', &
            'Input file: '//deck_path, '', 'INPUT SUMMARY', ''

        write (unit, '(a,i0)') 'Pressure nodes = ', grid%n_nodes
        write (unit, '(a,es16.8)') 'Length [m] =', geometry%length
        write (unit, '(a,es16.8)') 'Diameter [m] =', geometry%diameter
        write (unit, '(a,es16.8)') 'Density [kg/m^3] =', props%rho
        write (unit, '(a,es16.8)') 'Dynamic viscosity [Pa-s] =', props%mu
        write (unit, '(a,es16.8)') 'Inlet pressure [Pa] =', bc%p_in
        write (unit, '(a,es16.8)') 'Outlet pressure [Pa] =', bc%p_out
        write (unit, '(a,l1)') 'Flow reversal enabled: ', bc%reverse_flow
        write (unit, '(a,es16.8)') 'Axial gravity [m/s^2] =', geometry%axial_gravity
        write (unit, '(a,es16.8)') 'u under-relax =', controls%u_relax
        write (unit, '(a,es16.8)') 'Velocity tolerance [m/s] =', controls%tol
        write (unit, '(a,i0)') 'Maximum iterations = ', controls%max_iters

        write (unit, '(/,a,/,a)') 'SOLUTION SUMMARY', ''
        write (unit, '(a,l1)') 'Converged = ', controls%is_converged
        write (unit, '(a,i0)') 'Iterations = ', controls%iter_count
        write (unit, '(a,es16.8)') 'Maximum Reynolds number =', re_max
        write (unit, '(a,es16.8)') 'Fully developed laminar reference velocity [m/s] =', u_ref
        write (unit, '(a,es16.8)') 'Maximum absolute velocity error [m/s] =', &
            maxval(abs(grid%u - u_ref))

        if (size(grid%u) > 1) then
            write (unit, '(a,es16.8)') 'Maximum interior mass imbalance [kg/s] =', &
                maxval(abs(m_dot(2:) - m_dot(:size(m_dot) - 1)))
        end if

        write (unit, '(/,a)') 'Face         x [m]           u [m/s]         m_dot [kg/s]'
        do i = 1, size(grid%u)
            write (unit, '(i4,3(1x,es17.9))') i, grid%grid_u(i), grid%u(i), m_dot(i)
        end do

        write (unit, '(/,a)') 'Node         x [m]         p_star [Pa]'
        do i = 1, size(grid%p_star)
            write (unit, '(i4,2(1x,es17.9))') i, grid%grid_p(i), grid%p_star(i)
        end do

        close (unit, iostat=io_status, iomsg=message)
        call check_io(io_status, path, message)
    end subroutine write_report

end module generate_outputs
