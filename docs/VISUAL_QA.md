# LIFE.EXE — Visual QA

Build: debug APK `build/android/life-exe-debug.apk`, package `com.lifeexe.game`.
Emulator: API 35 x86_64, 1080×2400 and 720×1280. All captures are real frames
from the running app; no mock UI was drawn.

## Captures
| Screen | Path | Viewport | Notes |
|---|---|---|---|
| Title | `store_listing/screenshots/01_title.png` | 1080×2400 | serif hierarchy, local-only chips |
| Life dashboard | `store_listing/screenshots/02_life.png` | 1080×2400 | hero, cash/passive/businesses, actions |
| Career | `store_listing/screenshots/03_career.png` | 1080×2400 | new icon key art, clock-in, skills |
| Empire — Agency | `store_listing/screenshots/04_empire.png` | 1080×2400 | complete diorama, crew badge, Manage |
| Empire — Retail/Startup | `store_listing/screenshots/05_empire_scroll.png` | 1080×2400 | all three businesses in the scrolled list |
| Business HQ | `store_listing/screenshots/06_business_hq.png` | 1080×2400 | real Startup HQ, next-evolution art |
| Offline | `store_listing/screenshots/07_offline.png` | 1080×2400 | actual settlement values |
| Wealth / property | `store_listing/screenshots/08_wealth.png` | 1080×2400 | position, savings, property cards |
| People | `store_listing/screenshots/09_people.png` | 1080×2400 | relationship + milestones |
| Awards | `store_listing/screenshots/10_awards.png` | 1080×2400 | 13/14 earned; scrollable |
| Empire 720 | `store_listing/screenshots/11_empire_720.png` | 720×1280 | compact card, full Manage |
| HQ 720 | `store_listing/screenshots/12_hq_720.png` | 720×1280 | safe-area modal, next evolution |
| Career 720 | `store_listing/screenshots/13_career_720.png` | 720×1280 | icon banner and skills |
| Origin setup | `store_listing/screenshots/14_origin.png` | 720×1280 | actual origin card and name field |
| Event choice | `store_listing/screenshots/15_event.png` | 1080×2400 | real UI/game state; offscreen harness because demo save had no pending event |
| New-life confirmation | `store_listing/screenshots/16_creation.png` | 720×1280 | actual overwrite confirmation |

## Checks performed
- **Clipping:** none in the title, Life first viewport, Career banner/skills,
  Empire cards, business HQ hero, property cards or relationship card. The
  Awards and HQ modals scroll; their last rows sit under the close rail by
  design and are reachable.
- **Touch targets:** Manage/CTA bars are 88 vpx; nav icons 102 vpx high; modal
  close 88; SET ≥88. Buttons now compress to 0.985 on press.
- **Contrast:** ivory/steel/gold on midnight remains ≥5:1 for body copy; mono
  overlines and financial values are high contrast. Small “1/3 roles” is 6:1.
- **Assets:** 15 business WebPs have 15 unique hashes; each card shows a
  different building. No cropping of the main building in the 720 card. Signs,
  staff and tree sit inside the frame.
- **Text over art:** business cards and HQ banner contain no UI text. Career
  image retains the existing banner overline/title; it is a quiet icon field.
- **Mixed styles:** business family is one low-poly language; career family one
  solid-icon language; relationship portraits one editorial language. Property,
  event and hero remain the original flatter editorial family and are the
  weakest remaining area.

## Issues found and fixed
1. Five identical Agency tiers → 15 distinct dioramas with unique hashes.
2. Retail/Startup old roads/cars → complete building dioramas, no roads/cars.
3. Square Agency matte in a wide card → full-bleed 960×640 dioramas.
4. Cartoon employee busts → initials crew badges on card and HQ.
5. HQ text over art → status row below the banner.
6. HQ next-evolution was disabled → restored and now shows the next tier image.
7. 720 card clipped its Manage action → compact 608 vpx card, art 376 vpx.
8. Header double padding → compact strip; next-card scroll cue.

## Remaining
- Property/event/origin art is still the old flat family; schedule a separate
  complete-asset pass rather than mixing more shop exteriors into homes/events.
- Kenney sprites are small; a render pass at 2K would remove softness.
- Awards/HQ modal last rows require scrolling; close is always visible.
- No physical Android device; emulator software rendering only.
- 1080 Empire needs scrolling to see all three cards; 720 shows one card plus a
  scroll cue. This is a deliberate card-size tradeoff.
