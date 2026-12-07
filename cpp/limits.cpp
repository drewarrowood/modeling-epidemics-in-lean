// Chapter 6: two calculations about the limits of the homogeneous threshold.
//  (1) the biting-heterogeneity factor E[w^2]/E[w]^2 for two groups;
//  (2) how much a measured human blood index (HBI) moves a threshold in
//      which the human biting rate enters squared, other things equal.
#include <array>
#include <iomanip>
#include <iostream>
#include <string>

int main() {
    const std::array<double, 4> qs{0.5, 0.2, 0.2, 0.05};
    const std::array<double, 4> w1s{1.5, 3.0, 4.0, 10.0};

    std::cout << " share q   w1    w2    E[w]   E[w^2]  factor  R0(hom=0.8)\n";
    std::cout << std::fixed;
    for (int i = 0; i < 4; ++i) {
        const double q = qs[i], w1 = w1s[i];
        const double w2 = (1.0 - q * w1) / (1.0 - q);    // keeps E[w] = 1
        const double Ew = q * w1 + (1.0 - q) * w2;
        const double Ew2 = q * w1 * w1 + (1.0 - q) * w2 * w2;
        std::cout << std::setprecision(2) << std::setw(7) << q
                  << std::setprecision(3) << std::setw(7) << w1 << std::setw(7) << w2
                  << std::setprecision(4) << std::setw(8) << Ew << std::setw(8) << Ew2
                  << std::setprecision(3) << std::setw(8) << (Ew2 / (Ew * Ew))
                  << std::setw(10) << (0.8 * Ew2 / (Ew * Ew)) << "\n";
    }

    const std::array<double, 4> hbi{0.009, 0.06, 0.62, 0.91};
    const std::array<std::string, 4> lab{
        "An. stephensi, Chennai 2014",
        "An. stephensi, North Goa 2021-23",
        "An. stephensi, Barmer 2021-23",
        "An. fluviatilis S, Sundargarh 1992-94"};
    std::cout << "ratio of (HBI)^2 relative to the first row (same mosquito density, same cycle length):\n";
    for (int j = 0; j < 4; ++j) {
        std::cout << std::setw(40) << std::left << lab[j] << std::right
                  << std::setprecision(3) << std::setw(7) << hbi[j]
                  << std::setprecision(1) << std::setw(12) << ((hbi[j] / hbi[0]) * (hbi[j] / hbi[0]))
                  << "\n";
    }
}
