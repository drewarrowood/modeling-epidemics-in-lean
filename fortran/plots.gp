set terminal pdfcairo size 5in,3in font "DejaVu Sans,9"
set grid lw 0.5 lc rgb "#dddddd"
set key top left

set output '../figures/ross_static.pdf'
set xlabel "A  (female Anophelines per man at any one moment)"
set ylabel "z/p (equilibrium proportion infected)"
set yrange [-0.5:1]
set arrow from 0.6559,-0.5 to 0.6559,1 nohead dt 2 lc rgb "#aa0000"
set label "critical value A = BC = 0.6559" at 0.75,-0.3 tc rgb "#aa0000"
plot 'ross_static.dat' u 1:2 w l lw 2 lc rgb "#1f4e79" title "Ross (ag), b' = 10^{-4} per minute", 0 w l lc rgb "black" notitle
unset arrow; unset label; set yrange [*:*]

set output '../figures/generations.pdf'
set multiplot layout 1,2
set xlabel "generation n"; set ylabel "cases"; set logscale y
plot 'generations.dat' u 1:2 w lp pt 7 ps 0.3 title "q = 0.8", '' u 1:3 w lp pt 7 ps 0.3 title "q = 1.25"
unset logscale y; set ylabel "infected fraction x_n"
plot 'generations.dat' u 1:4 w lp pt 7 ps 0.3 title "SIS, β = 0.08 ≤ γ", '' u 1:5 w lp pt 7 ps 0.3 title "SIS, β = 0.30 > γ"
unset multiplot

set output '../figures/sir.pdf'
set key top right
set xlabel "t (days)"; set ylabel "fraction of population"
plot 'sir.dat' u 1:2 w l lw 2 title "S", '' u 1:3 w l lw 2 title "I", '' u 1:4 w l lw 2 title "R", \
     '' u 1:6 w l dt 2 lc rgb "#888888" title "I (Euler, dt = 0.5)"

set output '../figures/rossmac.pdf'
set key right center
set xlabel "day"; set ylabel "proportion infected"
plot 'rossmac.dat' u 1:2 w l lw 2 title "humans x, m = 0.15 (R_0 = 0.675)", '' u 1:4 w l lw 2 title "humans x, m = 1 (R_0 = 4.5)", \
     '' u 1:5 w l dt 2 title "mosquitoes y, m = 1", 0.583333 w l dt 3 lc rgb "black" title "x* (Lean formula) = 0.5833"
