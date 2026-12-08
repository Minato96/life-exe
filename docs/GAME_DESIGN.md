# LIFE.EXE — MVP Game Design

## Vision
LIFE.EXE is a portrait, offline-capable life and economic simulation. The player
starts at 18, builds a career, develops real skills, starts businesses, hires a
team, invests in property, builds a relationship, and grows net worth. The visual
language is a warm, cinematic life-OS: editorial serif headlines, gold money,
illustrated origins and isometric business dioramas. Gameplay is information-led
only when the player asks for detail; the main screens are asset-led.

## Time model
- 1 real minute = 1 simulated day (`seconds_per_game_day = 60`).
- 1 real hour = 60 simulated days.
- Offline settlement is capped at 24 real hours (1440 simulated days).
- The simulation is mathematical and event-driven, not frame-based.
- The character starts at 18. Actions spend energy; passive systems and aging
  keep moving in real time.
- Actions are instant decisions. They do not manually add days; time is owned by
  the simulation clock.

## Character creation
- A name and four origins: Ordinary Family, Financially Struggling, Middle-Class,
  Wealthy Family. Each has an original illustrated scene and different starting
  cash, attributes and skills. Origins are a narrative choice first.
- The creation flow is a full-screen, scrollable protocol with a hero, name field
  and four large origin cards. It is not a settings dialog.

## Attributes (0–100)
Intelligence, Charisma, Discipline, Creativity, Health, Happiness, Reputation.
They gate careers, shape outcomes and set energy capacity/regen. Skills remain
separate; high Intelligence alone will not grant a senior role.

## Skills
Programming, Communication, Management, Marketing, Finance, Negotiation,
Creativity, Leadership. Courses cost cash and energy; work and events also grow
skills. Skills + career XP + attributes are the career requirements.

## Careers
Six paths and 18 roles: Technology, Business, Finance, Creative, Service,
Entrepreneurship. Each role has salary/day, energy cost, workload, satisfaction,
career-XP and skill requirements, and skill gains. Job switching is allowed.
The Career screen is a professional journey: current role, workplace art, clock-in,
XP/shift/energy chips, next-step requirements, skills and 18 available roles.

## Businesses
Three types: Freelance Agency, Retail Store, Software Startup.
- Each has acquisition cost, daily revenue, operating costs, reputation and 5 upgrades.
- Up to 3 employees per business; wages are real daily costs.
- Reputation scales demand (revenue), not costs.
- Passive net profit accrues in a pending vault; collecting is explicit.
- Each business is represented by a full-bleed isometric scene with five visual
  tiers. L1/L3/L5 use larger building forms; L2/L4 add facilities, signage,
  staff, vehicles and street life. The Empire screen is asset-first: a business
  is an object you own, not a row of numbers. Every piece of text lives on a
  separate brass-dark plaque below the scene, never on top of the artwork.
  Detailed P&L and staffing live in a Business HQ sheet with employee portraits
  and next-evolution previews.

## Wealth
- Savings with an 8% annual rate, credited on simulated-day boundaries.
- Five property tiers with rent and maintenance, each with original illustration.
- Net worth = cash + savings + pending + business book value + property − liabilities.
- The money trail is an optional audit modal, not the main screen.

## Relationships
One relationship arc with a procedurally named partner: Affection, Trust,
Compatibility, and three milestones (Friend, Dating, Partner). Actions spend
energy/cash; events can move the relationship. The relationship screen uses an
editorial portrait on an atmospheric scene.

## Events, goals, achievements
- 20 authored events with trigger conditions, choices, immediate effects, optional
  delayed effects and duplicate prevention.
- Daily (UTC) and weekly (Monday UTC) directives with exactly-once cash rewards.
- 14 achievements with exactly-once rewards.
- Life events are illustrated decision sheets; details are readable and consequential.
- Event rolls are seeded/deterministic. Offline returns can queue one eligible
  event for the player to resolve.

## Offline progression
- Business/property net profit and savings interest accrue mathematically.
- Energy regenerates to cap.
- Offline income is capped at 24h, settled once, persisted immediately, and shown
  in a Welcome Back summary with revenue, operating costs, wages, property,
  interest, energy, and pending cash.
- Pending cash requires an explicit Collect action.

## Currency
- All financial state is integer paise (₹1 = 100 paise).
- Default display INR with Indian grouping and L/Cr compact notation.
- USD/EUR are display-only conversions at fixed documented rates; the underlying
  economy never changes.
- No floating-point currency.

## Accessibility & feedback
- Portrait 720×1280 reference; expands vertically on tall Android.
- Touch targets at least 88 px in reference (44dp).
- Sound, ambient music, haptics and reduced-motion toggles.
- Immediate press states, gold CTA, reward toasts, badges, tab fades, collect
  count updates, and a final tactile paper grain overlay.

## Deferred for post-MVP
Generational inheritance, stock market, deep family system, ads, billing,
analytics, cloud sync, multiplayer, notifications and live-service content.
