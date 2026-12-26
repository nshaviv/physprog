# Optional Week 11 star chart. Adapted from the supplied celestial_map.jl.
# Run with a separate Julia environment containing CSV, JSON, and Plots.
using CSV, Downloads, JSON, Plots

gr()

const CATALOG_REV = "7e720a3de062059d4c5400a379146a601d9010e0"
const BASE_URL = "https://raw.githubusercontent.com/ofrohn/d3-celestial/" *
    "$CATALOG_REV/data/"

function load_catalog(filename)
    # Load the cached catalog or download it on the first run.
    path = joinpath(@__DIR__, filename)
    if !isfile(path)
        mv(Downloads.download(BASE_URL * filename), path; force=true)
    end
    return JSON.parsefile(path)["features"]
end

stars = load_catalog("stars.6.json")
constellations = load_catalog("constellations.lines.json")

const RA0 = 180.0
wrap180(angle) = mod(angle + 180, 360) - 180
longitude(ra) = wrap180(RA0 - ra)    # Right ascension increases to the left.

# Signed longitude and declination in degrees; projected coordinates are unitless.
function hammer(lon, dec)
    scale = sqrt.(1 .+ cosd.(dec) .* cosd.(lon ./ 2))
    x = 2sqrt(2) .* cosd.(dec) .* sind.(lon ./ 2) ./ scale
    y = sqrt(2) .* sind.(dec) ./ scale
    return x, y
end

function add_piece!(xs, ys, a, dec1, b, dec2)
    x, y = hammer(range(a, b; length=32), range(dec1, dec2; length=32))
    append!(xs, x)
    append!(ys, y)
    push!(xs, NaN)
    push!(ys, NaN)
    return nothing
end

function add_segment!(xs, ys, ra1, dec1, ra2, dec2)
    a = longitude(ra1)
    b = a + wrap180(longitude(ra2) - a)
    if b > 180 || b < -180
        edge = copysign(180.0, b)
        fraction = (edge - a) / (b - a)
        dec_at_edge = dec1 + fraction * (dec2 - dec1)
        add_piece!(xs, ys, a, dec1, edge, dec_at_edge)
        add_piece!(xs, ys, -edge, dec_at_edge, b - 2edge, dec2)
    else
        add_piece!(xs, ys, a, dec1, b, dec2)
    end
    return nothing
end

p = plot(; aspect_ratio=:equal, size=(1200, 680),
    xlims=(-2.95, 2.95), ylims=(-1.50, 1.50),
    background_color=:white, foreground_color=:black,
    axis=false, grid=false, legend=:outerbottom, legend_columns=3)

for lon in -180:30:180
    x, y = hammer(lon, range(-90, 90; length=181))
    plot!(p, x, y; color=:gray, alpha=0.45, linewidth=0.6, label=false)
end
for dec in -60:30:60
    x, y = hammer(range(-180, 180; length=361), dec)
    plot!(p, x, y; color=:gray, alpha=0.45, linewidth=0.6, label=false)
end

lines_x, lines_y = Float64[], Float64[]
for constellation in constellations
    for line in constellation["geometry"]["coordinates"]
        for (a, b) in zip(line[1:end-1], line[2:end])
            add_segment!(lines_x, lines_y, a[1], a[2], b[1], b[2])
        end
    end
end
plot!(p, lines_x, lines_y; color=:gray55, linewidth=0.75, label=false)

star_ra = [star["geometry"]["coordinates"][1] for star in stars]
star_dec = [star["geometry"]["coordinates"][2] for star in stars]
mag = [star["properties"]["mag"] for star in stars]
star_x, star_y = hammer(longitude.(star_ra), star_dec)
scatter!(p, star_x, star_y; markersize=clamp.(4 .* 10 .^ (-0.15 .* mag), 0.6, 8),
    markercolor=:black, markerstrokewidth=0, label=false)

t = range(0, 2pi; length=361)
plot!(p, 2sqrt(2) .* cos.(t), sqrt(2) .* sin.(t);
    color=:gray, linewidth=0.8, label=false)

# Both the track CSV and the star catalog use J2000 equatorial coordinates.
track = CSV.File(joinpath(@__DIR__, "mars-sky-track.csv"))
directions = [(row.ra_deg, row.dec_deg) for row in track]
track_x, track_y = Float64[], Float64[]
for (a, b) in zip(directions[1:end-1], directions[2:end])
    add_segment!(track_x, track_y, a[1], a[2], b[1], b[2])
end
plot!(p, track_x, track_y; color=:darkred, linewidth=2.5, label="Model Mars track")
endpoints = ((1, "Day -60", :circle), (length(directions), "Day 120", :diamond))
for (index, label, shape) in endpoints
    ra, dec = directions[index]
    x, y = hammer(longitude(ra), dec)
    scatter!(p, [x], [y]; markercolor=:white, markerstrokecolor=:darkred,
        markershape=shape, markersize=5, label)
end

savefig(p, "celestial_map.png")
