# The forward model from Chapter 11, collected here for the Week 12 fit.
# Times are days from the model epoch near January 1, 1600 (00:00 Gregorian).
# The orbital elements use J2000 ecliptic axes; stored angles are in degrees.

function kepler_anomaly(theta, e)
    isfinite(theta) || throw(ArgumentError("mean anomaly must be finite"))
    0 <= e < 1 || throw(DomainError(e, "eccentricity must be in [0, 1)"))
    wrapped_theta = mod(theta, 2pi)
    if e == 0 || wrapped_theta == 0
        return wrapped_theta
    end

    lo, hi = 0.0, 2pi
    for iteration in 1:60
        mid = (lo + hi) / 2
        residual = mid - e * sin(mid) - wrapped_theta
        if residual == 0 || hi - lo <= 1e-12
            return mid
        elseif residual < 0
            lo = mid
        else
            hi = mid
        end
    end
    error("Kepler solve did not reach its tolerance")
end

function orbital_xy(a, e, E)
    a > 0 && isfinite(a) || throw(DomainError(a, "invalid semimajor axis"))
    0 <= e < 1 || throw(DomainError(e, "eccentricity must be in [0, 1)"))
    return a * (cos(E) - e), a * sqrt(1 - e^2) * sin(E)
end

struct OrbitParameters
    a::Float64
    e::Float64
    i::Float64
    n::Float64
    Ω::Float64
    ω::Float64
    M0::Float64
end

function rotate_z(angle)
    c, s = cos(angle), sin(angle)
    return [c -s 0; s c 0; 0 0 1]
end

function rotate_x(angle)
    c, s = cos(angle), sin(angle)
    return [1 0 0; 0 c -s; 0 s c]
end

function heliocentric(elements::OrbitParameters, t)
    theta = deg2rad(elements.M0 + elements.n * t)
    E = kepler_anomaly(theta, elements.e)
    x, y = orbital_xy(elements.a, elements.e, E)
    r = rotate_z(deg2rad(elements.ω)) * [x, y, 0.0]
    r = rotate_x(deg2rad(elements.i)) * r
    return rotate_z(deg2rad(elements.Ω)) * r
end

const EARTH = OrbitParameters(
    1.000001, 0.016853, 0.052404, 0.985607, 355.777916, 105.93734, 3.725488
)
const MARS = OrbitParameters(
    1.523777, 0.092999, 1.88184, 0.523989, 50.727771, 283.539037, 141.282667
)
const OBLIQUITY_DEG = 23.4392911

function equatorial_sightline(t, mars; earth=EARTH, obliquity_deg=OBLIQUITY_DEG)
    line_of_sight = heliocentric(mars, t) - heliocentric(earth, t)
    if all(iszero, line_of_sight)
        throw(DomainError(t, "zero line of sight"))
    end
    return rotate_x(deg2rad(obliquity_deg)) * line_of_sight
end

function sky_coordinates(t, mars; earth=EARTH, obliquity_deg=OBLIQUITY_DEG)
    x, y, z = equatorial_sightline(t, mars; earth, obliquity_deg)
    projection = hypot(x, y)
    ra_deg = missing
    if projection > 1e-12 * hypot(projection, z)
        ra_deg = mod(atand(y, x), 360)
    end
    dec_deg = atand(z, projection)
    return (ra_deg=ra_deg, dec_deg=dec_deg)
end

function declination(t, mars; earth=EARTH, obliquity_deg=OBLIQUITY_DEG)
    direction = sky_coordinates(t, mars; earth=earth, obliquity_deg=obliquity_deg)
    return direction.dec_deg
end

# IAU 2006 pure precession from J2000 to the mean equator/equinox near 1600:
# second result of ERFA bp06(2451545.0, 2305447.5 - 2451545.0).
const J2000_TO_1600 = [
     0.995257075428546  0.089190813120043  0.038837516197653
    -0.089190840252444  0.996013043299820 -0.001735393815474
    -0.038837453887716 -0.001736787729481  0.999244032128240
]

function historical_declination(t, mars)
    x, y, z = J2000_TO_1600 * equatorial_sightline(t, mars)
    return atand(z, hypot(x, y))
end
