// Chapter 3: the linear generation model I(n+1) = q I(n), and the
// discrete SIS map x(n+1) = x + h (beta x (1-x) - gamma x).
#include <algorithm>
#include <array>
#include <fstream>
#include <iomanip>
#include <iostream>
#include <numeric>

constexpr int nmax = 40;
constexpr double h = 1.0;
constexpr double gam = 0.1;

double sis(double beta, double x) {
    return x + h * (beta * x * (1.0 - x) - gam * x);
}

int main() {
    std::array<double, nmax + 1> lo{}, hi{}, s1{}, s2{};
    lo[0] = 100.0;
    hi[0] = 100.0;
    s1[0] = 0.2;
    s2[0] = 0.01;
    for (int n = 0; n < nmax; ++n) {
        lo[n + 1] = 0.8 * lo[n];
        hi[n + 1] = 1.25 * hi[n];
        s1[n + 1] = sis(0.08, s1[n]);
        s2[n + 1] = sis(0.30, s2[n]);
    }
    const bool mono_lo = std::is_sorted(lo.begin(), lo.end(), std::greater_equal<double>{});
    const bool mono_s1 = std::is_sorted(s1.begin(), s1.end(), std::greater_equal<double>{});

    std::ofstream dat("generations.dat");
    dat << "# n  gen(q=0.8)  gen(q=1.25)  SIS(beta=0.08)  SIS(beta=0.30)\n";
    dat << std::scientific << std::setprecision(6);
    for (int n = 0; n <= nmax; ++n) {
        dat << std::setw(4) << n
            << std::setw(14) << lo[n] << std::setw(14) << hi[n]
            << std::setw(14) << s1[n] << std::setw(14) << s2[n] << "\n";
    }

    std::cout << "  n   q=0.8       q=1.25      SIS b=.08    SIS b=.30\n";
    std::cout << std::fixed;
    for (int n = 0; n <= nmax; n += 10) {
        std::cout << std::setw(3) << n
                  << std::setprecision(4) << std::setw(12) << lo[n] << std::setw(12) << hi[n]
                  << std::setprecision(6) << std::setw(12) << s1[n] << std::setw(12) << s2[n] << "\n";
    }
    const double total = std::accumulate(lo.begin(), lo.begin() + nmax, 0.0);
    std::cout << "q=0.8 sequence non-increasing (Lean: gen_antitone):" << (mono_lo ? " T" : " F") << "\n";
    std::cout << "SIS beta<=gamma non-increasing (Lean: sis_antitone):" << (mono_s1 ? " T" : " F") << "\n";
    std::cout << "endemic fixed point 1-gamma/beta (beta=0.30):" << std::setprecision(6) << std::setw(10)
              << (1.0 - gam / 0.30) << "\n";
    std::cout << "sum of q=0.8 generations 0..39, bound I0/(1-q)=500:" << std::setprecision(6) << total << "\n";
}
