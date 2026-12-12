## Summary (ELI5)

Agents now add a test whenever they touch code that has template files. The test fills the templates in and checks the finished files with the linters. If a general linter only fails because a file is a template, the agent ignores that one rule inline and relies on the check of the finished file. Linters made for that kind of template are never ignored.

## What changed

- The all-agent contract has a new rule, Template test: if any template file is in code an agent touches, the agent adds a test workflow that renders the templates and lints the rendered files.
- The all-agent contract has a new rule, Template lint exception: a generic linter that fails on a raw template only because of its placeholders gets an inline ignore for that exact rule. A template-aware linter is run and never ignored.
- The lint-writing instructions point to this exception in their no-ignore rule.
- This repository has no renderable templates (the changelog note stub is plain text that is never rendered), so no test workflow was added here.

## What you need to do

Nothing
