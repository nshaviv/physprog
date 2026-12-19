using OrdinaryDiffEq: ODEProblem, SciMLBase, Tsit5, solve
using Plots

# Part A: return [vx, vy, ax, ay] for the state [x, y, vx, vy].
# Inputs use the scaled units in the handout. At zero radius, throw ArgumentError.
function planar_drdt(u, Γ, t)
    error("Part A: write the four derivatives")
end

# Part B: complete the ODEProblem setup. The solver and output grid are supplied.
function solve_orbit(u0, Γ, times; tolerance)
    interval = (first(times), last(times))
    problem = error("Part B: construct the ODEProblem")
    trajectory = solve(problem, Tsit5();
        saveat=times, abstol=tolerance, reltol=tolerance)
    SciMLBase.successful_retcode(trajectory) || error("orbit solve failed")
    return trajectory
end

# Both quantities are per unit reduced mass, in scaled units.
function orbit_invariants(u, Γ)
    x, y, vx, vy = u
    energy = (vx^2 + vy^2) / 2 - Γ / hypot(x, y)
    angular_momentum = x * vy - y * vx
    return (energy=energy, angular_momentum=angular_momentum)
end

function run_homework()
    Γ = 1.0
    circle_start = [1.0, 0.0, 0.0, 1.0]
    circle_times = range(0.0, 2pi; length=101)

    # Part B: run both tolerances, report the quarter-period position
    # and the largest energy and angular-momentum drifts.

    faster_start = [1.0, 0.0, 0.0, 1.1]
    faster_times = range(0.0, 10.0; length=201)

    # Part C: integrate the faster launch and save the orbit plot.
    error("Parts B and C: complete the numerical report and orbit plot")
end

if abspath(PROGRAM_FILE) == @__FILE__
    run_homework()
end
