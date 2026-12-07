! Chapter 6: two calculations about the limits of the homogeneous threshold.
!  (1) the biting-heterogeneity factor E[w^2]/E[w]^2 for two groups;
!  (2) how much a measured human blood index (HBI) moves a threshold in
!      which the human biting rate enters squared, other things equal.
program limits
  use, intrinsic :: iso_fortran_env, only: dp => real64
  implicit none
  real(dp) :: q, w1, w2, Ew, Ew2, hbi(4)
  real(dp), parameter :: qs(4) = [0.5_dp, 0.2_dp, 0.2_dp, 0.05_dp], w1s(4) = [1.5_dp, 3.0_dp, 4.0_dp, 10.0_dp]
  character(len=40) :: lab(4)
  integer :: i, j

  print '(a)', ' share q   w1    w2    E[w]   E[w^2]  factor  R0(hom=0.8)'
  do i = 1, 4
     q = qs(i); w1 = w1s(i)
     w2 = (1.0_dp - q*w1)/(1.0_dp - q)          ! keeps E[w] = 1
     Ew = q*w1 + (1-q)*w2;  Ew2 = q*w1**2 + (1-q)*w2**2
     print '(f7.2,2f7.3,2f8.4,f8.3,f10.3)', q, w1, w2, Ew, Ew2, Ew2/Ew**2, 0.8_dp*Ew2/Ew**2
  end do

  hbi = [0.009_dp, 0.06_dp, 0.62_dp, 0.91_dp]
  lab = [character(len=40) :: 'An. stephensi, Chennai 2014', 'An. stephensi, North Goa 2021-23', &
         'An. stephensi, Barmer 2021-23', 'An. fluviatilis S, Sundargarh 1992-94']
  print '(a)', 'ratio of (HBI)^2 relative to the first row (same mosquito density, same cycle length):'
  do j = 1, 4
     print '(a40,f7.3,f12.1)', lab(j), hbi(j), (hbi(j)/hbi(1))**2
  end do
end program limits
