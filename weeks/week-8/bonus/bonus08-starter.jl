# From the repository root:
# julia --project=. -i week-8/bonus08-starter.jl
using Optim
using Plots

const RAY_LENGTH = 1000.0         # m
const INDEX_AT_ENDPOINT = 1.00028 # dimensionless
const ATMOSPHERIC_GRADIENT = 2e-6 # inverse m
const LIGHT_SPEED = 299_792_458.0 # m/s

"""
    ray_score(interior, dx, gamma)

Excess optical path length (mm) relative to the straight ray.
Interior height offsets are in meters, `dx` is the horizontal spacing
in meters, and `gamma` is the index gradient parameter in inverse meters.
Attach zero height offsets at both endpoints.
"""
function ray_score(interior, dx, gamma)
    # TODO: Add the two endpoint offsets and sum the segment contributions.
    return error("Complete ray_score using the formula in the bonus handout.")
end

"""
    fit_ray(segments, gamma)

Search for a local minimum starting from the straight ray. The result contains
the horizontal distances `x` and height offsets `h` in meters,
the excess optical path length `excess_mm`, and `converged`.
"""
function fit_ray(segments, gamma)
    if segments < 2
        throw(ArgumentError("Use at least two segments."))
    end
    spacing = RAY_LENGTH / segments
    distances = range(0.0, RAY_LENGTH; length=segments + 1)
    initial = zeros(segments - 1)
    loss = interior -> ray_score(interior, spacing, gamma)
    result = Optim.optimize(
        loss,
        initial,
        Optim.GradientDescent(),
        Optim.Options(; g_abstol=1e-8, iterations=6000),
    )
    return (
        x=distances,
        h=[0.0; Optim.minimizer(result); 0.0],
        excess_mm=Optim.minimum(result),
        converged=Optim.converged(result),
    )
end

# After completing ray_score, try fit_ray(20, 0.0) as a known case.
# Compare fit_ray(20, ATMOSPHERIC_GRADIENT) with the 40-segment result.
# For your figure, plot ray.x against 100 .* ray.h to show offsets in cm.
