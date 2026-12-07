! File:        core_types.f90
!
! Author:      Sean S. Alimdjanov, B.Eng.
! Created:     2026-06-12
! Updated:     2026-12-07
!
! Version:     v0.1.0
!
! Brief:       Contains all the custom data types used by SAFER.

module core_types

    use, intrinsic :: iso_fortran_env, only: dp => real64

    implicit none

    real(dp), parameter :: pi = acos(-1.0_dp)

    type :: convergence
        real(dp) :: tol
        real(dp) :: u_relax = 1.0_dp
        integer :: max_iters = 100
        integer :: iter_count = 0
        logical :: achieved = .false.
    end type

end module core_types
