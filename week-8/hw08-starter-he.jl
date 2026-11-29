using LinearAlgebra: norm

"""
    descent_step(grad, x, step)

החזירו נקודה חדשה אחרי עדכון אחד לפי הגרדיאנט וגודל הצעד החיובי.
הקלטים עומדים בתנאים שבדף התרגיל.
"""
function descent_step(grad, x, step)
    # השלימו את החישוב והחזירו את תוצאת העדכון.
end

"""
    descent_trace(f, grad, x0; step, tol=1e-6, maxiter=500)

הריצו ירידה תלולה עם גודל צעד קבוע והחזירו את התוצאה ואת ערכי המטרה.
בדף התרגיל מופיעים תנאי הקלט, כלל העצירה ושדות הטאפל.
"""
function descent_trace(f, grad, x0; step, tol=1e-6, maxiter=500)
    # בדקו את נקודת ההתחלה ואת הפרמטרים, ואז תעדו את החיפוש.
end
