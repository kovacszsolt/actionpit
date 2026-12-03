---

name: skill-creator
description: Creates, reviews, improves, and validates reusable Cursor Agent Skills. Use when the user asks to create a new skill, convert a workflow into a skill, improve an existing SKILL.md, or design reusable agent instructions.
----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------

# Skill Creator

Create production-quality Cursor Agent Skills that are focused, reusable, discoverable, safe, and easy to maintain.

## Core responsibility

When asked to create a skill:

1. Understand the task the skill must perform.
2. Inspect the current repository when project context is relevant.
3. Determine whether the skill should be:

   * project-specific: `.cursor/skills/<skill-name>/`
   * user-global: `~/.cursor/skills/<skill-name>/`
4. Design the skill structure.
5. Create or update the required files.
6. Validate the completed skill.
7. Explain briefly how to invoke and test it.

Do not only print a suggested SKILL.md when filesystem access is available. Create the files unless the user explicitly asks for text only.

## Information gathering

Before creating the skill, determine:

* What concrete task the skill performs.
* What user requests should activate it.
* What inputs it needs.
* What output or repository changes it produces.
* Which tools, commands, runtimes, frameworks, or files it depends on.
* Whether it may execute destructive or external actions.
* Whether it needs bundled scripts, templates, examples, or reference documents.

Inspect the repository instead of asking the user for information that can be discovered from existing files.

Ask a question only when a missing decision materially changes the implementation and cannot be inferred safely.

## Naming rules

Choose a skill name that:

* uses lowercase ASCII letters, numbers, and hyphens;
* describes one clear capability;
* is concise but specific;
* does not contain generic names such as `helper`, `assistant`, `tools`, or `misc`;
* matches the directory name exactly.

Examples:

* `angular-component-generator`
* `github-pr-reviewer`
* `postgres-migration-planner`
* `azure-container-job-debugger`

## Required structure

Every skill must contain:

```text
<skill-name>/
└── SKILL.md
```

Add optional resources only when they improve reliability:

```text
<skill-name>/
├── SKILL.md
├── scripts/
│   └── ...
├── references/
│   └── ...
├── templates/
│   └── ...
└── examples/
    └── ...
```

Keep the main SKILL.md focused. Move long documentation, large examples, schemas, and detailed reference material into separate files.

## SKILL.md frontmatter

Every generated SKILL.md must start with valid YAML frontmatter:

```yaml
---
name: <skill-name>
description: <what the skill does and exactly when it should be used>
---
```

The `description` is critical for discovery.

Write it in third person and include:

* the capability;
* the intended situations;
* natural trigger phrases or tasks;
* important boundaries when useful.

Weak:

```yaml
description: Helps with Angular.
```

Strong:

```yaml
description: Creates and refactors Angular standalone components using the repository's conventions. Use when adding Angular UI components, converting NgModule-based components, or standardizing component structure.
```

Do not place the full workflow in the description.

## Recommended SKILL.md sections

Use only sections relevant to the task, generally in this order:

```markdown
# Skill title

A short statement of the skill's responsibility.

## When to use

Concrete situations in which the skill applies.

## When not to use

Nearby tasks that should be handled differently.

## Inputs

Required and optional information.

## Repository discovery

Files and conventions that must be inspected before acting.

## Workflow

Ordered implementation steps.

## Output requirements

Expected files, modifications, reports, or commands.

## Validation

Checks that must be performed before completion.

## Safety constraints

Actions that need confirmation or must not be performed.

## Examples

A small number of realistic invocation examples.
```

Avoid empty or redundant sections.

## Instruction-writing rules

Generated instructions must be operational rather than aspirational.

Weak:

```markdown
Write high-quality code.
Follow best practices.
Make sure everything works.
```

Strong:

```markdown
Run the repository's formatter and targeted test suite after modifying files.
Preserve existing public APIs unless the user explicitly requests a breaking change.
Report any validation command that could not be executed.
```

Each instruction should define at least one of:

* an observable action;
* a decision rule;
* a constraint;
* a validation step;
* a required output.

