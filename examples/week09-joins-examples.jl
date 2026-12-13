# DataFrames follow-up — Keyed joins and one scientific-data example.
# From the repository root:
#   julia --project=course_material course_material/examples/week09-joins-examples.jl
# Run on its own, or use --extras with week09-examples.jl.
using DataFrames

# --- 1. Join two tables by student ID ------------------------------------------

students = DataFrame(
    id=[1, 2, 3],
    name=["Alice", "Bob", "Charlie"],
    age=[20, 22, 21]
)

# The grade table includes ID 4, while the student table includes ID 3.
grades = DataFrame(
    id=[1, 2, 4],
    grade=[90, 85, 95]
)

# on=:id means "match values in the id columns", not "match row positions".
# innerjoin keeps only IDs that occur in both tables: Alice and Bob.
result = innerjoin(students, grades, on=:id)
sort!(result, :id)                             # make the displayed order explicit
println(result)
# 2x4 DataFrame: id/name/age/grade, with rows (1,Alice,20,90) and (2,Bob,22,85).
println(result.id)                             # [1, 2]
println(result.grade)                          # [90, 85]

# What if a student has not received a grade? leftjoin preserves all students.
# An unmatched grade becomes missing, which is different from a grade of zero.
left_result = leftjoin(students, grades; on=:id, validate=(true, true))
sort!(left_result, :id)
println(left_result.id)                        # [1, 2, 3]
println(ismissing(left_result[3, :grade]))       # true
# validate checks unique IDs on both sides. Duplicate matches could multiply rows.

# outerjoin preserves every ID from either table, including the unmatched grade.
outer_result = outerjoin(students, grades; on=:id)
sort!(outer_result, :id)
println(outer_result.id)                       # [1, 2, 3, 4]
println(ismissing(outer_result[4, :name]))       # true
println(outer_result[4, :grade])                # 95

# Reordering a table does not change the ID matches.
shuffled_grades = grades[[2, 1, 3], :]
shuffled_result = innerjoin(students, shuffled_grades; on=:id)
sort!(shuffled_result, :id)
println(isequal(result, shuffled_result))        # true
# The two input tables have not changed; each join constructed a new table.

let duplicate_grades = vcat(grades, grades[2:2, :])
    # The second grade for ID 2 creates another result row for Bob.
    duplicated = leftjoin(students, duplicate_grades; on = :id)
    println("Rows after joining with a duplicate grade key: ", nrow(duplicated))  # 4
    # Add validate=(true, true) to reject duplicate IDs instead.
end

# --- 2. One physics case: does illuminance fall as the inverse square? -----------

# PHYSICS BOX — For a compact, steady lamp viewed at a fixed angle, a bundle
# of light spreads over an area proportional to d^2. Subtract the lamp-off
# background for each run before comparing illuminance E (lx) at distances
# d (m). The model E = C/d^2 predicts that doubling d quarters E. It assumes
# stable backgrounds, negligible reflected lamp light, and distances large
# compared with the lamp. The CSV files contain synthetic teaching data.

# joinpath uses the platform's path separator. The macro @__DIR__ gives the
# directory containing this script, so the paths work from any directory.
# The older filenames are also used in the lecture notes.
data_folder = joinpath(@__DIR__, "data")
reading_path = joinpath(data_folder, "week08-lamp.csv")
background_path = joinpath(data_folder, "week08-background.csv")
using CSV
readings = CSV.read(reading_path, DataFrame; missingstring = "NA")
backgrounds = CSV.read(background_path, DataFrame)
println("Raw lamp table: ", size(readings), " ", names(readings))

# A missing value is unknown; a zero reading can be a measurement.
# NaN and Inf are numbers, but isfinite rejects both.
println(missing == 0.0)                         # missing
println(isfinite.([NaN, Inf, 0.0]))              # Bool[0, 0, 1]

# Clean whole rows so each distance stays paired with its reading.
# Apply the physical condition d > 0 after checking the numeric fields.
complete = dropmissing(readings, [:run_id, :distance_cm, :reading_lux])
finite = filter(row -> isfinite(row.distance_cm) && isfinite(row.reading_lux), complete)
positive = filter(row -> row.distance_cm > 0, finite)

