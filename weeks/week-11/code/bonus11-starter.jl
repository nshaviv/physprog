using Plots

include(joinpath(@__DIR__, "mars-forward.jl"))

function setting_azimuth(latitude_deg, dec_deg)
    # TODO: validate the angles, check for a westward crossing, and return its bearing.
    error("Complete setting_azimuth")
end

function run_bonus()
    days = -60:120
    declinations = [historical_declination(day, MARS) for day in days]
    figure = plot(; xlabel="Days from model epoch",
        ylabel="Setting bearing (degrees from north)", legend=:bottomright)
    hline!(figure, [270.0]; label="Due west", color=:gray, linestyle=:dash)
    for latitude in (55.9, 70.0)
        bearings = [setting_azimuth(latitude, dec) for dec in declinations]
        # NaN breaks the line on dates with no setting.
        plot!(figure, days, coalesce.(bearings, NaN); label="$(latitude)° N", linewidth=2)
        println("$(latitude)° N: ", count(ismissing, bearings), " days without a setting")
    end
    savefig(figure, "bonus11-setting.png")
end

if abspath(PROGRAM_FILE) == @__FILE__
    run_bonus()
end
