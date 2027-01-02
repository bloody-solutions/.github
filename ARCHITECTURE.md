# Bloody Solutions workflows

## C1 · System context

```mermaid
flowchart TD
  M["Maintainer"] -->|pushes code and tags| P["Project repository"]
  P -->|calls pinned workflows| W["Shared CI"]
  W -->|reports checks| P
  W -->|publishes sites| D["GitHub Pages"]
  W -->|publishes packages| R["GitHub Releases"]
```

## C2 · Containers

```mermaid
flowchart TD
  C["Project workflow"] -->|source and Make targets| T["Test runners"]
  C -->|Markdown and presets| B["Bloody Press builder"]
  B -->|static site| A[("Actions artifacts")]
  T -->|tested packages| A
  A -->|site on main| P["Pages deployment"]
  A -->|all targets on a version tag| R["Release job"]
```
