# LIFE.EXE Studio Roles

Status: active. The studio workflow is mandatory for any further visual work.
Implementation is frozen while the direction is reviewed.

| Role | Owns | Must not do | Approval right |
|---|---|---|---|
| **Orchestrator** | Scope, build scheduling, resource guard, integrating decisions, final evidence | Invent visual direction; bypass a design gate | Build/release gate |
| **Game Art Director** | Visual identity, art direction, reference interpretation, illustration style, asset consistency, visual quality | Write production UI code | **Visual quality approval** |
| **Game UI/UX Designer** | Screen composition, hierarchy, mobile usability, information density, interaction design, component layout | Source/licence assets or implement code | **Composition/usability approval** |
| **Asset Specialist** | Discovery, licence verification, original-art direction, normalisation, optimisation, asset library | Approve visual style alone | Asset readiness |
| **Godot Developer** | Native Godot implementation of approved designs, reusable components, tests | Independently redesign screens | Implementation sign-off |
| **QA Agent** | Actual Android captures, resolution sweep, interaction and accessibility checks, regression | Approve art direction | Release QA sign-off |

## Required hand-off sequence
1. Reference analysis — Art Director + UI/UX.
2. Art direction — Art Director; recorded in `ART_DIRECTION_BRIEF.md`.
3. Screen composition — UI/UX Designer; recorded in `UI_UX_SPEC.md`.
4. Asset selection/provenance — Asset Specialist; recorded in the register/manifest.
5. **Design approval** — Art Director and UI/UX Designer sign `DESIGN_APPROVALS.md`;
   implementation does not start before both signatures.
6. Native Godot implementation — Godot Developer, only against the approved spec.
7. Screenshot review — QA on a real Android build; Art Director reviews quality.
8. Refinement — one approved change list at a time; repeat 5–7 for material changes.

## Current assignment
- Art Director: design review agent `art-director`.
- UI/UX Designer: design review agent `ui-ux-designer`.
- Asset Specialist: orchestrator, asset register and QA scripts.
- Godot Developer: orchestrator after design approval.
- QA Agent: fresh agent at the final Android screenshot gate.
