using CSV, DataFrames, Statistics

const EXERCISE_COLUMNS = [:ex1, :ex2, :ex3, :ex4, :ex5, :ex6]

function load_inputs(folder)
    grades = CSV.read(
        joinpath(folder, "grades.csv"), DataFrame; types=String, missingstring=""
    )
    service = CSV.read(
        joinpath(folder, "reserve_service.csv"), DataFrame; types=String, missingstring=""
    )
    return (grades=grades, service=validate_roster_inputs(grades, service))
end

# The loader preserves U and NA as text and blank cells as missing.
# tryparse(Float64, text) returns nothing if the token is not a number.
function parse_mark(text)
    ismissing(text) && return missing
    return tryparse(Float64, text)
end

function validate_roster_inputs(grades, service)
    for ids in (grades.student_id, service.student_id)
        if any(id -> ismissing(id) || isempty(strip(id)), ids)
            throw(ArgumentError("missing student ID"))
        end
        allunique(ids) || throw(ArgumentError("duplicate student ID"))
    end

    roster = copy(service)
    roster.reserve_days = map(roster.reserve_days) do text
        ismissing(text) && throw(ArgumentError("missing service days"))
        days = tryparse(Int, text)
        if isnothing(days) || days < 0
            throw(ArgumentError("invalid service days"))
        end
        return days
    end

    return roster
end

function match_roster(grades, service)
    # Inputs were checked by load_inputs. Return (rows=..., unmatched=...).
    return error("Complete Part A")
end

valid_mark(x) = x isa Real && isfinite(x) && 0 <= x <= 100

function calculate_grade(row)
    # Return (exercises_counted=..., course_grade=..., status=...).
    return error("Complete Part B")
end

function summarize_grades(values)
    # Return (n=..., mean=..., sample_sd=...) for a vector of calculated grades.
    return error("Complete Part C")
end

# The driver calls the three assignment functions, then assembles the output table.
function build_report(inputs, grade_row, summarize; match=match_roster)
    matched = match(inputs.grades, inputs.service)
    report = select(matched.rows, :student_id, :name, :reserve_days)
    marks = grade_row.(eachrow(matched.rows))
    report.exercises_counted = Int[mark.exercises_counted for mark in marks]
    report.course_grade = Union{Missing, Int}[mark.course_grade for mark in marks]
    report.status = String[mark.status for mark in marks]

    participants = count(text -> valid_mark(parse_mark(text)), matched.rows.final_A)
    calculated = collect(skipmissing(report.course_grade))
    passing = filter(>=(60), calculated)
    return (
        report = report,
        unmatched = matched.unmatched,
        participants = participants,
        uncalculable = participants - length(calculated),
        all = summarize(calculated),
        passing = summarize(passing),
    )
end

if abspath(PROGRAM_FILE) == @__FILE__
    result = build_report(load_inputs(@__DIR__), calculate_grade, summarize_grades)
    CSV.write(joinpath(@__DIR__, "grade-report.csv"), result.report)
    println("Unmatched service IDs: ", result.unmatched)
    println("Moed A participants: ", result.participants)
    println("Participants with no calculated grade: ", result.uncalculable)
    println("Calculated grades: ", result.all)
    println("Passing grades: ", result.passing)
end
