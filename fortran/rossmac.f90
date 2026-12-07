! Chapter 5: a Ross-Macdonald-type model (later framing; Macdonald 1950s
! introduced the reproduction-number language).  Euler steps of
!   x' = m a b y (1-x) - r x,   y' = a c x (1-y) - mu y,   h = 1 day.
program rossmac
  use, intrinsic :: iso_fortran_env, only: dp => real64
  implicit none
  real(dp), parameter :: a = 0.3_dp, b = 0.5_dp, c = 0.5_dp, r = 0.05_dp, mu = 0.1_dp, h = 1.0_dp
  real(dp) :: ms(2) = [0.15_dp, 1.0_dp]
  integer, parameter :: nsteps = 600
  real(dp) :: x(2), y(2), xn, R0, xs
  integer :: n, k, u

  x = 0.01_dp; y = 0.0_dp
  open(newunit=u, file='rossmac.dat', status='replace')
  write(u,'(a)') '# day  x(m=0.15) y(m=0.15)  x(m=1) y(m=1)'
  write(u,'(i5,4f12.7)') 0, x(1), y(1), x(2), y(2)
  do n = 1, nsteps
     do k = 1, 2
        xn   = x(k) + h*(ms(k)*a*b*y(k)*(1 - x(k)) - r*x(k))
        y(k) = y(k) + h*(a*c*x(k)*(1 - y(k)) - mu*y(k))
        x(k) = xn
     end do
     write(u,'(i5,4f12.7)') n, x(1), y(1), x(2), y(2)
  end do
  close(u)
  print '(a,f10.5)', 'critical density r mu/(a^2 b c) = ', r*mu/(a*a*b*c)
  do k = 1, 2
     R0 = ms(k)*a*a*b*c/(r*mu)
     xs = (ms(k)*a*a*b*c - r*mu)/(a*c*(r + ms(k)*a*b))
     print '(a,f5.2,a,f8.4,a,f10.6,a,f10.6)', 'm=', ms(k), '  R0=', R0, &
          '  x(600)=', x(k), '  x* formula=', max(xs, 0.0_dp)
  end do
  print '(a)', 'b''^2 dependence: R0 at a, a/2, a/4 (m=1):'
  print '(3f10.4)', [(1.0_dp*(a/2**k)**2*b*c/(r*mu), k=0,2)]
end program rossmac
