---
name: principle-design-for-testability
description: "Apply when designing, writing or refactoring a unit. Ask how you will unit test it before writing it: dependencies come in as explicit arguments, the interface is narrow, and no method piles up branches."
disable-model-invocation: true
---

# Design for Testability

Before writing code, answer: "How will I unit test this, assuming as little as possible about the environment and the rest of the system?" Code with no good answer gets redesigned, not tested around.

**Why:** Unit tests are fast and scale with the code base, so they carry most of the verification. Good unit tests need good units: code with a narrow, well-defined interface, tested at that interface.

**Pattern:**
- **Explicit dependencies.** A unit takes what it depends on (clock, random source, file system, network, singletons, autoloads, globals) as an argument somewhere: a parameter, a constructor argument, a field its owner sets. It never reaches for them implicitly. The production caller passes the real one; a test passes its own.
- **Narrow interfaces.** Few entry points, plain inputs, observable outputs. A unit that needs a scene tree, a server or poked private state to test has its interface too wide or in the wrong place.
- **Decide apart from acting.** Decisions in pure functions, effects in a thin shell (**principle-boundary-discipline**). Test the decision directly.
- **No if-if-if.** Each branch in a method multiplies the cases one test must set up. Split them into small functions or a table (**principle-model-the-domain**) so each case is one call.
- **Unit tests first.** Integration and end-to-end tests only for what crosses units: wiring, protocols, timing.

**Refactoring:** Find the behavior that is hard to test (hidden dependency, wide interface, tangled branches) and reshape it by the pattern before writing its test.

**Balance:** No interface with one implementation, no injection framework. A dependency argument needs a production caller that passes it: a default that only tests override is a test-only parameter, which `rules/tests.md` forbids. A test double lives in the test tree.

**The test:** Can you write the unit test in a few lines, calling the unit the way its production caller does, without starting the app or editing globals? If not, change the code.
