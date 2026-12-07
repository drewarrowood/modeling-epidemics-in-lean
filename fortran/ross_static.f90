! Ross (1911), Prevention of Malaria 2nd ed., Notes §13, pp. 673-674.
! Static equation (ag): z/p = (A - BC)/(A + C), with B = N'/(b' f), C = r/(b' f').
! Ross's constants (his illustrative 1911 values): N' = 0.0001016, r = 0.00000538,
! f = 1/4, f' = 1/3; b' in bites per minute.  A = female Anophelines per man
! present at any one moment.
program ross_static
  use, intrinsic :: iso_fortran_env, only: dp => real64
  implicit none
  real(dp), parameter :: Np = 0.0001016_dp, r = 0.00000538_dp
  real(dp), parameter :: f = 0.25_dp, fp = 1.0_dp/3.0_dp
  real(dp) :: bvals(4) = [1.0e-4_dp, 5.0e-5_dp, 2.0e-5_dp, 1.0e-5_dp]
  real(dp) :: b, B_, C_, A
  integer :: i, u

  print '(a,es14.7)', "coefficient N'r/(f f') = ", Np*r/(f*fp)
  print '(a)', "   b' (/min)      B            C          critical BC"
  do i = 1, size(bvals)
     b = bvals(i)
     B_ = Np/(b*f);  C_ = r/(b*fp)
     print '(es10.2,3es13.5)', b, B_, C_, B_*C_
  end do

  ! prevalence curve for b' = 1e-4 (written for gnuplot)
  b = 1.0e-4_dp; B_ = Np/(b*f); C_ = r/(b*fp)
  open(newunit=u, file='ross_static.dat', status='replace')
  write(u,'(a)') '# A   z/p   (b''=1e-4 per minute)'
  do i = 0, 100
     A = 0.05_dp*i
     write(u,'(2f12.6)') A, (A - B_*C_)/(A + C_)
  end do
  close(u)
  print '(a)', "   A      z/p  at b'=1e-4"
  do i = 0, 100, 20
     A = 0.05_dp*i
     print '(f6.2,f10.5)', A, (A - B_*C_)/(A + C_)
  end do
end program ross_static
