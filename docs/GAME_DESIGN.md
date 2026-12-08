# LIFE.EXE — MVP Game Design

## Vision
A portrait, offline-capable life and economic simulation. The player starts at 18,
builds a career, develops skills, starts businesses, invests in property, builds
relationships, and grows net worth. The tone is a dry, optimistic near-future
"life operating system".

## Time model (configurable, spec default)
- 1 real minute = 1 simulated day (`seconds_per_game_day = 60`).
- 1 real hour = 60 simulated days.
- Offline settlement is capped at 24 real hours (1440 simulated days).
- Time is mathematical, not per-frame. Missed intervals are settled in one
  integer calculation, including both active and offline gaps.
- The simulation clock starts at age 18. Age advances with simulated days.
- Life actions are instant decisions gated by Energy; they do not manually
  advance the clock. Passive systems and aging continue in real time.

## Character creation
The player picks a name and one of four backgrounds (the spec requires three):
- Ordinary Family — ₹5,000; balanced random attributes.
- Financially Struggling — ₹1,000; higher Discipline/Resilience.
- Middle-Class — ₹25,000; stronger education baseline.
- Wealthy Family — ₹1,00,000; higher starting cash and Reputation.

Attributes are seeded and randomized from the background, then clamped 0–100.
Every new character stores a random seed for reproducible simulation.

## Attributes (0–100)
Intelligence, Charisma, Discipline, Creativity, Health, Happiness, Reputation.
They gate careers, affect outcomes, and influence passive modifiers. High
Intelligence does not substitute for Programming skill, and Charisma does not
substitute for Negotiation skill.

## Skills (0–100)
Programming, Communication, Management, Marketing, Finance, Negotiation,
Creativity, Operations. Skills improve through courses, work, practice, and
events. Courses cost cash and Energy and have a cooldown-free immediate result.

## Careers
Six paths, each with three roles (18 roles total):
Technology, Business, Finance, Creative, Service, Entrepreneurship.
Roles define salary per workday, Energy cost, skill/attribute/experience
requirements, satisfaction, and workload. The player starts unemployed, takes a
job they qualify for, and works shifts for salary, career XP, and relevant skill.
Switching jobs is allowed; the current role is persisted.

## Businesses
Three types (spec MVP): Freelance Agency, Retail Store, Software Startup.
Each has:
- acquisition cost, daily revenue, daily operating costs, reputation;
- 5 upgrade levels per business (15 upgrades total) with escalating cost and
  improved net daily profit;
- up to 3 employees from 10 employee roles, each adding revenue, wages, and
  workload; hiring is basic and data-driven.
- passive net profit accrued mathematically in integer paise.
Businesses are permanent assets that contribute to net worth.

## Wealth
- Savings account: deposit/withdraw; interest accrues daily at a configured
  annual rate. No arbitrary money creation.
- Five property tiers: Studio, City Apartment, Family House, Garden Duplex,
  Country Estate. Each is a one-off asset with purchase price, daily rent,
  maintenance, and appreciation value. Owned property contributes to net worth.
- Net worth = cash + savings + business equity + property value − liabilities.
  MVP has no borrowing; liabilities are represented but remain zero.

## Relationships (simplified)
One relationship arc with a procedurally named partner:
- stages: Stranger → Friend → Dating → Partner.
- Affection and Trust are 0–100.
- Actions: Meet, Spend Time, Heart-to-Heart, Commit.
- Milestones: First Friend, Romance, Life Partner (3 milestones/achievements).
- Relationship events can affect Affection and Trust.

## Random life events
20 data-driven events with trigger conditions and two or three choices. Choices
have immediate effects and optionally scheduled delayed effects. Events only fire
when the app is active (after an action), never silently on offline return.
Offline-eligible events are queued as a "return briefing"; the player chooses.
Effects pass through the economy service for every money mutation.

## Achievements
10 data-driven achievements (first job, first skill, ₹10,000 cash, first
business, first employee, positive passive cash flow, first property, Romance,
Life Partner, net worth milestone). In-game toasts only; no external notifications.

## Currency
- All state uses INR minor units (`paise`, integer). ₹1 = 100 paise.
- Default display is INR with Indian grouping and compact L/Cr notation.
- The settings screen supports INR, USD, and EUR display only. Conversion uses
  fixed, documented rates and never changes the underlying economy.
- No floating-point values are used for money or financial calculations.

## UX
- Portrait 720x1280 reference viewport, safe-area aware.
- Bottom navigation: Life, Career, Empire, Wealth, Profile.
- Main dashboard: age/date, cash, net worth, energy, passive/day, current job,
  actions, relationship, life feed.
- All actions are touch targets ≥ 48dp. No hover-only controls.
- Modals: character creation, offline summary, event choice, confirmation,
  achievement toast, tutorial.
- Offline summary shows days elapsed, business revenue, expenses, net earnings,
  savings interest, energy restored, and cap notice.

## Deliberate MVP exclusions (from spec)
Generational inheritance, full stock market, multiplayer, 3D world,
LLM-generated content, online economy, monetisation, advertising, analytics.

## Content targets
4 backgrounds, 8 skills, 18 roles across 6 paths, 3 businesses, 15 upgrades,
10 employee roles, 20 events, 10 achievements, 5 properties, 3 relationship
milestones. All definitions live in `data/` and are validated at startup.
