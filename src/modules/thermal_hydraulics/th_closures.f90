! File:        th_closures.f90
!
! Author:      Sean S. Alimdjanov, B.Eng.
! Created:     2026-06-12
! Updated:     2026-12-07
!
! Version:     v0.1.0
!
! Brief:       All relevant TH closure models are found here.

module th_closures

    use core_types, only: dp

    implicit none

    private
    public :: laminar_wall_drag_coeff

contains

    pure function laminar_wall_drag_coeff(mu, d) result(drag_coeff)
        real(dp), intent(in) :: mu, d
        real(dp) :: drag_coeff
        drag_coeff = 32.0_dp*mu/d**2
    end function laminar_wall_drag_coeff

end module th_closures
