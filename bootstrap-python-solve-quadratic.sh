#!/usr/bin/env bash
set -euo pipefail

log() {
  echo -e "\033[1;32m[INFO]\033[0m $*"
}

err() {
  echo -e "\033[1;31m[ERROR]\033[0m $*" >&2
  exit 1
}

log "Creating project structure..."
mkdir -p src/solve_quadratic tests || err "Failed to create directories"

log "Writing pyproject.toml..."
cat <<'EOF' > pyproject.toml
[build-system]
requires = ["setuptools>=61.0", "wheel"]
build-backend = "setuptools.build_meta"

[project]
name = "solve-quadratic"
version = "0.1.0"
description = "Quadratic equation solver with tests and mutation testing (mutmut)"
requires-python = ">=3.10"
authors = [
  { name = "Your Name", email = "you@example.com" }
]

[project.optional-dependencies]
dev = [
  "pytest>=8.0.0",
  "mutmut>=2.4.0"
]

[tool.mutmut]
paths_to_mutate = "src/solve_quadratic"
tests_dir = "tests"
runner = "python -m pytest -q"
EOF

log "Writing pytest.ini..."
cat <<'EOF' > pytest.ini
[pytest]
minversion = 8.0
addopts = -q
testpaths = tests
pythonpath = src
EOF

log "Writing src/solve_quadratic/__init__.py..."
cat <<'EOF' > src/solve_quadratic/__init__.py
from .core import solve_quadratic

__all__ = ["solve_quadratic"]
EOF

log "Writing src/solve_quadratic/core.py..."
cat <<'EOF' > src/solve_quadratic/core.py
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
EOF

log "Writing tests/test_solve_quadratic.py..."
cat <<'EOF' > tests/test_solve_quadratic.py
from __future__ import annotations

from math import isclose

from solve_quadratic.core import solve_quadratic


def assert_float_list_equal(actual, expected, tol=1e-9):
    assert len(actual) == len(expected), f"length mismatch: {actual} vs {expected}"
    for a, e in zip(actual, expected):
        assert isclose(a, e, rel_tol=tol, abs_tol=tol), f"{a} != {e} within {tol}"


def test_two_distinct_roots_unit_a():
    roots = solve_quadratic(1.0, -3.0, 2.0)  # x² - 3x + 2 = 0 → 1 and 2
    assert_float_list_equal(roots, [2.0, 1.0])


def test_two_distinct_roots_non_unit_a():
    roots = solve_quadratic(2.0, 3.0, -2.0)  # 2x² + 3x - 2 = 0 → 0.5 and -2
    assert_float_list_equal(roots, [0.5, -2.0])


def test_single_root_unit_a():
    roots = solve_quadratic(1.0, -2.0, 1.0)  # (x - 1)² = 0
    assert_float_list_equal(roots, [1.0])


def test_single_root_non_unit_a():
    roots = solve_quadratic(2.0, 4.0, 2.0)  # 2(x + 1)² = 0 → -1
    assert_float_list_equal(roots, [-1.0])


def test_no_real_roots():
    roots = solve_quadratic(1.0, 1.0, 1.0)  # discriminant < 0
    assert roots == []


def test_linear_equation_simple():
    roots = solve_quadratic(0.0, 4.0, 2.0)  # 4x + 2 = 0 → -0.5
    assert_float_list_equal(roots, [-0.5])


def test_linear_equation_negative_b():
    roots = solve_quadratic(0.0, -3.0, 6.0)  # -3x + 6 = 0 → 2
    assert_float_list_equal(roots, [2.0])


def test_degenerate_no_solution_constant_non_zero():
    roots = solve_quadratic(0.0, 0.0, 5.0)
    assert roots == []


def test_degenerate_infinite_solutions_treated_as_no_solution():
    roots = solve_quadratic(0.0, 0.0, 0.0)
    assert roots == []
EOF

log "Creating virtual environment..."
python -m venv .venv

log "Activating virtual environment and installing dev dependencies..."
# shellcheck disable=SC1091
source .venv/bin/activate

pip install --upgrade pip
pip install -e .[dev]

log "Running tests..."
pytest

log "Initial mutation test run with mutmut..."
mutmut run

log "Done! View mutation results with: mutmut results"
