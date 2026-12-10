# Tests

Product code never holds a function, field, parameter or branch that only tests use. Ever, in every repo (owner, 2026-12-10). A test drives the real path; a helper it needs lives in the test tree (`test/`, a `_test.go` file, a test-only package). Before adding anything to product code for a test, find its product caller; if there is none, it goes in the test tree or the test changes.
