# Week 10 — Bisection and ordinary differential equations
# From the staff repository root:
#   julia --project=. examples/week10-examples.jl
# Add --plot to save the orbit, error, and plotting-view PNGs.

# --- 1. Find a zero by keeping it inside a bracket ---------------------------

# The out-of-bounds lookup is skipped. The second expression prints a message.
values = [8, 3, 5]
index = 4
in_bounds = 1 <= index <= length(values)
println(in_bounds && values[index] > 0)
in_bounds || println("Index is outside the vector")

# Let f be continuous, with finite real values on [a, b]. If neither endpoint
# is a root, their values must have opposite signs. xtol is the maximum final
# bracket width, in the same units as a and b.
function bisect(f, a, b; xtol=1e-10, maxiter::Integer=100)
    if !(isfinite(a) && isfinite(b) && a < b)
        throw(ArgumentError("expected finite endpoints with a < b"))
    end
    if !(isfinite(xtol) && xtol > 0 && maxiter > 0)
        throw(ArgumentError("expected a positive finite tolerance and iteration limit"))
    end
    fa, fb = f(a), f(b)
    if !(isfinite(fa) && isfinite(fb))
        throw(ArgumentError("endpoint values must be finite"))
    end
    fa == 0 && return a
    fb == 0 && return b
    if signbit(fa) == signbit(fb)
        throw(ArgumentError("the endpoint values must have opposite signs"))
    end

    for iteration in 0:maxiter
        mid = a / 2 + b / 2
        b - a <= xtol && return mid
        iteration == maxiter && break
        if !(a < mid < b)
            error("the bracket cannot shrink further at this precision")
        end
        fm = f(mid)
        isfinite(fm) || throw(ArgumentError("midpoint value must be finite"))
        fm == 0 && return mid

        # Compare signs directly so we can choose a half without multiplying.
        if signbit(fm) == signbit(fa)
            a, fa = mid, fm
        else
            b, fb = mid, fm
        end
    end
    return error("bisection did not reach the requested tolerance")
end

sqrt_residual(x) = x^2 - 2
root = bisect(sqrt_residual, 1.0, 2.0)
println("Square root of 2: ", round(root; digits=8))    # 1.41421356
println("Residual magnitude below 1e-9: ", abs(sqrt_residual(root)) < 1e-9)    # true
println("Root at the right endpoint: ", bisect(x -> x - 2, 1.0, 2.0))    # 2.0

# --- 2. Advance an ideal spring oscillator with forward Euler ---------------

# u = [position in meters, velocity in m/s]; omega0 is in rad/s.
# The ideal spring pulls toward equilibrium. Time is in seconds and the
# acceleration depends only on position in this unforced, undamped model.
function oscillator(u, omega0, t)
    x, v = u
    return [v, -omega0^2 * x]
end

# Energy per unit mass, in J/kg.
function oscillator_energy(u, omega0)
    x, v = u
    return (v^2 + omega0^2 * x^2) / 2
end

# Store one state per time in an increasing, evenly spaced time range.
# Both components of the update use the same old state.
function forward_euler(derivative, u0, times::AbstractRange, parameter)
    h = step(times)
    if isempty(times) || !(isfinite(h) && h > 0)
        throw(ArgumentError("expected a nonempty time grid with a positive finite step"))
    end
    states = [float.(u0)]
    for j in 1:(length(times) - 1)
        u = states[j]
        push!(states, u + h * derivative(u, parameter, times[j]))
    end
    return states
end

omega0 = 2.0
u0 = [1.0, 0.0]    # Release the mass from rest, one meter from equilibrium.
times = range(0.0, 2.0; step=0.1)
euler_states = forward_euler(oscillator, u0, times, omega0)
energy_ratio = oscillator_energy(euler_states[2], omega0) / oscillator_energy(u0, omega0)
println("First Euler state: ", euler_states[2])    # [1.0, -0.4]
println("Energy ratio after one Euler step: ", round(energy_ratio; digits=2))    # 1.04

