# שבוע 8 — מצעד אחד במורד ועד להתאמת מודל.

using LinearAlgebra: dot, norm
using Plots, Optim

Plots.default(; fontfamily="sans-serif", linewidth=2, gridalpha=0.18, dpi=160, frame=:box)


# 1. ממד אחד: עוקבים אחר השיפוע אל מינימום יחיד

# הפונקציה הריבועית נותנת לנו תוצאה לבדיקה: f(x) = (x - 2)^2 מזערית ב-x = 2.
# ב-x = 0 הנגזרת שלילית, ולכן תנועה ימינה מקטינה את f. כשמחסרים
# כפולה חיובית של הנגזרת, נעים בדיוק בכיוון הזה.
quadratic_1d(x) = (x - 2)^2
slope_1d(x) = 2 * (x - 2)
start_1d = 0.0
step_1d = 0.2
first_1d = start_1d - step_1d * slope_1d(start_1d)
println("1D first update: ", first_1d) # 0.8
println("1D objective after the first update: ", round(quadratic_1d(first_1d); digits=2)) # 1.44

# חשבו מחדש את השיפוע בכל נקודה חדשה. כל עדכון מכפיל כאן
# את המרחק מהמינימום בגורם 1 - 2 * 0.2 = 0.6.
path_1d = [start_1d, first_1d]
for _ in 2:5
    current = last(path_1d)
    push!(path_1d, current - step_1d * slope_1d(current))
end
println("1D iterates: ", round.(path_1d; digits=4))

begin
    axis_1d = range(-0.25, 3.4; length=300)
    p = plot(
        axis_1d,
        quadratic_1d.(axis_1d);
        xlabel="x",
        ylabel="Objective",
        label=false,
        size=(760, 450),
        left_margin=4Plots.mm,
    )
    plot!(
        p,
        path_1d[1:2],
        quadratic_1d.(path_1d[1:2]);
        color=:darkorange,
        arrow=true,
        label="First update",
    )
    scatter!(
        p, path_1d, quadratic_1d.(path_1d); color=:darkorange, label="Start and iterates"
    )
    scatter!(
        p, [2.0], [0.0]; color=:purple, marker=:star5, markersize=7, label="Exact minimum"
    )
    savefig(p, joinpath(@__DIR__, "week08-descent-1d.png"))
    display(p)
end

# עוצרים כשהשיפוע קטן או כשמגיעים למספר העדכונים המרבי. לנגזרת
# סקלרית, norm(g) הוא abs(g); בהמשך אותה פונקציה תטפל בגרדיאנט וקטורי.
"""
    steepest_descent(f, grad, x0; step, tol=1e-6, maxiter=500)

השתמשו בצעד חיובי קבוע ובגרדיאנט נתון. הפונקציות `f` ו-`grad`
מוגדרות בכל הנקודות שהחיפוש מבקר בהן ואינן משנות אותן. `tol` הוא סף חיובי
לנורמת הגרדיאנט, ו-`maxiter` מגביל את מספר העדכונים. גרדיאנט קטן
הוא תנאי עצירה; הוא אפשרי גם במקסימום או בנקודת אוכף.
"""
function steepest_descent(f, grad, x0; step, tol=1e-6, maxiter=500)
    x = float.(x0)
    iterations = 0
    g = grad(x)
    while iterations < maxiter && norm(g) > tol
        x = x - step * g
        iterations += 1
        g = grad(x)
    end
    return (minimizer=x, objective=f(x), iterations=iterations, converged=norm(g) <= tol)
end

# 2. ממד אחד: מתחילים משני צדי הגבעה

