---
name: clean-code-check
description: "Check a diff against the owner's clean-code principles list (25 principles), one finding per breach with path:line. Ad hoc only: use for /clean-code-check, optionally with a branch, PR or path."
disable-model-invocation: true
---

# Clean code check

In: the diff to check. Out: findings per principle. Read-only: never edit, never commit.

Target: the argument (branch, PR number, commit range, path); none given: the current diff against `main`. Read the diff and each touched file in full around the change, not the hunks alone.

For each principle below, ask whether the diff adds a breach or leaves one standing in code it touches. Report only breaches. A principle with none is skipped, not listed.

Reply, ordered by principle: `path:line text: the breach. Fix: the smallest change.` Zero findings is a valid answer. A rename or move that has a second owner (a doc, a test, a wire format) names it.

## Principles

- Refactor as part of daily work: Refactor before and after adding a feature, not as a separate project
- YAGNI (You Aren't Gonna Need It): Do not build speculative features or abstractions before they are needed.
- Mutable Data: Shared or frequently changed state causing side effects; limit mutation, isolate changes, or prefer immutability.
- Mysterious Name / Magic Numbers: Unclear names or unexplained numbers/strings in code; rename clearly and use named constants.
- Inappropriate Intimacy: Classes rely too closely on each other's internals; restrict access and clarify boundaries.
- Feature Envy: A method uses another object's data or methods more than its own; move the method closer to that data.
- Shotgun Surgery: One small change forces edits across many files or classes; consolidate related data and behavior in one place.
- Divergent Change: One class changes for many unrelated reasons; split it so each part changes for one reason.
- Primitive Obsession: Using primitives instead of small domain types; wrap concepts in small domain objects or value types.
- Separation of Query and Modifier (CQS): Functions that return a value should not have observable side effects, and functions that change state should not return values.
- Prefer Polymorphism over Conditionals: Replace repeated type-checking switch/if chains with polymorphic classes.
- Tell, Don't Ask: Tell objects what to do rather than pulling their data out to make decisions externally.
- Global Data: Data accessible and modifiable from anywhere; encapsulate it within modules or classes with controlled access.
- Lazy Element: A class, function, or module that no longer carries enough weight to justify its existence; inline it.
- Temporary Field: Class fields that are only populated or used in specific circumstances; extract them into a separate class or pass them as parameters.
- Refused Bequest: A subclass inherits methods or data from a parent class that it does not want or use; replace inheritance with delegation or push down unused parts.
- Composed Method & Clarity: Break large functions into small, intention-revealing units and favor explicit data flow over hidden state changes.
- Name Tells the Whole Contract: A predicate checks only what its name says; a hidden extra condition goes into the name or moves to the caller.
- One Place Per Fact: Removing a feature should mean deleting one place; do not spread a classification fact as an override in every class (polymorphism is for different behavior, not for membership).
- Concept Does Not Know Its Consumers: The consumer owns its policy; rules that agree today are still separate concepts and live in separate files.
- Name the Actor and the Effect: Avoid vague verbs (settle, handle, process) and adjectives that leave out who acts; name the rule after whose rule it is.
- DRY (Duplicated Code): The same logic in several places; extract one helper and migrate every copy.
- Data Clumps / Long Parameter List: Values that always travel together as arguments; group them in one small type.
- Testable Unit: A unit reaches for a dependency implicitly (global, singleton, autoload, clock, file system) or cannot be tested without the app running; take the dependency as an argument its production caller passes, and narrow the interface.
- The Container Runs the Pass: An entity does not loop over its peers; the owner of the collection does, and a guard flag that dedupes a call marks a call at the wrong level.
