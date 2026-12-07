! Chapter 3: the linear generation model I(n+1) = q I(n), and the
! discrete SIS map x(n+1) = x + h (beta x (1-x) - gamma x).
program generations
  use, intrinsic :: iso_fortran_env, only: dp => real64
  implicit none
  integer, parameter :: nmax = 40
  real(dp) :: lo(0:nmax), hi(0:nmax), s1(0:nmax), s2(0:nmax)
  real(dp), parameter :: h = 1.0_dp, gam = 0.1_dp
  integer :: n, u
  logical :: mono_lo, mono_s1

  lo(0) = 100.0_dp; hi(0) = 100.0_dp; s1(0) = 0.2_dp; s2(0) = 0.01_dp
  do n = 0, nmax-1
     lo(n+1) = 0.8_dp*lo(n)
     hi(n+1) = 1.25_dp*hi(n)
     s1(n+1) = sis(0.08_dp, s1(n))
     s2(n+1) = sis(0.30_dp, s2(n))
  end do
  mono_lo = all(lo(1:) <= lo(:nmax-1))
  mono_s1 = all(s1(1:) <= s1(:nmax-1))

  open(newunit=u, file='generations.dat', status='replace')
  write(u,'(a)') '# n  gen(q=0.8)  gen(q=1.25)  SIS(beta=0.08)  SIS(beta=0.30)'
  do n = 0, nmax
     write(u,'(i4,4es14.6)') n, lo(n), hi(n), s1(n), s2(n)
  end do
  close(u)

  print '(a)', "  n   q=0.8       q=1.25      SIS b=.08    SIS b=.30"
  do n = 0, nmax, 10
     print '(i3,2f12.4,2f12.6)', n, lo(n), hi(n), s1(n), s2(n)
  end do
  print '(a,l2)', 'q=0.8 sequence non-increasing (Lean: gen_antitone):', mono_lo
  print '(a,l2)', 'SIS beta<=gamma non-increasing (Lean: sis_antitone):', mono_s1
  print '(a,f10.6)', 'endemic fixed point 1-gamma/beta (beta=0.30):', 1.0_dp - gam/0.30_dp
  print '(a,f10.6)', 'sum of q=0.8 generations 0..39, bound I0/(1-q)=500:', sum(lo(0:nmax-1))
contains
  pure real(dp) function sis(beta, x)
    real(dp), intent(in) :: beta, x
    sis = x + h*(beta*x*(1.0_dp - x) - gam*x)
  end function sis
end program generations
