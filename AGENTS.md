# Strategic Type Defense

For Godot 4 GDScript work in this project, use the Godot Best Practices guide if it is available locally at `.tools/skills/godot-best-practices/SKILL.md`. Check version-sensitive APIs against the Godot 4.6 documentation.

Open the project with `godot-project.cmd` when using Godot Editor MCP. Set the MCP client's `GODOT_MCP_BRIDGE_URL` to `ws://127.0.0.1:19080`, matching the launcher.

Add brief, high-level comments where the intent of the logic is hard to infer. Explain why a rule, ordering constraint, or tradeoff exists. Skip comments that repeat what the code already says.

Keep [the architecture guide](docs/architecture.md) current as the game evolves. Update it in the same change whenever scene responsibilities, signal wiring, data ownership, or gameplay flow change.

Pause for the user's input when a choice would materially affect game design, architecture, or infrastructure.
