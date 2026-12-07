! Chapter 4: SIR (Kermack-McKendrick special case), S' = -b S I,
! I' = b S I - g I, R' = g I.  RK4 (accurate) and Euler (matches the workbook).
program sir
  use, intrinsic :: iso_fortran_env, only: dp => real64
  implicit none
  real(dp), parameter :: beta = 0.5_dp, gam = 0.25_dp, dt = 0.5_dp
  integer, parameter :: nsteps = 240          ! 120 days
  real(dp) :: y(3), ye(3), k1(3), k2(3), k3(3), k4(3), V0, Vmax, Nmax, ipk, tpk
  integer :: n, u

  y = [0.999_dp, 0.001_dp, 0.0_dp]; ye = y
  V0 = V(y); Vmax = 0; Nmax = 0; ipk = y(2); tpk = 0
  print '(a,f8.4)', 'S0*beta/gamma = ', y(1)*beta/gam
  open(newunit=u, file='sir.dat', status='replace')
  write(u,'(a)') '# t  S I R (RK4)   S I R (Euler)'
  write(u,'(f8.2,6f12.7)') 0.0_dp, y, ye
  do n = 1, nsteps
     k1 = rhs(y); k2 = rhs(y + 0.5_dp*dt*k1); k3 = rhs(y + 0.5_dp*dt*k2); k4 = rhs(y + dt*k3)
     y = y + dt/6.0_dp*(k1 + 2*k2 + 2*k3 + k4)
     ye = ye + dt*rhs(ye)
     Nmax = max(Nmax, abs(sum(y) - 1.0_dp))
     Vmax = max(Vmax, abs(V(y) - V0))
     if (y(2) > ipk) then; ipk = y(2); tpk = n*dt; end if
     write(u,'(f8.2,6f12.7)') n*dt, y, ye
     if (mod(n,40) == 0) print '(a,f6.1,a,3f10.6,a,3f10.6)', 't=', n*dt, ' RK4', y, '  Euler', ye
  end do
  close(u)
  print '(a,f9.6,a,f6.1)', 'RK4 peak I = ', ipk, ' at t = ', tpk
  print '(a,f9.6)', 'RK4 final R(120) = ', y(3)
  print '(a,es10.3)', 'max |S+I+R-1| (Lean: total_const)  = ', Nmax
  print '(a,es10.3)', 'max |V(t)-V(0)| (Lean: V_const)     = ', Vmax
  print '(a,f9.6)', 'Euler final R(120) = ', ye(3)
  print '(a,f11.8)', 'final size: V(0)   = S0+I0-(g/b)ln S0 = ', V0
  print '(a,f11.8)', 'final size: V(120) (I ~ 0, S = S_inf) = ', V(y)
contains
  pure function rhs(z) result(d)
    real(dp), intent(in) :: z(3)
    real(dp) :: d(3)
    d(1) = -beta*z(1)*z(2)
    d(2) =  beta*z(1)*z(2) - gam*z(2)
    d(3) =  gam*z(2)
  end function rhs
  pure real(dp) function V(z)
    real(dp), intent(in) :: z(3)
    V = z(1) + z(2) - gam/beta*log(z(1))
  end function V
end program sir
