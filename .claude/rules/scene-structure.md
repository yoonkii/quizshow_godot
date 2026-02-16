---
paths:
  - "scenes/**/*.tscn"
---

# Scene Structure Rules

- Every .tscn file MUST have a uid:// format UID
- Scene root node should have the stage/feature script attached
- Use Marker3D for spawn points and position references
- Use Area3D for trigger zones (pool, checkpoints, doors)
- StaticBody3D for environment collision (floors, walls)
- CharacterBody3D for controllable characters
- RigidBody3D only for physics-driven objects (ragdoll, thrown items)
- Collision layers: 1=environment, 2=player_dash, 4=ragdoll, 8=triggers
- CanvasLayer for UI elements (layer 5 for HUD, layer 10 for overlays)
- Use `unique_name_in_owner = true` for nodes referenced by `%Name` in scripts
