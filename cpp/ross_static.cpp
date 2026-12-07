// Ross (1911), Prevention of Malaria 2nd ed., Notes §13, pp. 673-674.
// Static equation (ag): z/p = (A - BC)/(A + C), with B = N'/(b' f), C = r/(b' f').
// Ross's constants (his illustrative 1911 values): N' = 0.0001016, r = 0.00000538,
// f = 1/4, f' = 1/3; b' in bites per minute.  A = female Anophelines per man
// present at any one moment.
#include <array>
#include <fstream>
#include <iomanip>
#include <iostream>

struct RossConstants {
    double Np = 0.0001016;    // N'
    double r  = 0.00000538;
    double f  = 0.25;
    double fp = 1.0 / 3.0;    // f'

    double B(double b) const { return Np / (b * f); }
    double C(double b) const { return r / (b * fp); }
    double critical(double b) const { return B(b) * C(b); }
    double coefficient() const { return Np * r / (f * fp); }
    double prevalence(double A, double b) const {
        return (A - critical(b)) / (A + C(b));
    }
};

int main() {
    const RossConstants ross;
    const std::array<double, 4> bvals{1.0e-4, 5.0e-5, 2.0e-5, 1.0e-5};

    std::cout << std::scientific << std::setprecision(7) << std::uppercase;
    std::cout << "coefficient N'r/(f f') = " << std::setw(14) << ross.coefficient() << "\n";
    std::cout << "   b' (/min)      B            C          critical BC\n";
    for (double b : bvals) {
        std::cout << std::scientific << std::setprecision(2) << std::setw(10) << b
                  << std::setprecision(5)
                  << std::setw(13) << ross.B(b)
                  << std::setw(13) << ross.C(b)
                  << std::setw(13) << ross.critical(b) << "\n";
    }

    constexpr double b = 1.0e-4;
    std::ofstream dat("ross_static.dat");
    dat << "# A   z/p   (b'=1e-4 per minute)\n";
    dat << std::fixed << std::setprecision(6);
    for (int i = 0; i <= 100; ++i) {
        const double A = 0.05 * i;
        dat << std::setw(12) << A << std::setw(12) << ross.prevalence(A, b) << "\n";
    }

    std::cout << "   A      z/p  at b'=1e-4\n";
    std::cout << std::fixed;
    for (int i = 0; i <= 100; i += 20) {
        const double A = 0.05 * i;
        std::cout << std::setprecision(2) << std::setw(6) << A
                  << std::setprecision(5) << std::setw(10) << ross.prevalence(A, b) << "\n";
    }
}