# האיבר הליניארי מטה את הבאר הכפולה ומעמיק את הבאר השמאלית.
# גם כאן הצעד עוקב אחר השיפוע המקומי. כשמתחילים מימין, אפשר להגיע
# לבאר הרדודה בלי לעבור מעל הגבעה.
well(x) = (x^2 - 1)^2 + 0.3 * x
well_slope(x) = 4 * x * (x^2 - 1) + 0.3
well_step = 0.05
left_well = steepest_descent(well, well_slope, -0.8; step=well_step)
right_well = steepest_descent(well, well_slope, 0.8; step=well_step)
println(
    "Left local result (x, objective): ",
    round.((left_well.minimizer, left_well.objective); digits=4),
)
println(
    "Right local result (x, objective): ",
    round.((right_well.minimizer, right_well.objective); digits=4),
)
# שני השיפועים כמעט אפס, אבל הריצה השמאלית מסתיימת בערך מטרה נמוך יותר.

# אפשר לשפר את הבחירה של נקודת התחלה יחידה? נסו לחשב ערכים
# על סריג ולהשתמש בדגימה הטובה ביותר כנקודת התחלה לירידה מקומית.
scan_x = range(-2.0, 2.0; length=121)
scan_values = well.(scan_x)
scan_index = argmin(scan_values) # האינדקס של האיבר הקטן ביותר בווקטור.
scan_best = scan_x[scan_index]
refined = steepest_descent(well, well_slope, scan_best; step=well_step)
println("Best grid point, then refined: ", round.([scan_best, refined.minimizer]; digits=4))

begin
    p = plot(
        scan_x,
        scan_values;
        xlabel="x",
        ylabel="Objective",
        label="Objective",
        xlims=(-1.55, 1.55),
        ylims=(-0.48, 2.4),
        size=(760, 450),
    )
    runs = ((-0.8, left_well, :darkorange), (0.8, right_well, :green))
    for (initial, result, color) in runs
        # משרטטים את הצעד הראשון בפועל לאורך הקואורדינטה האופקית.
        next = initial - well_step * well_slope(initial)
        plot!(
            p,
            [initial, next],
            [well(initial), well(next)];
            arrow=true,
            color=color,
            label="First update from $initial",
            linewidth=3,
        )
        scatter!(
            p,
            [result.minimizer],
            [result.objective];
            label=false,
            color=color,
            marker=:diamond,
            markersize=7,
        )
    end
    scatter!(p, [scan_best], [well(scan_best)]; label="Best sampled point", marker=:x)
    savefig(p, joinpath(@__DIR__, "week08-double-well.png"))
    display(p)
end

# 3. שני ממדים: מציירים את פונקציית המטרה לפני שבוחרים כיוון

# כעת אפשר להזיז את הנקודה לאורך שני הצירים. נצייר קווי גובה כדי לראות כיצד
# ערך המטרה משתנה בשתי הקואורדינטות לפני שנחשב גרדיאנט.
# לנקודה z = [x, y] יש שתי קואורדינטות חסרות יחידות. הגורם 4
# גורם לפונקציה לעלות מהר יותר בכיוון y. הערך הנמוך ביותר שלה
# הוא אפס בנקודה [2, -1], שבה שני הריבועים מתאפסים.

# הפונקציה שנרצה למזער:
objective(z) = (z[1] - 2)^2 + 4 * (z[2] + 1)^2
# מיקום המינימום הידוע, לצורך בדיקה:
exact_minimum = [2.0, -1.0]
# נקודת ההתחלה:
start = [0.0, 0.0]

println("Value at the starting point: ", objective(start)) # 8.0

# איך נראה הגרף של הפונקציה?

# קו גובה מחבר נקודות עם אותו ערך של פונקציית המטרה.
# למשל, ב-(0,-1) וב-(2,0) הערך הוא 4. קווי הגובה כאן הם
# אליפסות מקוננות. Plots דוגמת את הפונקציה על סריג ומציירת
# קווים בין הדגימות בגבהים שביקשנו. הסריג משמש לשרטוט.
begin
    # הטווחים האלה נותנים את הקואורדינטות שבהן Plots דוגמת את הפונקציה.
    x_grid = range(-1.0, 5.0; length=161)
    y_grid = range(-2.75, 1.1; length=161)
    levels = [0.25, 1, 2, 4, 8, 12]
    contours = contour(
        x_grid,
        y_grid,
        (x, y) -> objective([x, y]);
        levels=levels,
        color=:gray,
        colorbar=false,
        contour_labels=true,
        aspect_ratio=:equal,
        xlabel="x",
        ylabel="y",
        legend=:topright,
        xlims=(first(x_grid), last(x_grid)),
        ylims=(first(y_grid), last(y_grid)),
    )
    scatter!(contours, [start[1]], [start[2]]; label="Start", color=:black)
    scatter!(contours, [2.0], [-1.0]; label="Minimum", marker=:star5, color=:purple)