# Many readings may share a run ID. The background table must have at most
# one match per ID; validate checks uniqueness only on the right here.
# A left join lets us count readings with no usable background before
# excluding them. Neither input table is changed.
joined = leftjoin(positive, backgrounds; on = :run_id, validate = (false, true))
with_background = dropmissing(joined, :background_lux)
usable = filter(row -> isfinite(row.background_lux), with_background)
excluded = (
    absent = nrow(readings) - nrow(complete),
    nonfinite = nrow(complete) - nrow(finite),
    nonpositive_distance = nrow(finite) - nrow(positive),
    unusable_background = nrow(joined) - nrow(usable),
)
println("Excluded rows by reason: ", excluded)  # 1, 1, 1, 0

usable.distance_m = usable.distance_cm ./ 100
usable.corrected_lux = usable.reading_lux .- usable.background_lux
sort!(usable, [:distance_m, :corrected_lux])
println("Corrected readings at 0.50 m (lx): ", usable.corrected_lux[1:3])
# [396.0, 400.0, 404.0]; their mean should be 400 lx.

# Statistics supplies mean and std. The rule
# :corrected_lux => mean => :mean_lux means apply mean to that column
# and store the result as mean_lux, once per distance.
using Statistics
lamp_summary = combine(
    groupby(usable, :distance_m),
    nrow => :n,
    :corrected_lux => mean => :mean_lux,
    :corrected_lux => std => :sd_lux,
)
sort!(lamp_summary, :distance_m)
# For independent readings with a common variance, s/sqrt(n) estimates
# the standard error of the mean. A shared background error is not included.
lamp_summary.sem_lux = lamp_summary.sd_lux ./ sqrt.(lamp_summary.n)
lamp_summary.scaled = lamp_summary.mean_lux .* lamp_summary.distance_m .^ 2
println("Counts: ", lamp_summary.n)             # [3, 3, 3]
println("Mean illuminance (lx): ", round.(lamp_summary.mean_lux; digits = 3))
println("Mean × distance² (lx m²): ", round.(lamp_summary.scaled; digits = 3))
# [100.0, 99.75, 100.0] is close to constant, as the model predicts.

# Plots compares the corrected readings with a model anchored at the
# first distance. The other two distances are checks on the model curve.
using Plots
dense = range(first(lamp_summary.distance_m), last(lamp_summary.distance_m); length = 200)
lamp_plot = scatter(usable.distance_m, usable.corrected_lux;
    label = "Individual readings", color = :gray, markersize = 2,
    xlabel = "Distance (m)", ylabel = "Corrected illuminance (lx)")
plot!(lamp_plot, dense, first(lamp_summary.scaled) ./ dense .^ 2;
    label = "Inverse square (anchored at 0.50 m)", linewidth = 2)
scatter!(lamp_plot, lamp_summary.distance_m, lamp_summary.mean_lux;
    yerror = lamp_summary.sem_lux, label = "Mean ± SE", markersize = 3)
plot!(lamp_plot; size = (850, 480), left_margin = 5 * Plots.mm,
    bottom_margin = 5 * Plots.mm, legend = :topright)
display(lamp_plot)

# --- 3. Homework bridge: a roster join and exercise counts ----------------------

# The IDs are text so leading zeros survive. This fictional service roster
# is complete: only an unmatched ID means zero days. These sample records
# have valid, nonmissing day totals; a matched invalid value is an error.
exercise_roster = DataFrame(student_id = ["001", "002", "003"], name = students.name)
service = DataFrame(student_id = ["003", "002"], reserve_days = [28, 8])
if !all(days -> days isa Integer && days >= 0, service.reserve_days)
    throw(ArgumentError("Reserve days must be nonnegative integers."))
end
exercise_counts = leftjoin(exercise_roster, service;
    on = :student_id, validate = (true, true))
sort!(exercise_counts, :student_id)
# coalesce replaces a missing value with the supplied default.
exercise_counts.reserve_days = coalesce.(exercise_counts.reserve_days, 0)

# Round up the number of weeks: 8 days waive 2 exercises. At least one
# exercise still counts. From a base of 4, the three counts are 4, 2, 1.
required_exercises(days; base_count = 4) = max(1, base_count - ceil(Int, days / 7))
exercise_counts.best_count = required_exercises.(exercise_counts.reserve_days)
println(select(exercise_counts, :student_id, :reserve_days, :best_count))
