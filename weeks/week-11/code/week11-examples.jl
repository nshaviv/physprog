# Week 11 — Predicting where Mars appears
# Run this file with the course Julia environment active.
# From the folder containing the course Project.toml, use the script's path:
#   julia --project=. /path/to/week11-examples.jl
# Add --plot to write week11-mars-track.png and mars-sky-track.csv.

# In the student downloads the two scripts sit next to each other.
model_file = joinpath(@__DIR__, "mars-forward.jl")
if !isfile(model_file)
    model_file = joinpath(@__DIR__, "..", "..", "..", "week-12", "lecture", "examples",
        "mars-forward.jl")
end
include(model_file)

# Solve the clock equation, then locate the planet in its own plane.
E = kepler_anomaly(1.3, 0.7)
println(round(E; digits=6))
println(abs(E - 0.7 * sin(E) - 1.3) < 1e-12)
println(kepler_anomaly(pi / 2, 0.0) == pi / 2)

x_peri, y_peri = orbital_xy(2.0, 0.25, 0.0)
x_aph, y_aph = orbital_xy(2.0, 0.25, pi)
println((hypot(x_peri, y_peri), hypot(x_aph, y_aph)))

theta = 2pi * (1 / 8)
e = 0.45
E = kepler_anomaly(theta, e)
x, y = orbital_xy(1.0, e, E)
phi_deg = atand(y, x)
println(round.((rad2deg(theta), rad2deg(E), phi_deg); digits=2))
println(round.((x, y); digits=4))

# Introduce immutable records before inspecting the supplied orbital type.
struct QuizResult
    name::String
    score::Int
end

result = QuizResult("Maya", 8)
revised_result = QuizResult(result.name, 9)
println(typeof(result))
println((result.score, revised_result.score))

unit_circle = OrbitParameters(1.0, 0.0, 0, 90, 0, 0, 0)
println((unit_circle.a, unit_circle.e, unit_circle.n))
println(isapprox(heliocentric(unit_circle, 1.0), [0, 1, 0]; atol=1e-12))

# Check the direction and sign with two coplanar toy orbits.
toy_earth = OrbitParameters(1, 0, 0, 90, 0, 0, 90)
toy_mars = OrbitParameters(2, 0, 0, 60, 0, 0, 90)
toy_delta = declination(0.0, toy_mars; earth=toy_earth, obliquity_deg=30)
println(round(toy_delta; digits=4))
println(sky_coordinates(0.0, toy_mars; earth=toy_earth, obliquity_deg=90))
println(round(declination(100.0, MARS); digits=4))

if "--plot" in ARGS
    using Plots, CSV

    days = -60:120
    directions = [sky_coordinates(day, MARS) for day in days]
    ra = [direction.ra_deg for direction in directions]
    dec = [direction.dec_deg for direction in directions]
    marks = 1:15:length(days)

    track = plot(ra, dec; xflip=true, label=false, color=:slategray,
        xlabel="Right ascension (degrees)", ylabel="Declination (degrees)",
        linewidth=1.8, size=(780, 460),
        left_margin=4 * Plots.mm, right_margin=5 * Plots.mm)
    scatter!(track, ra[marks], dec[marks]; label=false,
        marker_z=days[marks], color=:viridis, markersize=5,
        colorbar_title="Days from epoch", colorbar_ticks=-60:30:120)
    savefig(track, "week11-mars-track.png")
    CSV.write("mars-sky-track.csv", (day=collect(days), ra_deg=ra, dec_deg=dec))
end