end

# 4. מחשבים ומציירים את הגרדיאנט

# גוזרים לפי כל קואורדינטה בתורה, כשהאחרת קבועה.
# הנגזרות הן df/dx = 2(x-2), df/dy = 8(y+1). בראשית הגרדיאנט (-4,8)
# מצביע במעלה, מאונך לקו הגובה דרך נקודת ההתחלה.
# הווקטור ההפוך מצביע במורד. השוו את (-g) = (4,-8) לכיוון
# אל המינימום, (2,-1): לשני הכיוונים שיפועים שונים.

gradient(z) = [2 * (z[1] - 2), 8 * (z[2] + 1)]
g = gradient(start)
println("Gradient at the start: ", g) # [-4.0, 8.0]
println("Direction to the minimum: ", exact_minimum - start) # [2.0, -1.0]

# הסבר גרפי מפורט לקריאה עצמית.
begin
    # מעתיקים את הגרף המקורי כדי לשמור גם גרסה בלי חצים.
    gradient_view = deepcopy(contours)
    # משנים את אורכי החצים כדי שייראו. בחלק הבא מוצג הצעד בפועל.
    for (direction, label, color) in ((g, "Gradient", :red), (-g, "Downhill", :blue))
        tip = start + 0.12 * direction
        plot!(
            gradient_view,
            [start[1], tip[1]],
            [start[2], tip[2]];
            arrow=true,
            label=label,
            color=color,
            linewidth=2,
        )
    end
    plot!(gradient_view, [0, 2], [0, -1]; linestyle=:dash, label="Toward minimum")

    # שומרים על מרחק קבוע כדי להשוות רק את הכיוונים.
    let distance = 0.5
        toward_minimum = exact_minimum - start
        tangent = [g[2], -g[1]]
        directions = (-g, toward_minimum, tangent)
        colors = (:royalblue, :darkorange, :seagreen)
        labels = ("A", "B", "C")
        names = ["C  Tangent", "B  Toward minimum", "A  Negative gradient"]
        local_grid = range(-0.7, 0.7; length=161)
        arrows = contour(
            local_grid,
            local_grid,
            (x, y) -> objective([x, y]);
            levels=[4, 6, 8, 10, 12, 14],
            color=:gray,
            colorbar=false,
            contour_labels=true,
            aspect_ratio=:equal,
            xlabel="x",
            ylabel="y",
            xlims=(-0.7, 0.7),
            ylims=(-0.7, 0.7),
            legend=false,
        )
        angles = range(0.0, 2π; length=181)

        # מוסיפים את המעגל המקווקו:
        plot!(
            arrows,
            start[1] .+ distance .* cos.(angles),
            start[2] .+ distance .* sin.(angles);
            color=:gray,
            linestyle=:dash,
        )

        changes = plot(;
            xlabel="Change in objective",
            yticks=(1:3, names),
            xlims=(-4.9, 0.85),
            ylims=(0.5, 4.0),
            xticks=-4:0,
            legend=:topright,
            legend_columns=2,
        )
        # מוסיפים קו אנכי לגרף:
        vline!(changes, [0.0]; label=false, color=:gray, linestyle=:dash)
        for (i, (direction, color, label)) in enumerate(zip(directions, colors, labels))
            displacement = distance * direction / norm(direction)
            tip = start + displacement
            plot!(
                arrows,
                [start[1], tip[1]],
                [start[2], tip[2]];
                arrow=true,
                color=color,
                linewidth=3,
            )
            label_position = start + 1.18 * displacement
            annotate!(arrows, label_position[1], label_position[2], text(label, 11, color))

            linear_change = dot(g, displacement)
            exact_change = objective(tip) - objective(start)
            row = 4 - i
            plot!(
                changes, [linear_change, exact_change], [row, row]; color=color, label=false
            )
            scatter!(
                changes,
                [linear_change],
                [row];
                marker=:circle,
                color=:white,
                markerstrokecolor=color,
                markerstrokewidth=2,
                markersize=5,
                label=i == 1 ? "Linear estimate" : false,
            )
            scatter!(
                changes,
                [exact_change],
                [row];
                marker=:diamond,
                color=color,
                markerstrokewidth=0,
                markersize=6,
                label=i == 1 ? "Exact change" : false,
            )
        end
        scatter!(arrows, [start[1]], [start[2]]; color=:black, markersize=4)
        annotate!(arrows, -0.58, 0.59, text("(a)", 11, :black))
        annotate!(changes, -4.61, 3.78, text("(b)", 11, :black))
        p = plot(
            arrows,
            changes;
            layout=grid(1, 2; widths=[0.41, 0.59]),
            size=(1020, 430),
            left_margin=4Plots.mm,
            bottom_margin=4Plots.mm,
        )
        savefig(p, joinpath(@__DIR__, "week08-steepest-direction.png"))
        display(p)
    end
