! File:        safer_utils.f90
!
! Author:      Sean S. Alimdjanov, B.Eng.
! Created:     2026-03-12
! Updated:     2026-12-07
!
! Version:     v0.1.0
!
! Brief:       Contains miscellaneous helper functions for the SAFER program.

module safer_utils
    use, intrinsic :: iso_fortran_env, only: error_unit

    implicit none

    private
    public check_io, get_path

contains
    subroutine check_io(ios, path, message)
        integer, intent(in) :: ios
        character(*), intent(in) :: path, message
        if (ios == 0) return
        write (error_unit, '(a)') trim(path)//': '//trim(message)
        error stop 1
    end subroutine check_io

    function get_path(index) result(path)
        integer, intent(in) :: index
        character(:), allocatable :: path
        integer :: length, ios

        call get_command_argument(index, length=length, status=ios)
        if (ios /= 0 .or. length < 1) error stop 'Missing file path'
        allocate (character(length) :: path)
        call get_command_argument(index, value=path, status=ios)
        if (ios /= 0) error stop 'Could not read file path'
    end function get_path

end module safer_utils
