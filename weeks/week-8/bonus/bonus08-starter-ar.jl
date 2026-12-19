# من المجلّد الجذر للمستودع:
# julia --project=. -i week-8/bonus08-starter-ar.jl
using Optim
using Plots

const RAY_LENGTH = 1000.0         # متر
const INDEX_AT_ENDPOINT = 1.00028 # بلا وحدات
const ATMOSPHERIC_GRADIENT = 2e-6 # مقلوب المتر
const LIGHT_SPEED = 299_792_458.0 # متر في الثانية

"""
    ray_score(interior, dx, gamma)

الفرق عن طول المسار البصري للشعاع المستقيم، بالمليمتر.
الارتفاعات الداخلية والفاصل الأفقي `dx` بالمتر، ووحدة `gamma` مقلوب المتر.
أضيفوا ارتفاعًا نسبيًا صفرًا عند كل نهاية.
"""
function ray_score(interior, dx, gamma)
    # أضيفوا النهايتين واجمعوا مساهمات القطع.
    return error("أكملوا ray_score بالصيغة الواردة في ورقة المسألة.")
end

"""
    fit_ray(segments, gamma)

ابحثوا عن حدّ أدنى محلي انطلاقًا من الشعاع المستقيم. تتضمّن النتيجة
المسافات الأفقية `x` والارتفاعات النسبية `h` بالمتر، وفرق طول المسار
البصري `excess_mm`، وحالة التقارب `converged`.
"""
function fit_ray(segments, gamma)
    if segments < 2
        throw(ArgumentError("استخدموا قطعتين على الأقل."))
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

# بعد إكمال الدالة جرّبوا الحالة المعروفة fit_ray(20, 0.0).
# قارنوا fit_ray(20, ATMOSPHERIC_GRADIENT) بنتيجة الأربعين قطعة.
# ارسموا 100 .* ray.h مقابل ray.x لعرض الارتفاع بالسنتيمتر.
