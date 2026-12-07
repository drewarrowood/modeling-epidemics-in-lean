// Chapter 4: SIR (Kermack-McKendrick special case), S' = -b S I,
// I' = b S I - g I, R' = g I.  RK4 (accurate) and Euler (matches the workbook).
#include <algorithm>
#include <array>
#include <cmath>
#include <fstream>
#include <iomanip>
#include <iostream>

using State = std::array<double, 3>;

State operator+(State a, State b) { return {a[0] + b[0], a[1] + b[1], a[2] + b[2]}; }
State operator*(double c, State a) { return {c * a[0], c * a[1], c * a[2]}; }

// One classical fourth-order Runge-Kutta step.  `rhs` is any callable
// State -> State (a lambda in main).
template <typename F>
State rk4(F const& rhs, State const& y, double dt) {
    const State k1 = rhs(y);
    const State k2 = rhs(y + (0.5 * dt) * k1);
    const State k3 = rhs(y + (0.5 * dt) * k2);
    const State k4 = rhs(y + dt * k3);
    return y + (dt / 6.0) * (k1 + 2.0 * k2 + 2.0 * k3 + k4);
}

int main() {
    constexpr double beta = 0.5, gam = 0.25, dt = 0.5;
    constexpr int nsteps = 240;    // 120 days

    struct Params { double beta, gamma; };
    const Params p{beta, gam};

    auto rhs = [p](State z) -> State {
        return {-p.beta * z[0] * z[1],
                p.beta * z[0] * z[1] - p.gamma * z[1],
                p.gamma * z[1]};
    };
    auto V = [p](State z) {
        return z[0] + z[1] - (p.gamma / p.beta) * std::log(z[0]);
    };

    State y{0.999, 0.001, 0.0}, ye = y;
    const double V0 = V(y);
    double Vmax = 0, Nmax = 0, ipk = y[1], tpk = 0;

    std::cout << std::fixed << std::setprecision(4)
              << "S0*beta/gamma = " << std::setw(8) << y[0] * beta / gam << "\n";
    std::ofstream dat("sir.dat");
    dat << "# t  S I R (RK4)   S I R (Euler)\n";
    auto write_row = [&](double t) {
        dat << std::fixed << std::setprecision(2) << std::setw(8) << t
            << std::setprecision(7)
            << std::setw(12) << y[0] << std::setw(12) << y[1] << std::setw(12) << y[2]
            << std::setw(12) << ye[0] << std::setw(12) << ye[1] << std::setw(12) << ye[2] << "\n";
    };
    write_row(0.0);

    for (int n = 1; n <= nsteps; ++n) {
        y = rk4(rhs, y, dt);
        ye = ye + dt * rhs(ye);
        const double tot = y[0] + y[1] + y[2];
        Nmax = std::max(Nmax, std::abs(tot - 1.0));
        Vmax = std::max(Vmax, std::abs(V(y) - V0));
        if (y[1] > ipk) { ipk = y[1]; tpk = n * dt; }
        write_row(n * dt);
        if (n % 40 == 0) {
            std::cout << "t=" << std::setprecision(1) << std::setw(6) << n * dt
                      << " RK4" << std::setprecision(6)
                      << std::setw(10) << y[0] << std::setw(10) << y[1] << std::setw(10) << y[2]
                      << "  Euler"
                      << std::setw(10) << ye[0] << std::setw(10) << ye[1] << std::setw(10) << ye[2] << "\n";
        }
    }
    std::cout << std::setprecision(6)
              << "RK4 peak I = " << std::setw(9) << ipk << " at t = " << std::setprecision(1) << std::setw(6) << tpk << "\n"
              << std::setprecision(6)
              << "RK4 final R(120) = " << std::setw(9) << y[2] << "\n"
              << std::scientific << std::uppercase << std::setprecision(3)
              << "max |S+I+R-1| (Lean: total_const)  = " << std::setw(10) << Nmax << "\n"
              << "max |V(t)-V(0)| (Lean: V_const)     = " << std::setw(10) << Vmax << "\n"
              << std::fixed << std::setprecision(6)
              << "Euler final R(120) = " << std::setw(9) << ye[2] << "\n"
              << std::setprecision(8)
              << "final size: V(0)   = S0+I0-(g/b)ln S0 = " << std::setw(11) << V0 << "\n"
              << "final size: V(120) (I ~ 0, S = S_inf) = " << std::setw(11) << V(y) << "\n";
}