end

# 5. מבצעים צעד אחד ואז חוזרים על העדכון במפורש

# קצב הלמידה α מכפיל את הגרדיאנט. ההעתק הוא -α*g;
# אורך הצעד תלוי גם בגודל הגרדיאנט.
step = 0.2
first_step = start - step * g
println("First step: ", round.(first_step; digits=2)) # [0.8, -1.6]
println("Value after one step: ", round(objective(first_step); digits=2)) # 2.88

begin
    one_step = deepcopy(contours)
    plot!(
        one_step,
        [start[1], first_step[1]],
        [start[2], first_step[2]];
        arrow=true,
        label="First update",
        linewidth=2,
    )
    scatter!(one_step, [first_step[1]], [first_step[2]]; label="New point")
end

# מחשבים מחדש את הגרדיאנט בכל נקודה חדשה. כל חיסור מחזיר
# וקטור חדש, כך שהעדכון הבא לא משנה את הווקטור שכבר במסלול.
path = [start, first_step]
for _ in 2:8
    current = last(path)
    push!(path, current - step * gradient(current))
end
println("First four objective values: ", round.(objective.(path[1:4]); digits=4))
# המסלול מזגזג: y + 1 מוכפל ב-1 - 8α. כאשר α = 0.2,
# הגורם הוא -0.6. כאשר α = 0.3, הגורם -1.4 והשגיאה האנכית גדלה.

begin
    many_steps = deepcopy(contours)
    plot!(
        many_steps,
        first.(path),
        last.(path);
        marker=:circle,
        markersize=3,
        linewidth=2,
        label="Eight updates",
    )
    # משתמשים ב-layout כדי להציג כמה גרפים יחד.
    panels = (contours, gradient_view, one_step, many_steps)
    for (panel, label) in zip(panels, ("(a)", "(b)", "(c)", "(d)"))
        annotate!(panel, -0.78, 0.82, text(label, 12, :black))
    end
    p = plot(panels...; layout=(2, 2), size=(1050, 780))
    savefig(p, joinpath(@__DIR__, "week08-descent-paths.png"))
    display(p)
end

# 6. משתמשים באותו פותר עם גרדיאנט וקטורי

# אותו פותר מקבל כעת וקטור בתור x ווקטור בתור grad(x).
descent = steepest_descent(objective, gradient, start; step=step)

# במינימום הגרדיאנט ההתחלתי אפס, ולכן אין צורך בעדכון.
at_minimum = steepest_descent(objective, gradient, exact_minimum; step=step)

# שני העדכונים לא מספיקים להתכנסות:
limited = steepest_descent(objective, gradient, start; step=step, maxiter=2)

