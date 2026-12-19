# מתיקיית השורש של המאגר:
# julia --project=. -i week-8/bonus08-starter-he.jl
using Optim
using Plots

const RAY_LENGTH = 1000.0         # מטר
const INDEX_AT_ENDPOINT = 1.00028 # חסר יחידות
const ATMOSPHERIC_GRADIENT = 2e-6 # מטר בחזקת מינוס אחת
const LIGHT_SPEED = 299_792_458.0 # מטר לשנייה

"""
    ray_score(interior, dx, gamma)

הפרש אורך הדרך האופטי מן המסלול הישר, במילימטרים.
הגבהים היחסיים הפנימיים והמרווח האופקי `dx` נתונים במטרים.
הפרמטר `gamma` נתון במטרים הפוכים. הוסיפו גובה יחסי אפס בשני הקצוות.
"""
function ray_score(interior, dx, gamma)
    # הוסיפו את שני הקצוות וסכמו את תרומות הקטעים.
    return error("השלימו את ray_score לפי הנוסחה בדף הבונוס.")
end

"""
    fit_ray(segments, gamma)

חפשו מינימום מקומי החל מהקרן הישרה. התוצאה כוללת את
המרחקים האופקיים `x` והגבהים היחסיים `h` במטרים, את הפרש
אורך הדרך האופטי `excess_mm` ואת מצב ההתכנסות `converged`.
"""
function fit_ray(segments, gamma)
    if segments < 2
        throw(ArgumentError("השתמשו בשני קטעים לפחות."))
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

# אחרי השלמת הפונקציה, נסו את המקרה הידוע fit_ray(20, 0.0).
# השוו את fit_ray(20, ATMOSPHERIC_GRADIENT) לתוצאה עם 40 קטעים.
# בגרף שרטטו את 100 .* ray.h מול ray.x כדי להציג גובה בסנטימטרים.
