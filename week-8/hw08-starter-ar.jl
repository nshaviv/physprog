using LinearAlgebra: norm

"""
    descent_step(grad, x, step)

أعيدوا نقطة جديدة بعد تحديث واحد باستخدام التدرّج والخطوة الموجبة.
تستوفي المدخلات الشروط الواردة في ورقة الواجب.
"""
function descent_step(grad, x, step)
    # احسبوا التحديث وأعيدوا نتيجته.
end

"""
    descent_trace(f, grad, x0; step, tol=1e-6, maxiter=500)

نفّذوا الانحدار بخطوة ثابتة وأعيدوا النتيجة النهائية وتسلسل قيم الهدف.
تحدّد ورقة الواجب شروط المدخلات وقاعدة التوقّف وحقول الصف المسمّى.
"""
function descent_trace(f, grad, x0; step, tol=1e-6, maxiter=500)
    # تحقّقوا من نقطة البداية وإعدادات البحث ثم سجّلوا مساره.
end