# כאן הצעד גדול מדי והחיפוש אינו מתכנס:
too_large = steepest_descent(objective, gradient, start; step=0.3, maxiter=8)

println("Analytic-gradient result: ", round.(descent.minimizer; digits=6))
println(
    "Start at the minimum (updates, converged): ",
    (at_minimum.iterations, at_minimum.converged),
)
println("Two-update budget (updates, converged): ", (limited.iterations, limited.converged))
println("Too-large step raised the objective: ", too_large.objective > objective(start))

# 7. אומדים את הנגזרת מקריאות לפונקציית המטרה

# לנגזרת החלקית ה-i משנים רק את הקואורדינטה ה-i. ההפרש המרכזי הוא
# (f(x + h*e_i) - f(x - h*e_i))/(2h). לכל ניסיון נחוץ עותק משלו:
# כתיבה של plus = x רק נותנת לווקטור הנוכחי שם נוסף.
function numerical_gradient(f, x; h=1e-5)
    g = zeros(length(x))
    point = float.(x)
    for i in eachindex(point)
        plus, minus = copy(point), copy(point)
        plus[i] += h
        minus[i] -= h
        g[i] = (f(plus) - f(minus)) / (2 * h)
    end
    return g
end

# הפותר מצפה לפונקציית גרדיאנט שמקבלת רק את הנקודה.
estimated = x -> numerical_gradient(objective, x)
numerical_descent = steepest_descent(objective, estimated, start; step=step)
println("Numerical gradient at the start: ", round.(estimated(start); digits=6))
println("Numerical-gradient result: ", round.(numerical_descent.minimizer; digits=6))

# מרווח הבדיקה h (Δx) מודד שיפוע; step*g מזיז את נקודת החיפוש. כדאי להשוות
# את המרווח להעתק אופייני בקואורדינטה,
# |α*g[i]|, ולבחור מרווח קטן ממנו כשהחיפוש מתקדם במידה ניכרת.
# זהו כלל אצבע. ליד נקודה סטציונרית,
# ההעתק שואף לאפס, והקטנת h יחד איתו עלולה להחמיר
# את עיגול ההפרש. השוו במקום זאת אומדנים בשני ערכי h סבירים.
#
# בפונקציה הריבועית ההפרש המרכזי מדויק בחשבון מדויק.
# נבדוק פונקציה ממעלה שלישית ליד נקודה שטוחה כדי לראות את השגיאה:
# ההפרש המרכזי של x^3 הוא 3x² + h² במקום 3x².


cubic(x) = x[1]^3
near_flat = [0.001]
for h in (0.01, 0.0001)
    slope = (numerical_gradient(cubic, near_flat; h=h))[1]  # בממד אחד רכיב הגרדיאנט הוא השיפוע.
    println("Cubic slope with h = ", h, ": ", round(slope; digits=9))
end
println("Exact cubic slope there: ", 3 * near_flat[1]^2) # 0.000003

begin
    x = near_flat[1]
    probe_points = range(-0.010, 0.013; length=301)
    p = plot(
        probe_points,
        t -> cubic([t]);
        label="Cubic",
        xlabel="Coordinate x",
        ylabel="Objective",
        size=(760, 450),
    )
    # זה השיפוע המדויק:
    plot!(
        p,
        probe_points,
        t -> cubic([x]) + 3 * x^2 * (t - x);
        label="Tangent at x = 0.001",
        linestyle=:dash,
    )
    # זה השיפוע המתקבל עבור h=0.01 סופי.
    wide_probe = [x - 0.01, x + 0.01]
    plot!(p, wide_probe, wide_probe .^ 3; label="Secant for h = 0.01", marker=:circle)
    scatter!(p, [x], [cubic([x])]; label="Current point", color=:black)
    savefig(p, joinpath(@__DIR__, "week08-derivative-probe.png"))
    display(p)
end

# 8. חוזרים לסריקת הסריג לפני שמשתמשים בה להתאמה

