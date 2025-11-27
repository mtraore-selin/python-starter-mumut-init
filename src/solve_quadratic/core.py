from __future__ import annotations

from typing import List


def solve_quadratic(a: float, b: float, c: float) -> List[float]:
    """
    Solve a quadratic equation of the form: a x² + b x + c = 0.

    Behaviour:
    - a ≠ 0: regular quadratic equation
    - a = 0: falls back to linear equation b x + c = 0
    - No real solutions: returns an empty list

    Returns:
        A list of real solutions (0, 1, or 2 values).
    """

    # Linear / degenerate cases
    if a == 0.0:
        if b == 0.0:
            # Equation reduces to c = 0:
            #  - c != 0 → no solution
            #  - c == 0 → infinite solutions
            # In both cases, we return [] by design.
            return []

        # Linear equation: b x + c = 0 → x = -c / b
        return [-c / b]

    # Discriminant
    discriminant = b * b - 4.0 * a * c

    if discriminant < 0.0:
        # No real roots
        return []

    if discriminant == 0.0:
        # One repeated real root: x = -b / (2a)
        return [-b / (2.0 * a)]

    # Two distinct real roots
    sqrt_d = discriminant ** 0.5
    x1 = (-b + sqrt_d) / (2.0 * a)
    x2 = (-b - sqrt_d) / (2.0 * a)

    # Deterministic order: larger root first (helps mutation testing)
    return [x1, x2] if x1 >= x2 else [x2, x1]