# With these initial conditions, x(t) = cos(omega0*t) meters. Compare the
# two Euler runs at the same final time. The numerical energy gain comes
# from the Euler step; the exact oscillator conserves energy.
exact_x(t) = cos(omega0 * t)
finer_times = range(0.0, 2.0; step=0.05)
finer_states = forward_euler(oscillator, u0, finer_times, omega0)
coarse_error = abs(first(last(euler_states)) - exact_x(last(times)))
fine_error = abs(first(last(finer_states)) - exact_x(last(finer_times)))
println(
    "Final Euler position errors (m), h = 0.1 and 0.05 s: ",
    round.([coarse_error, fine_error]; sigdigits=4),
)    # [0.3709, 0.1561]

# --- 3. Ask an adaptive solver for values on the same grid --------------------

using OrdinaryDiffEq: ODEProblem, solve, Tsit5, SciMLBase

problem = ODEProblem(oscillator, u0, (first(times), last(times)), omega0)
solution = solve(problem, Tsit5(); saveat=times, abstol=1e-10, reltol=1e-10)
SciMLBase.successful_retcode(solution) || error("oscillator solve failed")

# saveat sets the times we want back. The integrator still chooses its own
# internal steps, using an error estimate to decide when to shorten a step.
position_error = maximum(abs, first.(solution.u) - exact_x.(solution.t))
println("Adaptive solver status: ", solution.retcode)    # Success
println("Adaptive position error below 1e-8 m: ", position_error < 1e-8)    # true
println("Saved times: ", length(solution.t), "; accepted steps: ", solution.stats.naccept)

# A do block supplies the first argument to map, the function to apply.
numbers = (2, 3, 4)
squares = map(numbers) do number
    number^2
end
println(squares)
println(map(number -> number^2, numbers))

# --- 4. Reuse the same solver for an elliptical orbit -------------------------

# Positions are scaled by L0 and times by sqrt(L0^3/Γ), so the
# gravitational parameter in the solve is one. The state is [x, y, vx, vy].
# The point-mass force law is singular at r = 0.
function planar_drdt(u, Γ, t)
    x, y, vx, vy = u
    r = hypot(x, y)
    r > 0 || throw(DomainError(r, "collision in the two-body model"))
    gravity = -Γ / r^3
    return [vx, vy, gravity * x, gravity * y]
end

function orbit_invariants(u, Γ)
    x, y, vx, vy = u
    energy = (vx^2 + vy^2) / 2 - Γ / hypot(x, y)
    angular_momentum = x * vy - y * vx
    return (energy=energy, angular_momentum=angular_momentum)
end

Γ = 1.0
orbit_start = [0.4, 0.0, 0.0, 2.0]
orbit = ODEProblem(planar_drdt, orbit_start, (0.0, 2π), Γ)
orbit_times = range(0.0, 2π; length=101)
initial = orbit_invariants(orbit_start, Γ)    # Exact energy −0.5, angular momentum +0.8.
tolerances = (1e-5, 1e-10)
# The do block is the function passed to map. It returns one solution
# per tolerance, and map keeps the solutions in the same order.
trajectories = map(tolerances) do tolerance
    trajectory = solve(
        orbit,
        Tsit5();
        saveat=orbit_times,
        abstol=tolerance,
        reltol=tolerance,
    )
    SciMLBase.successful_retcode(trajectory) || error("orbit solve failed")
    return trajectory
end

for (tolerance, trajectory) in zip(tolerances, trajectories)
    # At index 51, half a period has passed and the planet is farthest from the focus.
    far_position = trajectory.u[51][1:2]
    invariants = orbit_invariants.(trajectory.u, Γ)
    energy_drift = maximum(abs, [values.energy - initial.energy for values in invariants])
    momentum_drift = maximum(
        abs, [values.angular_momentum - initial.angular_momentum for values in invariants]
    )
    println(
        "Orbit with tolerance ",
        tolerance,
        ": half-period position = ",
        round.(far_position; digits=6),
    )
    println(
        "Largest sampled drift in energy and angular momentum: ",
        round.([energy_drift, momentum_drift]; sigdigits=4),
    )
end

# --- 5. Check both integrators against a unit circle --------------------------

