---
paths:
  - "scripts/**/*.gd"
---

# GDScript Code Rules

- Always use typed GDScript: declare parameter types, return types, and variable types
- Use `class_name` on every script that other scripts reference
- Start every script with `extends <BaseType>` and a `## Docstring comment`
- Use `@export` for designer-tunable values (physics forces, timers, speeds)
- Use `@onready` with `%UniqueNames` for UI node references
- Signal connections: prefer `EventBus.signal_name.connect()` in `_ready()`
- State machines: always validate transitions before executing
- Use `push_warning()` for recoverable issues, `push_error()` for bugs
- Never use `get_tree().get_nodes_in_group()` inside `_process()` or `_physics_process()` — cache in `_ready()`
