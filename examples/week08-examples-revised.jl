# Week 8: steepest descent and nonlinear fitting
# From the repository root:
# julia --project=. examples/week08-examples-revised.jl

# 1. One variable, one minimum
bowl(x) = (x - 2)^2
slope(x) = 2 * (x - 2)
first_x = 0.0 - 0.2 * slope(0.0)
println("First step: x = ", first_x, ", f(x) = ", bowl(first_x))

function descend(gradient, start; step, steps=40)
    point = start
    for _ in 1:steps
        point = point - step * gradient(point)
    end
    return point
end

x = descend(slope, 0.0; step=0.2)
println("After descent: x = ", round(x; digits=6))

# 2. Two minima: compare starts, then scan and refine
well(x) = (x^2 - 1)^2 + 0.3 * x
well_slope(x) = 4 * x * (x^2 - 1) + 0.3
for start in (-0.8, 0.8)
    x_end = descend(well_slope, start; step=0.05)
    result = (x_end, well(x_end))
    println("Start ", start, ": ", round.(result; digits=4))
end

grid = -2.0:0.2:2.0
best_sample = grid[argmin(well.(grid))]
refined = descend(well_slope, best_sample; step=0.05)
println("Grid to refined: ", (best_sample, round(refined; digits=4)))

# 3. Two variables: the same loop takes a vector now
bowl2(z) = (z[1] - 2)^2 + 4 * (z[2] + 1)^2
bowl_gradient(z) = [2 * (z[1] - 2), 8 * (z[2] + 1)]
z = descend(bowl_gradient, [0.0, 0.0]; step=0.2)
println("2D endpoint: ", round.(z; digits=6),
        ", f(z) = ", round(bowl2(z); sigdigits=3))

# 4. Plot the contours and overlay the first eight updates
using Plots

path = [[0.0, 0.0]]
for _ in 1:8
    point = last(path)
    push!(path, point - 0.2 * bowl_gradient(point))
end

xs = range(-1.0, 5.0; length=151)
ys = range(-2.6, 0.7; length=151)
map_plot = contour(xs, ys, (x, y) -> bowl2([x, y]);
    levels=[0.25, 1, 2, 4, 8, 12], color=:gray, colorbar=false,
    contour_labels=true, aspect_ratio=:equal, xlabel="x", ylabel="y",
    size=(820, 400), margin=4 * Plots.mm)
plot!(map_plot, first.(path), last.(path);
    color=:steelblue, marker=:circle, linewidth=2, label="Iterates")
scatter!(map_plot, [2.0], [-1.0];
    color=:purple, marker=:star5, markersize=7, label="Exact minimum")
display(map_plot)

# 5. Make and score synthetic measurements
using Random, Statistics

model(t, p) = p[1] + p[2] * cos(p[3] * t)
true_parameters = [0.4, 1.2, 2.3]  # c (m), A (m), frequency (rad/s)
rng = Xoshiro(8)  # independent of the later search seeds
nominal_times = collect(0.0:0.25:6.0)  # s
offsets = 0.008 .* (2 .* rand(rng, length(nominal_times)) .- 1)  # s
offsets[1] = 0.0  # keep the first sample at t = 0
times = nominal_times + offsets
noise = 0.04 .* randn(rng, length(times))  # m
readings = model.(times, Ref(true_parameters)) + noise
loss(p) = mean(abs2, readings - model.(times, Ref(p)))  # m^2
println("Samples: ", length(times), "; MSE at true parameters: ",
        round(loss(true_parameters); sigdigits=4), " m^2")

# 6. Optim: a local fit and two searches from the same starting point
using Optim

function report_fit(label, result)
    frequency = Optim.minimizer(result)[3]
    println(label, ": ", round(frequency; digits=4), " rad/s, MSE = ",
            round(Optim.minimum(result); sigdigits=4), " m^2")
end

local_fit = optimize(loss, [0.0, 0.8, 2.0], BFGS())
report_fit("Local fit", local_fit)

function annealed_fit(seed)
    Random.seed!(seed)
    start = [0.0, 0.8, 12.0]
    options = Optim.Options(iterations=1000)
    search = optimize(loss, start, SimulatedAnnealing(), options)
    return optimize(loss, Optim.minimizer(search), BFGS())
end

low_fit = annealed_fit(3)
alias_fit = annealed_fit(1)
report_fit("Annealing + BFGS, seed 3", low_fit)
report_fit("Annealing + BFGS, seed 1", alias_fit)

# Compare the fits between sample times. Show the first 3 s of the 6 s fit.
dense_times = range(0.0, 3.0; length=601)
fit_plot = plot(dense_times, model.(dense_times, Ref(Optim.minimizer(low_fit)));
    label="Low-frequency fit", color=:steelblue, linewidth=2.5,
    xlabel="Time (s)", ylabel="Displacement (m)", xlims=(-0.04, 3.04),
    ylims=(-1.02, 2.04), legend=:top, legend_columns=3, size=(900, 420),
    margin=4 * Plots.mm)
plot!(fit_plot, dense_times, model.(dense_times, Ref(Optim.minimizer(alias_fit)));
    label="Alias fit", color=:darkorange, linewidth=1.8, linestyle=:dash)
scatter!(fit_plot, times, readings; label="Measurements", color=:black, markersize=3.5)
display(fit_plot)