# הסריקה יכולה להחמיץ באר צרה בין דגימות או מחוץ לקטע.
begin
    # עם שש דגימות נוצר פער נראה לעין בין הדגימה הטובה ביותר והמינימום.
    let coarse_grid = range(-1.5, 1.5; length=6)
        scores = well.(coarse_grid)
        best_index = argmin(scores)
        best_x = coarse_grid[best_index]
        landscape = range(-1.55, 1.55; length=401)
        sample_color = :royalblue
        best_color = :darkorange
        refine_color = :seagreen
        scan_plot = plot(;
            xlabel="x",
            ylabel="Objective",
            xticks=collect(coarse_grid),
            ylims=(-0.45, 2.75),
            legend=:top,
            legend_columns=2,
        )
        vline!(
            scan_plot,
            collect(coarse_grid);
            color=:gray,
            linestyle=:dot,
            linewidth=1,
            linealpha=0.65,
            label=false,
        )
        plot!(scan_plot, landscape, well.(landscape); color=:gray, label="Objective curve")
        scatter!(scan_plot, coarse_grid, scores; color=sample_color, label="Grid samples")
        scatter!(
            scan_plot,
            [best_x],
            [scores[best_index]];
            color=best_color,
            marker=:diamond,
            markersize=7,
            label="Best sample",
        )

        refinement = steepest_descent(well, well_slope, best_x; step=well_step)
        local_x = refinement.minimizer
        zoom_x = range(-1.14, -0.86; length=201)
        zoom_plot = plot(
            zoom_x,
            well.(zoom_x);
            color=:gray,
            label=false,
            xlabel="x",
            ylabel="Objective",
            xlims=(first(zoom_x), last(zoom_x)),
            ylims=(-0.32, -0.174),
            legend=:top,
            legend_columns=2,
        )
        trial_x = [best_x]
        for _ in 1:3
            x = last(trial_x)
            push!(trial_x, x - well_step * well_slope(x))
        end
        plot!(
            zoom_plot,
            trial_x[1:2],
            well.(trial_x[1:2]);
            color=refine_color,
            arrow=true,
            linewidth=3,
            label=false,
        )
        scatter!(
            zoom_plot,
            trial_x[2:end],
            well.(trial_x[2:end]);
            color=refine_color,
            markersize=3.5,
            label="First 3 updates",
        )
        scatter!(
            zoom_plot,
            [best_x],
            [scores[best_index]];
            color=best_color,
            marker=:diamond,
            markersize=7,
            label="Best sample",
        )
        scatter!(
            zoom_plot,
            [local_x],
            [refinement.objective];
            color=refine_color,
            marker=:star5,
            markersize=8,
            label="Refined point",
        )
        annotate!(scan_plot, -1.43, 2.55, text("(a)", 11, :black))
        annotate!(zoom_plot, -1.126, -0.184, text("(b)", 11, :black))
        p = plot(
            scan_plot,
            zoom_plot;
            layout=(1, 2),
            size=(1020, 440),
            left_margin=4Plots.mm,
            bottom_margin=4Plots.mm,
        )
        savefig(p, joinpath(@__DIR__, "week08-grid-search.png"))
        display(p)
    end
end

# 9. מתאימים עקומה: כל פרמטר הוא קואורדינטת חיפוש

# פיזיקה — העתק סינתטי של מתנד אידאלי ללא ריסון, שנדגם
# מ-0 עד 6 שניות. ב-t=0 המתנד מתחיל בנקודת קיצון:
# הערך עם הסימן A נותן את ההעתק ההתחלתי יחסית למרכז c.
# הערך המוחלט שלה הוא המשרעת הפיזיקלית. המודל
# x(t)=c+A*cos(ωt) חוזר כל 2π/ω. כאן c ו-A במטרים, ו-ω ברדיאנים לשנייה.
# מניחים שאין סחיפה, ריסון, מופע נוסף שאינו תלוי או רעש מדידה.

model(t, parameters) = parameters[1] + parameters[2] * cos(parameters[3] * t)
times = collect(0.0:0.25:6.0)

# הערכים שנרצה לשחזר:
true_parameters = [0.4, 1.2, 2.3]

