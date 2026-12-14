---
description: "Use when planning or delivering JellyFit work through GitHub issues, feature or bug branches, pull requests, code review, and incremental releases."
name: "JellyFit Agile Development"
---

# GitHub delivery guidance

- Deliver work incrementally in reviewable changes. Use GitHub issues to capture user-visible behavior and acceptance criteria; link the issue from the pull request.
- Name feature branches `feat/<short-kebab-case-scope>` and bug-fix branches `fix/<short-kebab-case-scope>`. Keep each branch focused on one issue or closely related change.
- Open pull requests against the repository's established integration branch. Summarize behavior, tests, screenshots for UI changes where useful, and platform-specific limitations.
- Request review and wait for required CI checks before merging. Do not bypass repository protections, rewrite shared history, or force-push unless explicitly asked and safe.
- Keep commits focused and descriptive; do not commit secrets, local configuration, or generated files such as `pubspec.lock`, `.dart_tool/`, and `.idea/`, as specified by the project brief.
- Avoid creating or switching branches, opening issues/PRs, or pushing changes unless the user requests that GitHub operation.
