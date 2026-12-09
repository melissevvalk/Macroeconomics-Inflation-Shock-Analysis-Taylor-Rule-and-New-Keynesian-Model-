a = 10 + 20
print("Result: $a\n")
using Pkg
Pkg.add("Plots")
using LinearAlgebra, Plots, DelimitedFiles

# Structural parameters (quarterly calibration)
ρ_x   = 0.60   # Output gap persistence
σ     = 0.25   # Interest rate sensitivity of output (IS curve)
β     = 0.70   # Inflation persistence (Phillips curve)
κ     = 0.15   # Slope of Phillips curve
ϕ_π   = 1.50   # Taylor rule response to inflation
ϕ_x   = 0.50   # Taylor rule response to output gap
r_star = 2.0   # Natural real interest rate (%)
π_star = 2.0   # Inflation target (%)

T = 20 # Horizon (quarters)

# System: A * y_t = B * y_{t-1} + c + shock_t, where y_t = [x_t, π_t, i_t]'
A = [
    1.0   -σ     σ;
   -κ     1.0   0.0;
   -ϕ_x  -ϕ_π   1.0
]

B = [
    ρ_x  0.0  0.0;
    0.0  β    0.0;
    0.0  0.0  0.0
]

c = [
    σ * r_star,
    (1.0 - β) * π_star,
    r_star + (1.0 - ϕ_π) * π_star
]

y_ss = [0.0, π_star, r_star + π_star] # Steady state

function simulate_irf(shock_idx::Int, shock_size::Float64, T::Int)
    y = repeat(y_ss, 1, T + 1)
    shocks = zeros(3, T + 1)
    shocks[shock_idx, 2] = shock_size # Shock hits at t = 1 (column 2)

    for t in 2:(T + 1)
        y[:, t] = A \ (B * y[:, t - 1] + c + shocks[:, t])
    end
    return y .- y_ss # Return deviations from steady state
end

# Run two shocks: +1 pp Inflation Shock & +1 pp Monetary Policy Shock
irf_inf  = simulate_irf(2, 1.0, T)
irf_rate = simulate_irf(3, 1.0, T)
quarters = 0:T

# Plot Impulse Response Functions
p1 = plot(quarters, irf_inf[1, :], lw=2, label="Inflation Shock (+1pp)",
          title="Output Gap (x)", ylabel="Dev. from SS (pp)", color=:crimson)
plot!(p1, quarters, irf_rate[1, :], lw=2, ls=:dash, label="Policy Rate Shock (+1pp)", color=:navy)
hline!(p1, [0], color=:grey, ls=:dot, label="")

p2 = plot(quarters, irf_inf[2, :], lw=2, label="Inflation Shock (+1pp)",
          title="Inflation (π)", xlabel="Quarters", color=:crimson)
plot!(p2, quarters, irf_rate[2, :], lw=2, ls=:dash, label="Policy Rate Shock (+1pp)", color=:navy)
hline!(p2, [0], color=:grey, ls=:dot, label="")

p3 = plot(quarters, irf_inf[3, :], lw=2, label="Inflation Shock (+1pp)",
          title="Policy Rate (i)", color=:crimson)
plot!(p3, quarters, irf_rate[3, :], lw=2, ls=:dash, label="Policy Rate Shock (+1pp)", color=:navy)
hline!(p3, [0], color=:grey, ls=:dot, label="")

fig = plot(p1, p2, p3, layout=(1, 3), size=(1100, 360),
           plot_title="New Keynesian Model: Impulse Response Functions",
           legend=:topright)

savefig(fig, "macro_shock_irf.png")

# Save results to CSV
header = ["Quarter" "InfShock_Output" "InfShock_Inflation" "InfShock_Rate" "RateShock_Output" "RateShock_Inflation" "RateShock_Rate"]
table_data = hcat(collect(quarters), irf_inf', irf_rate')
writedlm("macro_shock_results.csv", vcat(header, table_data), ',')

display(fig)