circle_start = [1.0, 0.0, 0.0, 1.0]
circle_euler = forward_euler(planar_drdt, circle_start, orbit_times, Γ)
circle_problem = ODEProblem(planar_drdt, circle_start, (0.0, 2π), Γ)
circle_tsit = solve(
    circle_problem, Tsit5(); saveat=orbit_times, abstol=1e-8, reltol=1e-8
)
SciMLBase.successful_retcode(circle_tsit) || error("circle solve failed")

function component_errors(states, exact_values, component)
    computed = [u[component] for u in states]
    return abs.(computed - exact_values)
end

euler_xerr = component_errors(circle_euler, cos.(orbit_times), 1)
euler_yerr = component_errors(circle_euler, sin.(orbit_times), 2)
tsit_xerr = component_errors(circle_tsit.u, cos.(circle_tsit.t), 1)
tsit_yerr = component_errors(circle_tsit.u, sin.(circle_tsit.t), 2)
println("Circle saved times: ", length(circle_tsit.t))
println("Circle Euler steps: ", length(circle_euler) - 1)
println("Circle Tsit5 accepted steps: ", circle_tsit.stats.naccept)

if "--plot" in ARGS
    using Plots
    trajectory = last(trajectories)
    xs = [u[1] for u in trajectory.u]
    ys = [u[2] for u in trajectory.u]
    orbit_view = plot(
        xs, ys; label="Planet", aspect_ratio=:equal, xlabel="x / L0",
        ylabel="y / L0", color=:steelblue, linewidth=2,
        size=(640, 540), legend=:outerbottom, legend_columns=2,
    )
    scatter!(orbit_view, [0.0], [0.0]; label="Focus", color=:gray)
    scatter!(orbit_view, [xs[1]], [ys[1]]; label="Closest (start)", color=:darkorange)
    scatter!(orbit_view, [xs[51]], [ys[51]]; label="Farthest (half period)", color=:seagreen)
    savefig(orbit_view, "week10-orbit.png")

    x_view = plot(; xlabel="t / T0", ylabel="Absolute x error / L0",
        yscale=:log10, legend=:right)
    y_view = plot(; xlabel="t / T0", ylabel="Absolute y error / L0",
        yscale=:log10, legend=false)
    for (view, euler_error, tsit_error) in (
        (x_view, euler_xerr, tsit_xerr), (y_view, euler_yerr, tsit_yerr)
    )
        plot!(view, orbit_times, replace(euler_error, 0.0 => NaN);
            label="Euler", color=:darkorange, linestyle=:dash, linewidth=2)
        plot!(view, circle_tsit.t, replace(tsit_error, 0.0 => NaN);
            label="Tsit5", color=:steelblue, linewidth=2)
    end
    errors = plot(x_view, y_view; layout=(1, 2), link=:all,
        size=(900, 400), left_margin=5 * Plots.mm, bottom_margin=4 * Plots.mm)
    savefig(errors, "week10-orbit-errors.png")

    wave(x, y) = sin(3x) * exp(-(x^2 + 2y^2))
    xgrid = range(-2.0, 2.0; length=81)
    ygrid = range(-1.5, 1.5; length=61)
    Z = [wave(x, y) for y in ygrid, x in xgrid]
    scale = maximum(abs, Z)
    palette = cgrad([:royalblue, :white, :firebrick])
    surface_view = surface(xgrid, ygrid, Z; xlabel="x", ylabel="y",
        zlabel="f(x, y)", color=palette, clims=(-scale, scale), colorbar=false,
        title="(a)")
    contours = contour(xgrid, ygrid, Z; xlabel="x", ylabel="y",
        levels=[-0.6, -0.3, -0.1, 0.1, 0.3, 0.6],
        color=palette, clims=(-scale, scale), aspect_ratio=:equal, title="(b)")
    colors = heatmap(xgrid, ygrid, Z; xlabel="x", ylabel="y",
        color=palette, clims=(-scale, scale), aspect_ratio=:equal, title="(c)")

    s = range(0.0, 4pi; length=241)
    helix = plot(cos.(s), sin.(s), s ./ (2pi); xlabel="x",
        ylabel="y", zlabel="z", linewidth=2, color=:steelblue,
        label=false, title="(d)")
    views = plot(surface_view, contours, colors, helix; layout=(2, 2),
        size=(880, 700), top_margin=3 * Plots.mm)
    savefig(views, "week10-plotting-views.png")
end
