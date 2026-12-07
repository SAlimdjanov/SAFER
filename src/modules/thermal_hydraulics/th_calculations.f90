! File:        th_calculations.f90
!
! Author:      Sean S. Alimdjanov, B.Eng.
! Created:     2026-06-12
! Updated:     2026-12-07
!
! Version:     v0.1.0
!
! Brief:       Calculations of various parameters are found here.

module th_calculations

    use core_types, only: dp, pi

    implicit none

    private
    public :: pipe_area, reynolds_number, mass_flow_rate, hagen_poiseuille_velocity

contains

    pure function pipe_area(diameter) result(area)
        real(dp), intent(in) :: diameter
        real(dp) :: area
        area = pi*diameter**2/4.0_dp
    end function pipe_area

    elemental function reynolds_number(rho, u, diameter, mu) result(re)
        real(dp), intent(in) :: rho, u, diameter, mu
        real(dp) :: re
        re = rho*abs(u)*diameter/mu
    end function reynolds_number

    elemental function mass_flow_rate(rho, u, area) result(m_dot)
        real(dp), intent(in) :: rho, u, area
        real(dp) :: m_dot
        m_dot = rho*area*u
    end function mass_flow_rate

    pure function hagen_poiseuille_velocity(delta_p, diameter, mu, length) result(u_ref)
        real(dp), intent(in) :: delta_p, diameter, mu, length
        real(dp) :: u_ref
        u_ref = delta_p*diameter**2/(32.0_dp*mu*length)
    end function hagen_poiseuille_velocity

end module th_calculations