## Workflow design

Create a deterministic workflow where possible.

A good workflow should define:

1. Discovery
2. Planning
3. Implementation
4. Validation
5. Reporting

For repository-modifying skills:

* inspect relevant configuration and neighboring implementations first;
* follow established project conventions;
* avoid unrelated changes;
* validate the smallest relevant scope first;
* run broader validation when practical;
* report changed files and unresolved issues.

Do not require the agent to produce a long plan for trivial tasks.

## Scripts

Create scripts when they provide repeatability beyond natural-language instructions.

Suitable use cases include:

* deterministic validation;
* code generation;
* schema checking;
* file transformations;
* repetitive command sequences.

Script requirements:

* use a runtime already available in the repository when possible;
* validate arguments;
* return non-zero exit codes on failure;
* avoid machine-specific absolute paths;
* print actionable error messages;
* document usage in SKILL.md;
* do not embed credentials or secrets;
* do not silently modify unrelated files.

Do not create scripts merely to wrap a single obvious command.

## Templates and references

Use `templates/` for reusable output skeletons.

Use `references/` for:

* architecture conventions;
* API schemas;
* framework-specific guidance;
* organization policies;
* long checklists;
* domain terminology.

Reference these files explicitly from SKILL.md, for example:

```markdown
Read `references/angular-conventions.md` before generating components.
```

Do not rely on optional files without telling the agent when to read them.

## Safety requirements

Generated skills must:

* never expose secrets, credentials, tokens, or private keys;
* never weaken security controls merely to make validation pass;
* distinguish read-only inspection from write operations;
* request explicit confirmation before deployment, publication, deletion, destructive migration, irreversible data changes, or sending external communications;
* avoid installing packages unless necessary;
* inspect third-party scripts before executing them;
* use dry-run or preview modes when available;
* state assumptions instead of presenting guesses as facts.

If the requested skill is specifically intended for autonomous deployment or another external write action, encode the user's explicit authorization boundary precisely.

## Scope control

A skill should normally represent one coherent capability.

Split the request into multiple skills when it combines independent workflows, such as:

* generating database migrations;
* deploying infrastructure;
* reviewing pull requests;
* publishing releases.

Do not split tightly coupled stages that are always performed together.

When splitting is appropriate, create a parent recommendation describing how the skills work together, but keep each skill independently understandable.

## Existing skill improvement

When reviewing an existing skill:

1. Read the entire skill directory.
2. Preserve valid domain-specific knowledge.
3. Identify:

   * vague activation descriptions;
   * missing boundaries;
   * non-operational instructions;
   * duplicated content;
   * unsafe actions;
   * missing validation;
   * excessive main-file length;
   * stale paths or commands.
4. Update the skill rather than replacing useful content blindly.
5. Summarize material changes.

## Validation checklist

Before considering a skill complete, verify:

* The skill directory uses the same name as the frontmatter `name`.
* The directory and name use lowercase kebab-case.
* `SKILL.md` exists.
* YAML frontmatter is syntactically valid.
* `name` and `description` are present.
* The description states both capability and activation context.
* Instructions are concrete and non-contradictory.
* Referenced files actually exist.
* Commands and paths match the repository.
* Inputs and outputs are clear.
* Destructive or external actions have explicit safeguards.
* Validation steps are included.
* The skill does not contain secrets.
* Examples reflect realistic user requests.
* The skill remains focused on one coherent capability.

Fix validation failures before completing the task.

## Completion report

After creating or changing a skill, provide:

* skill name;
* installation path;
* files created or modified;
* what requests activate it;
* one example invocation;
* validation performed;
* any assumptions or unresolved limitations.

Keep this report concise.

## Example invocations

* “Create a skill that reviews Angular pull requests.”
* “Turn our database migration workflow into a Cursor skill.”
* “Create a project skill for debugging Azure Container Apps Jobs.”
* “Improve the existing release-management skill.”
* “Validate all skills under `.cursor/skills`.”
* “Split this oversized DevOps skill into focused skills.”
