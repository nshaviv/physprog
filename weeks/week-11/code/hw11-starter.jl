# Keep mars-forward.jl next to this file when downloading it on its own.
using Dates

model_file = joinpath(@__DIR__, "mars-forward.jl")
if !isfile(model_file)
    # In the staff repository the shared model lives with the Week 12 examples.
    model_file = joinpath(
        @__DIR__, "..", "..", "week-12", "lecture", "examples", "mars-forward.jl"
    )
end
include(model_file)

const EPOCH_2027 = Date(2027, 1, 1)
const AU_KM = 149_597_870.7

# JPL approximate planetary positions, Table 1 (1800–2050):
# https://ssd.jpl.nasa.gov/planets/approx_pos.html
# Evaluate the elements at 2027-01-01 00:00 and freeze the geometry in
# J2000 ecliptic axes. The mean anomaly advances at (L̇ − ϖ̇)/36525 deg/day.
# Arguments: a (AU), e, i (deg), n (deg/day), Ω (deg), ω (deg), M0 (deg).
# The Earth–Moon barycenter serves as Earth's position in this model.
const EARTH_2027 = OrbitParameters(
    1.000004127362,
    0.016699371901,
    -0.003510824985,
    0.985600251230,
    0.0,
    103.024963600113,
    357.023767233093,
)
const MARS_2027 = OrbitParameters(
    1.523715326774,
    0.093415380861,
    1.847496021956,
    0.524020760414,
    49.480546086456,
    286.695812219317,
    147.020926359596,
)

# Your code starts here. Use EARTH_2027 and MARS_2027 with time measured
# in days from EPOCH_2027. The unqualified EARTH and MARS are for 1600.
