# Week 9 — Dictionaries, DataFrames, and CSV files
# From the repository root:
#   julia --project=course_material course_material/examples/week09-examples.jl
# Add --extras after the filename to run all the optional examples too.
# The script prints results explicitly. In the REPL, a final expression
# can also be displayed automatically.

# --- 0. Symbols: names that we can pass to functions ----------------------------

age = 99.0
column_label = :age
label_text = "age"
println(age)                                    # 99.0: the value of a variable
println(typeof(column_label))                   # Symbol
println(typeof(label_text))                      # String
println(column_label == label_text)              # false
println(Symbol(label_text) == column_label)      # true
println(String(column_label))                    # age
# println prints the symbol's name (age); the REPL displays it as :age.

profile = (name = "Alice", age = 20)
println(profile.age)                            # 20
println(profile[column_label])                   # 20: use the field name as data

# --- 1. Dictionaries: look up, add, and replace values --------------------------

# => constructs a Pair. Dict takes key => value pairs and looks up values by key.
entry = :age => 20
println(entry.first, ": ", entry.second)         # age: 20
data = Dict(:name => "Alice", entry, :grade => 90.0)
println(data[:name])                            # Alice
println(data[:age])                             # 20

data[:group] = "A"                               # new key: add a pair
println(data[:group])                            # A
data[:age] = 21                                  # existing key: replace its value
println(data[:age])                              # 21

println(haskey(data, :grade))                    # true
delete!(data, :grade)                            # !: change the dictionary
println(haskey(data, :grade))                    # false
println(get(data, :grade, "not recorded"))       # not recorded

# Changing a vector used as a key can break lookup. See the optional example below.

# --- Reference comparison of collection types ----------------------------------

#=
Feature          Array           Tuple           NamedTuple        Dict              DataFrame
-------------------------------------------------------------------------------------------------------
Dimensions       1D, 2D, ...     1D              1D                Key-value         2D table
Element types    Usually same    Can differ      Can differ        Can differ        Per column
Mutable          Yes             No              No                Yes               Yes
Size change      Yes (Vector)    No              No                Yes               Yes
Access by        Integer index   Integer index   Index or name     Key               Row & column
Index starts     1               1               1                 N/A               1
Keys/names       No              No              Symbols           Any hashable type  Strings/Symbols
Ordered          Yes             Yes             Yes               Not guaranteed    Yes
Typical use      Numerical data  Fixed sequence  Named records     Flexible lookup   Tabular data
-------------------------------------------------------------------------------------------------------
Example:
Array       a = [10, 20, 30]                    a[1]
Tuple       t = (10, "hello", 3.0)               t[2]
NamedTuple  nt = (x=10, y="hello")               nt.x
Dict        d = Dict(:x=>10, :y=>"hello")        d[:x]
DataFrame   df = DataFrame(x=[1,2], y=[3,4])    df[!, :x]
=#

# --- 2. Get to know a single DataFrame ------------------------------------------

# Work with the supplied teaching extract of the Palmer Penguins data
# (Horst, Hill, and Gorman: https://doi.org/10.5281/zenodo.3960218).
# CSV loads the measurements into a DataFrame. We'll return to file I/O
# at the end. @__DIR__ gives this script's directory; joinpath builds the path.
using CSV, DataFrames

penguin_path = joinpath(@__DIR__, "data", "penguins.csv")
raw_penguins = CSV.read(penguin_path, DataFrame)
println(size(raw_penguins))                     # (344, 7): rows, columns
println(nrow(raw_penguins))                     # 344
println(ncol(raw_penguins))                     # 7
println(names(raw_penguins))                    # column labels as strings
println(propertynames(raw_penguins))            # the same labels as Symbols

# Read one cell, a row, or a rectangular slice. Each row is one penguin.
mass_column = :body_mass_g
println(raw_penguins[2, mass_column])            # 3800 g
second_penguin = raw_penguins[2, :]
println(second_penguin.species)                 # Adelie
println(raw_penguins[1:3, [:species, :island, mass_column]])

# df[!, :column] refers to the stored vector; df[:, :column] copies it.
# Here ! is an indexing selector. Try the difference on a small separate table.
let table = DataFrame(value = [1.0, 2.0])
    shared = table[!, :value]
    separate = table[:, :value]
    shared[1] = 9.0
    println(table.value)                        # [9.0, 2.0]
    println(separate)                            # [1.0, 2.0]
end

# Two rows lack mass and flipper length. Keep the raw table and make a new
# one for calculations that need both measurements. Missing sex is irrelevant
# to those calculations, so it is not a reason to discard a row here.
println("Missing masses: ", count(ismissing, raw_penguins.body_mass_g))  # 2
penguins = dropmissing(raw_penguins, [:body_mass_g, :flipper_length_mm])
println("Penguins with mass and flipper length: ", nrow(penguins))       # 342

# Add a computed column in kilograms and a Boolean flag for the exercise.
# The 5 kg cutoff is just an example filter, not a biological classification.
penguins.body_mass_kg = penguins.body_mass_g ./ 1000
penguins.at_least_5kg = penguins.body_mass_kg .>= 5
penguins[!, :row_number] = collect(1:nrow(penguins))  # one vector entry per row
println(first(penguins[:, [:row_number, :body_mass_g, :body_mass_kg, :at_least_5kg]], 3))

# --- 3. Select columns, filter rows, and transform values -----------------------

selected = select(penguins, :species, :body_mass_kg)
println(names(selected))                        # ["species", "body_mass_kg"]
println(isequal(selected, penguins[:, [:species, :body_mass_kg]]))  # true

# filter passes one row at a time to the anonymous function.
gentoo = filter(row -> row.species == "Gentoo", penguins)
println("Gentoo penguins with both measurements: ", nrow(gentoo))        # 123

