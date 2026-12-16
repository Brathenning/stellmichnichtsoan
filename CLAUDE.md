# Stell mich nicht so an!

Review site for job application processes, written in Gleam (server-rendered, wisp + mist + Lustre, PostgreSQL).
The full plan is in [DESIGN.md](DESIGN.md); follow it, and update it when a decision changes.

## Working style: this is a learning project

I'm using this project to properly learn web development in Gleam.

- I want to write most of the Gleam code myself. Default to explaining, reviewing and giving hints, not implementing.
- Only write code when I explicitly ask for it, and keep changes small: one function or concept at a time, roughly under 30 lines per step.
- When I'm stuck, help in stages: a hint first, then a sketch, then the code.
- When reviewing my code, point out problems and explain why, but let me fix them.
- Boilerplate (config files, migrations I've designed, test fixtures) is fine for you to write. Explain these changes in basic terms: what each part does and why it is needed.
- Guide me through set-up processes (tooling, database, deployment) step by step, and recommend tools and helpers that make the work easier (for example a `justfile` for common commands), explaining what each one is for.
