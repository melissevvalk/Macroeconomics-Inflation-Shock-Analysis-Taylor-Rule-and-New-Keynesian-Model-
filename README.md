# Macroeconomics-Inflation-Shock-Analysis-Taylor-Rule-and-New-Keynesian-Model-
# New Keynesian Model: Macroeconomic Shock & Impulse Response Analysis (Julia)

This project implements a 3-equation New Keynesian macroeconomic model in **Julia** to simulate and compare how the economy responds to an **inflation (cost-push) shock** versus a **monetary policy (interest rate) shock** over a 20-quarter horizon.

## Model Specification

The quarterly system tracks three endogenous variables as deviations from steady state ($x^* = 0$, $\pi^* = 2\%$, $i^* = r^* + \pi^* = 4\%$):

1. **IS Curve (Output Gap $x_t$):**
   $$x_t = \rho_x x_{t-1} - \sigma (i_t - \pi_t - r^*) + \varepsilon_{x,t}$$
2. **Phillips Curve (Inflation $\pi_t$):**
   $$\pi_t = \beta \pi_{t-1} + (1 - \beta)\pi^* + \kappa x_t + \varepsilon_{\pi,t}$$
3. **Taylor Rule (Policy Rate $i_t$):**
   $$i_t = r^* + \pi^* + \phi_\pi (\pi_t - \pi^*) + \phi_x x_t + \varepsilon_{i,t}$$

At each quarter $t$, the simultaneous linear system $A y_t = B y_{t-1} + c + \varepsilon_t$ is solved directly using Julia's `LinearAlgebra` backslash operator.

### Baseline Calibration

| Parameter | Description | Value |
| :--- | :--- | :---: |
| $\rho_x$ | Output gap persistence | `0.60` |
| $\sigma$ | Real interest rate sensitivity | `0.25` |
| $\beta$ | Inflation persistence | `0.70` |
| $\kappa$ | Phillips curve slope | `0.15` |
| $\phi_\pi$ | Taylor rule inflation weight | `1.50` |
| $\phi_x$ | Taylor rule output gap weight | `0.50` |
| $r^*$ | Natural real interest rate | `2.0%` |
| $\pi^*$ | Inflation target | `2.0%` |

## Shock Scenarios & Results

Two temporary $+1$ percentage point shocks are simulated at $t = 1$:
* **Inflation Shock ($\varepsilon_{\pi,1} = +1\text{ pp}$):** Drives inflation up immediately; under the Taylor principle ($\phi_\pi = 1.50 > 1$), the central bank raises the nominal policy rate by more than inflation, lifting the real interest rate and temporarily cooling output until both return to steady state.
* **Policy Rate Shock ($\varepsilon_{i,1} = +1\text{ pp}$):** Tightens financial conditions directly, contracting the output gap and pushing inflation below target before gradual mean reversion.

[macro_shock_irf.png]

* Full quarter-by-quarter impulse response values are saved in `macro_shock_results.csv`.

## Limitations & Extensions

* Uses a backward-looking / adaptive expectations structure for transparent linear state-space simulation rather than forward-looking rational expectations (Blanchard-Kahn).
* **Possible extensions:** Estimate parameters on empirical Eurozone HICP and ECB policy rate data, add zero-lower-bound (ZLB) constraints on $i_t$, or introduce persistent AR(1) shock processes.
