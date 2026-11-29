# Versioning

Default for every repository. It does not apply when the user instructs otherwise, or when the repository already uses another versioning scheme.

- Use date versions: `YYYY.MM.DD.N`. Month and day are zero-padded. `N` is the next unused release number for that date, starting at 1. Example: `2026.11.29.2`.
- Keep the version as one line in a root `VERSION` file. Changing it on the default branch makes the release.
- Mark test releases with `-rc.N`, such as `2026.11.29.1-rc.1`. Increment an explicitly configured `-rc` version when a grouped or long-term item completes.
- Never reject an older date or a skipped counter. Patch releases of earlier lines are allowed.
- An existing scheme wins. If the repository already has releases, tags, a version file or a documented policy that uses another scheme, keep it. Migrate only when the user asks.
- An explicit user instruction overrides this file within its stated scope.
