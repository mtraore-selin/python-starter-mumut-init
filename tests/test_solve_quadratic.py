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
