## Summary (ELI5)

When an agent needs shell commands in Ansible or a similar tool, it now writes them as a real script file and runs that file. Before, the commands sat inside the tool's own text, where the shell checkers could not read them. Now shellcheck and shfmt check every one of them.

## What changed

- A new section file, `instructions/all-agents-automation-shell.instructions.md`, holds the rule for Ansible, Puppet, Chef, Salt, Terraform, Packer, cloud-init and similar tools: no shell logic inside their tasks, resources, handlers or unit templates; use a script file or a script template and run it the way the tool runs files.
- The rule says what a script needs: a shebang, strict mode, quoted variables, values as arguments, and Git mode 100755 set by the agent in the same task.
- A script template is linted after it is rendered. A single call of one program with plain arguments stays a command task.
- The all-agent contract lists the new section file and requires the behavior.
- `VERSION` is `2026.12.14.2`.

## What you need to do

Nothing