# מעבירים תחילה איבר אחד מ-p לכל קריאה, ואחר כך את הווקטור השלם.
let x = [1, 2], p = [10, 20]
    f(x, p) = x + sum(p)
    println("Paired broadcast: ", f.(x, p)) # [11, 22]
    println("Fixed vector: ", f.(x, Ref(p))) # [31, 32]
end
readings = model.(times, Ref(true_parameters))

# ההפסד הוא השגיאה הריבועית הממוצעת (MSE). סטטיסטי כי בריבוע
# היה מסכם את ריבועי השאריות אחרי חלוקה בשונויות המתאימות.
# מחסרים תחזיות מהמדידות, מעלים בריבוע וממצעים. כל מועמד
# [c, A, ω] נותן ערך אחד במטר רבוע, ולכן החיפוש תלת־ממדי.

# הביטוי sum(f, x) סוכם את f(x_i) על כל האיברים.
function fit_loss(parameters, times, readings)
    residuals = readings - model.(times, Ref(parameters))
    return sum(abs2, residuals) / length(readings)
end

# לוכדים את הנתונים כדי שהפותר ישנה רק את וקטור הפרמטרים.
loss = p -> fit_loss(p, times, readings)
fit_gradient = p -> numerical_gradient(loss, p)
guess = [0.0, 0.6, 4.0]
fit_step = 0.03
fit_budget = 1500
one_fit = steepest_descent(loss, fit_gradient, guess; step=fit_step, maxiter=fit_budget)
println("One-start parameters: ", round.(one_fit.minimizer; digits=4))
println("One-start loss (m²): ", round(one_fit.objective; digits=6))
println("One-start converged: ", one_fit.converged)

# בכל ציר יש n ערכי התחלה. מנסים את כל n³ הצירופים וממזערים
# מכל צירוף. משווים את ערכי ההפסד בסוף הריצות.
# התחלות מרובות מגדילות את הסיכוי להגיע לאגן טוב, במחיר חישובי גבוה יותר.
# סריג סופי וטווחי התחלה אינם מבטיחים מינימום גלובלי.
# הטווחים בוחרים התחלות; החיפוש המקומי יכול לצאת מהם.
n = 4
offsets = range(-0.2, 0.8; length=n)
amplitudes = range(0.5, 1.7; length=n)
frequencies = range(1.4, 4.4; length=n)
starts = [[c, a, w] for c in offsets for a in amplitudes for w in frequencies]
fits = [
    steepest_descent(loss, fit_gradient, p; step=fit_step, maxiter=fit_budget) for
    p in starts
]
best_index = argmin([fit.objective for fit in fits])
best_fit = fits[best_index]
println("Starting points tried: ", length(starts)) # 64
println("Best multistart parameters: ", round.(best_fit.minimizer; digits=4))
println("Best multistart loss (m²): ", round(best_fit.objective; sigdigits=4))
println("Best multistart converged: ", best_fit.converged)