# With indexing, a Boolean vector marks the rows to keep. The dots make
# the comparisons and logical operators act row by row.
heavy_long_flipper = penguins[penguins.at_least_5kg .& (penguins.flipper_length_mm .>= 210), :]
adelie_or_gentoo = penguins[(penguins.species .== "Adelie") .| (penguins.species .== "Gentoo"), :]
outside_biscoe = penguins[.!(penguins.island .== "Biscoe"), :]
println("At least 5 kg and at least 210 mm: ", nrow(heavy_long_flipper))  # 64
println("Adelie or Gentoo: ", nrow(adelie_or_gentoo))                    # 274
println("Recorded outside Biscoe: ", nrow(outside_biscoe))               # 175

# DataFrames reads source => function => destination as a rule.
# Here transform gives the whole flipper-length column to the function.
with_cm = transform(penguins, :flipper_length_mm => (lengths -> lengths ./ 10) => :flipper_length_cm)
println(with_cm.flipper_length_cm[1:3])           # [18.1, 18.6, 19.5]
println(penguins.flipper_length_mm[1:3])           # [181, 186, 195], unchanged

# --- 4. Summarize one column, then summarize groups -----------------------------

# Statistics supplies mean and std. Here the body-mass column is a vector;
# the same functions work on a numerical vector without a DataFrame.
using Statistics

mass_kg = penguins.body_mass_kg
println("Total measured mass (kg): ", round(sum(mass_kg); digits = 3))   # 1437.0
println("Mean body mass (kg): ", round(mean(mass_kg); digits = 3))
println("Minimum and maximum (kg): ", (minimum(mass_kg), maximum(mass_kg)))
println("Sample standard deviation (kg): ", round(std(mass_kg); digits = 3))

# First inspect one group to see what groupby collects.
groups = groupby(penguins, :species)
adelie = groups[("Adelie",)]
println(adelie.body_mass_kg[1:3])                # [3.75, 3.8, 3.25]

# combine applies the same source => function => destination rule to each
# group. nrow takes the whole group, so it needs no source column.
group_summary = combine(groups, :body_mass_kg => mean => :mean_mass_kg, nrow => :count)
sort!(group_summary, :species)
println(group_summary)
# Adelie: 3.701 kg (151), Chinstrap: 3.733 kg (68), Gentoo: 5.076 kg (123).
# These describe the retained observations, including variation within each species.

# --- 5. Write and read a CSV; let Julia close a file ----------------------------

# CSV writes the summary to a text file and reads it back into a DataFrame.
# joinpath builds the output path. The temporary folder is removed afterward.
mktempdir() do folder
    path = joinpath(folder, "penguin-species-summary.csv")
    CSV.write(path, group_summary)
    reloaded = CSV.read(path, DataFrame)
    println(round.(reloaded.mean_mass_kg; digits = 3))  # [3.701, 3.733, 5.076]

    # The do block supplies a function to open. Julia gives that function
    # the open file handle and closes the file when the block exits.
    open(path, "r") do io
        println(readline(io))                    # species,mean_mass_kg,count
    end
end

# --- 6. One left join: match student records by ID ------------------------------

roster = DataFrame(student_id = ["001", "002", "003"], name = ["Alice", "Bob", "Charlie"])
service_days = DataFrame(student_id = ["003", "001"], reserve_days = [8, 7])

# The roster is on the left, so every roster row stays. on matches IDs even
# when the rows are in different orders. validate checks both IDs for duplicates.
matched_roster = leftjoin(roster, service_days; on = :student_id, validate = (true, true))
sort!(matched_roster, :student_id)
println(matched_roster.reserve_days)              # [7, missing, 8]
# Keep the missing entry visible: the gradebook homework supplies the rule
# for when a missing match means zero service days.

# --- Optional examples: dictionaries, transformations, and more joins ----------

if "--extras" in ARGS
    println("\nOptional examples")

    # Julia allows a vector as a dictionary key. Mutating it can make lookup
    # fail, so use an immutable tuple to keep these coordinates as a key.
    let
        coordinates = [5, 6, 7]
        stable_key = Tuple(coordinates)
        risky = Dict(:name => "Alice", coordinates => 20, "A" => 90.0)
        stable = Dict(stable_key => 20)
        println(risky[coordinates])               # 20 before mutation
        push!(coordinates, 8)
        # get lets the demonstration continue if indexing would throw KeyError.
        println(get(risky, coordinates, "key not found after mutation"))
        println(stable[stable_key])               # 20: the tuple is still (5, 6, 7)
    end

    points = Dict("A" => 1, "B" => 2, "C" => 3, "D" => 4, "E" => 5)
    letters = ["A", "B", "A"]
    total_points = sum(points[letter] for letter in letters)
    println(total_points)                         # 4
    # Dictionary iteration order is not a sorting rule. keys(data) and
    # values(data) visit individual parts; empty!(data) removes all entries.
    for (key, value) in data
        println("$key = $value")
    end

    # ByRow passes a single length at a time, so / needs no dot.
    row_cm = transform(
        penguins, :flipper_length_mm => ByRow(length -> length / 10) => :flipper_length_cm,
    )
    println(row_cm.flipper_length_cm == with_cm.flipper_length_cm)

    # The ! versions modify the working copy, leaving penguins alone.
    working = copy(penguins)
    select!(working, :species, :flipper_length_mm)
    transform!(working, :flipper_length_mm => (lengths -> lengths ./ 10) => :flipper_length_cm)
    println(names(working))                       # ["species", "flipper_length_mm", "flipper_length_cm"]

    # Inner, left, and outer joins; duplicate keys; lamp calibration;
    # and the fictional gradebook join.
    include(joinpath(@__DIR__, "week09-joins-examples.jl"))
end
