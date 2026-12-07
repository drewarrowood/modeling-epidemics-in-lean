// Chapter 5: a Ross-Macdonald-type model (later framing; Macdonald 1950s
// introduced the reproduction-number language).  Euler steps of
//   x' = m a b y (1-x) - r x,   y' = a c x (1-y) - mu y,   h = 1 day.
#include <algorithm>
#include <array>
#include <fstream>
#include <iomanip>
#include <iostream>

struct Params {
    double a = 0.3;     // bites on humans per mosquito per day
    double b = 0.5;     // mosquito -> human infection probability
    double c = 0.5;     // human -> mosquito infection probability
    double r = 0.05;    // human recovery per day
    double mu = 0.1;    // mosquito death per day
    double h = 1.0;     // step (days)

    double R0(double m) const { return m * a * a * b * c / (r * mu); }
    double critical_m() const { return r * mu / (a * a * b * c); }
    double x_star(double m) const {
        return (m * a * a * b * c - r * mu) / (a * c * (r + m * a * b));
    }
};

int main() {
    const Params p;
    const std::array<double, 2> ms{0.15, 1.0};
    constexpr int nsteps = 600;

    std::array<double, 2> x{0.01, 0.01}, y{0.0, 0.0};
    std::ofstream dat("rossmac.dat");
    dat << "# day  x(m=0.15) y(m=0.15)  x(m=1) y(m=1)\n";
    auto write_row = [&](int n) {
        dat << std::setw(5) << n << std::fixed << std::setprecision(7)
            << std::setw(12) << x[0] << std::setw(12) << y[0]
            << std::setw(12) << x[1] << std::setw(12) << y[1] << "\n";
    };
    write_row(0);
    for (int n = 1; n <= nsteps; ++n) {
        for (int k = 0; k < 2; ++k) {
            const double xn = x[k] + p.h * (ms[k] * p.a * p.b * y[k] * (1.0 - x[k]) - p.r * x[k]);
            y[k] = y[k] + p.h * (p.a * p.c * x[k] * (1.0 - y[k]) - p.mu * y[k]);
            x[k] = xn;
        }
        write_row(n);
    }

    std::cout << std::fixed << std::setprecision(5)
              << "critical density r mu/(a^2 b c) = " << std::setw(10) << p.critical_m() << "\n";
    for (int k = 0; k < 2; ++k) {
        const double xs = p.x_star(ms[k]);
        std::cout << "m=" << std::setprecision(2) << std::setw(5) << ms[k]
                  << "  R0=" << std::setprecision(4) << std::setw(8) << p.R0(ms[k])
                  << "  x(600)=" << std::setprecision(6) << std::setw(10) << x[k]
                  << "  x* formula=" << std::setw(10) << std::max(xs, 0.0) << "\n";
    }
    std::cout << "b'^2 dependence: R0 at a, a/2, a/4 (m=1):\n";
    std::cout << std::setprecision(4);
    for (int k = 0; k <= 2; ++k) {
        const double ak = p.a / (1 << k);
        std::cout << std::setw(10) << (1.0 * ak * ak * p.b * p.c / (p.r * p.mu));
    }
    std::cout << "\n";
}