begin
    dense_times = range(first(times), last(times); length=401)
    p = scatter(
        times,
        readings;
        ylabel="Displacement (m)",
        label="Samples",
        color=:black,
        legend=:top,
        legend_columns=2,
        ylims=(-1.0, 2.6),
    )
    plot!(
        p,
        dense_times,
        model.(dense_times, Ref(guess));
        label="Initial guess",
        linestyle=:dash,
        color=:steelblue,
    )
    plot!(
        p,
        dense_times,
        model.(dense_times, Ref(one_fit.minimizer));
        label="One-start fit",
        color=:darkorange,
    )
    plot!(
        p,
        dense_times,
        model.(dense_times, Ref(best_fit.minimizer));
        label="Best multistart fit",
        color=:green,
    )
    residuals = plot(; xlabel="Time (s)", ylabel="Residual (m)", legend=false)
    for (fit, color, marker) in
        ((one_fit, :darkorange, :circle), (best_fit, :green, :diamond))
        scatter!(
            residuals,
            times,
            readings - model.(times, Ref(fit.minimizer));
            color=color,
            marker=marker,
            markersize=4,
        )
    end
    comparison = plot(p, residuals; layout=(2, 1), link=:x, size=(820, 650))
    savefig(comparison, joinpath(@__DIR__, "week08-oscillator-fit.png"))
    display(comparison)

    # מפזרים את 16 ההתחלות בכל תדירות לרוחב כדי שכולן ייראו.
    p = plot(;
        yscale=:log10,
        xlabel="Starting frequency (rad/s)",
        ylabel="Final MSE (m²)",
        xticks=(collect(frequencies), string.(frequencies)),
        legend=:right,
        size=(760, 450),
    )
    for (j, frequency) in enumerate(frequencies)
        final_losses = [fits[k].objective for k in j:n:length(fits)]
        positions = frequency .+ range(-0.18, 0.18; length=length(final_losses))
        scatter!(
            p,
            positions,
            max.(final_losses, eps(Float64));
            color=:steelblue,
            label=j == 1 ? "Grid starts" : false,
            markersize=3.5,
        )
    end
    scatter!(p, [guess[3]], [one_fit.objective]; label="Single guess", marker=:star5)
    savefig(p, joinpath(@__DIR__, "week08-multistart.png"))
    display(p)
end

# 10. מבקשים מ-Optim לפתור את אותה בעיית התאמה

if "--no-optim" ∉ ARGS
    using Optim
    using Random: seed!

    # כשמקבלת רק את פונקציית המטרה, Optim יכולה לאמוד את הנגזרות הדרושות.
    optim_start = [1.0, 1.0, 0.1]
    local_result = Optim.optimize(loss, optim_start, Optim.GradientDescent())
    optim_fits = [Optim.optimize(loss, p, Optim.GradientDescent()) for p in starts]
    best_optim = optim_fits[argmin(Optim.minimum.(optim_fits))]

    # חישול יכול לקבל צעדים במעלה ולצאת מאגן משיכה. זרע קבוע
    # מאפשר לשחזר את ההשוואה בסביבת הקורס.
    seed!(8)
    short_anneal = Optim.optimize(
        loss, optim_start, Optim.SimulatedAnnealing(), Optim.Options(; iterations=1000)
    )
    seed!(8)
    long_anneal = Optim.optimize(
        loss, optim_start, Optim.SimulatedAnnealing(), Optim.Options(; iterations=10000)
    )
    # שיטת BFGS מעריכה עקמומיות משינויי הגרדיאנט ומעדנת את התוצאה מקומית.
    polished = Optim.optimize(loss, Optim.minimizer(long_anneal), Optim.BFGS())
    optim_runs = (
        ("GradientDescent, one start", local_result),
        ("GradientDescent, best of 64", best_optim),
        ("Annealing, 1000 iterations", short_anneal),
        ("Annealing, 10000 iterations", long_anneal),
        ("BFGS after annealing", polished),
    )
    for (label, result) in optim_runs
        println(
            label,
            ": ",
            round.(Optim.minimizer(result); digits=4),
            ", MSE = ",
            round(Optim.minimum(result); sigdigits=5),
            ", converged = ",
            Optim.converged(result),
        )
    end

    begin
        p = scatter(
            times,
            readings;
            xlabel="Time (s)",
            ylabel="Displacement (m)",
            label="Samples",
            color=:black,
            size=(820, 460),
            xlims=(-0.05, 3.05),
            ylims=(-1.0, 2.65),
            legend=:top,
            legend_columns=2,
        )
        for (label, result, style) in (
            ("Low-frequency grid fit", best_optim, :solid),
            ("Annealing: 1,000 iterations", short_anneal, :dot),
            ("Annealing: 10,000 iterations", long_anneal, :dash),
            ("BFGS after annealing", polished, :solid),
        )
            plot!(
                p,
                dense_times,
                model.(dense_times, Ref(Optim.minimizer(result)));
                label=label,
                linestyle=style,
            )
        end
        savefig(p, joinpath(@__DIR__, "week08-optim.png"))
        display(p)
    end
end
