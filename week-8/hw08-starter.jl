using LinearAlgebra: norm

"""
    descent_step(grad, x, step)

Return one fresh downhill point for the supplied gradient and positive rate.
The inputs satisfy the conditions in the handout.
"""
function descent_step(grad, x, step)
    # TODO: Compute and return one update.
end

"""
    descent_trace(f, grad, x0; step, tol=1e-6, maxiter=500)

Run fixed-step descent and return the final result and objective history.
See the handout for the input checks, stopping rule, and named tuple.
"""
function descent_trace(f, grad, x0; step, tol=1e-6, maxiter=500)
    # TODO: Validate the starting point and controls, then trace the search.
end
