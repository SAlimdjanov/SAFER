! File:        core_math.f90
!
! Author:      Sean S. Alimdjanov, B.Eng.
! Created:     2026-12-09
! Updated:     2026-12-09
!
! Version:     v0.1.0
!
! Brief:       Contains mathematical operations used in various solver code.

module core_math

    use core_types, only: dp

    implicit none

    private
    public :: solve_tridiagonal

contains

    pure subroutine solve_tridiagonal(a_prev, diag, a_next, rhs, solution)
        real(dp), intent(in) :: a_prev(:), a_next(:)
        real(dp), intent(inout) :: diag(:), rhs(:)
        real(dp), intent(out) :: solution(:)
        real(dp) :: factor
        integer :: n, i

        n = size(diag)

        do i = 2, n
            factor = a_prev(i)/diag(i - 1)
            diag(i) = diag(i) - factor*a_next(i - 1)
            rhs(i) = rhs(i) - factor*rhs(i - 1)
        end do

        solution(n) = rhs(n)/diag(n)

        do i = n - 1, 1, -1
            solution(i) = (rhs(i) - a_next(i)*solution(i + 1))/diag(i)
        end do
    end subroutine solve_tridiagonal

end module core_math
