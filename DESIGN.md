# SnapMind DESIGN.md

Brand-inspired direction based on awesome-design-md (Cursor + Linear style blend): clean, modern, focused, and calm.

## 1) Visual Theme & Atmosphere
- Mobile-first productivity surface with soft depth.
- High whitespace, low visual noise.
- Crisp cards and chips with subtle borders and restrained shadows.
- Interaction tone: lightweight, responsive, confident.

## 2) Color Palette & Roles
- `bg.app`: `#fafafa`
- `bg.subtle`: `#f4f4f5`
- `surface.primary`: `#ffffff`
- `surface.elevated`: `#fcfcfd`
- `text.primary`: `#09090b`
- `text.secondary`: `#52525b`
- `text.tertiary`: `#71717a`
- `border.default`: `#e4e4e7`
- `border.strong`: `#d4d4d8`
- `accent.primary`: `#2563eb`
- `accent.primaryHover`: `#1d4ed8`
- `accent.soft`: `#dbeafe`
- `danger`: `#dc2626`

## 3) Typography Rules
- Display/section title: Inter, semibold/bold, tight tracking.
- Body: Inter regular/medium.
- Keep line-height generous for readability.
- Avoid pure black; use zinc-950 equivalent for text.

## 4) Component Stylings
- Cards: rounded 16-22px, subtle shadow, hover lift <= 4%.
- Chips: rounded 14-16px, muted surface, clear active state with soft accent fill.
- Buttons: rounded 12-999px based on intent.
- Primary action: blue accent with soft inner highlight.
- Focus ring: visible 2px accent outline for keyboard users.

## 5) Layout Principles
- Generous spacing rhythm: 8/12/16/20/24.
- Keep toolbar and category region breathable.
- Prefer centered single-column mobile shell for content clarity.

## 6) Depth & Elevation
- Base surfaces: nearly flat with gentle border.
- Floating elements: single soft shadow layer, avoid harsh blur stacks.
- Motion should reinforce hierarchy, not distract.

## 7) Do's and Don'ts
- Do keep interactions subtle (`transition-all 300ms ease-in-out`).
- Do preserve consistent border and radius system.
- Don't overload gradients or saturated colors.
- Don't use dense copy blocks in primary view.

## 8) Responsive Behavior
- Mobile first (360-430 logical px) with touch-safe controls.
- Maintain comfortable tap targets (>= 44px).
- Ensure no horizontal overflow.

## 9) Agent Prompt Guide
- "Use SnapMind DESIGN.md as source of truth."
- "Prefer clean whitespace and soft zinc surfaces."
- "Use restrained blue accent for CTA and active states only."
