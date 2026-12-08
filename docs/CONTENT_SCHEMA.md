# LIFE.EXE — Content Schema

Content lives in `data/*.json` and is loaded/validated by `ContentDB`.

## `game_balance.json`
- `seconds_per_game_day` (int, 60)
- `offline_cap_hours` (int, 24)
- `starting_age`, `stats_min`, `stats_max`
- `energy.max_milli`, `energy.regen_base_milli_per_day`, `energy.regen_per_health_milli`
- `events.chance_bps`, `events.cooldown_actions`
- `savings.annual_interest_bps`
- `currency.default`, `currency.rates_to_inr`
- `employment.work_reputation_gain`

## `backgrounds.json` — array
`id`, `name`, `description`, `perk`, `cash_paise`, `attribute_ranges` (7 attributes),
`starting_skills`.

## `skills.json` — array (8)
`id`, `name`, `description`, `primary_attribute`, `course_cost_paise`,
`course_energy_milli`, `course_gain`, `icon`.

## `careers.json` — array (18 roles across 6 paths)
`id`, `path`, `path_id`, `title`, `salary_paise_per_day`, `energy_cost_milli`,
`satisfaction`, `workload`, `xp_gain`, `requirements` (`intelligence`, `charisma`,
`reputation`, `min_experience`, `skills`), `skill_gains`, `icon`.

## `businesses.json` — array (3)
`id`, `name`, `tagline`, `description`, `icon`, `cost_paise`,
`base_revenue_paise_per_day`, `base_operating_paise_per_day`, `base_reputation`,
`max_employees`, `employee_ids`, `upgrades[5]` with `cost_paise`,
`revenue_bonus_paise_per_day`, `operating_bonus_paise_per_day`, `reputation_bonus`.

## `employees.json` — array (10)
`id`, `name`, `description`, `icon`, `hiring_fee_paise`,
`revenue_bonus_paise_per_day`, `wage_paise_per_day`, `allowed_businesses`.

## `properties.json` — array (5)
`id`, `name`, `description`, `icon`, `price_paise`, `daily_rent_paise`,
`daily_maintenance_paise`.

## `events.json` — array (20)
Each: `id`, `title`, `body`, `icon`, `weight`, `trigger`, `choices[]`.
Trigger keys: `min_age_days`, `max_age_days`, `min_cash_paise`, `max_cash_paise`,
`min_actions`, `has_job`, `has_business`, `employee_count_min`,
`property_count_min`, `reputation_min`, `health_max`, `happiness_max`,
`relationship_active`, `relationship_stage_min`, `min_career_xp`, `skill_min`.
Choice keys: `text`, `description`, `requirements` (`cash_paise`,
`min_energy_milli`, `min_attributes`), `effects`.
Effects: `cash_paise` (signed), `energy_milli`, `career_xp`, `attributes` map,
`skills` map, `affection`, `trust`, `business_reputation`, `schedule[]`
(each `days`, `text`, `effects`).

## `achievements.json` — 14
`id`, `title`, `description`, `icon`, `condition` (`type`, optional `value`),
`reward_paise`. Condition types: `has_job`, `any_skill_min`, `liquid_min`,
`business_count_min`, `employee_count_min`, `passive_min`,
`property_count_min`, `relationship_stage_min`, `net_worth_min`,
`work_shifts_min`, `upgrade_count_min`, `event_count_min`.

## `goals.json`
`reset_policy`, `daily[3]`, `weekly[3]`; goal fields `id`, `title`, `description`,
`metric`, `target`, `reward_paise`.

## `relationships.json`
`names`, `stage_names` (4), `commit_thresholds` (3), `compatibility_range`,
`actions[]` with `id`, `title`, `description`, `energy_milli`, `cost_paise`,
`affection`, `trust`, `happiness`.

## Validation
At startup, `ContentDB.validate()` checks required files, unique IDs, counts,
references (skills/businesses/employees), numeric ranges and achievement/goal
shape. Development fails loudly via `push_error`; an invalid project must not be
shipped.
