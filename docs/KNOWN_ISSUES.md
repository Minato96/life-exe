# LIFE.EXE — Known Issues & Limitations

1. **Supporting art is flatter than the new business dioramas.** Property, event,
   origin and hero art remain the original editorial vector family. This is the
   highest-priority visual follow-up; do not solve it with more shop exteriors.
2. **Low-poly upscaling.** Kenney building sprites are 99–132 px and are
   upscaled 2.5–4×. Edges are soft compared with a native high-resolution render.
3. **No physical Android device test.** API 35 x86_64 emulator only.
4. **Emulator instability.** `-gpu swiftshader_indirect` segfaults; `-gpu off`
   hangs under memory pressure. Use `-gpu guest`, serialized builds.
5. **Release AAB uses a local throwaway key.** Not publishable as-is.
6. **Tall modals.** Awards and HQ last rows can require scrolling; close remains
   fixed and reachable.
7. **1080 Empire requires scrolling** to show all three cards. At 720 one card
   fills the viewport with a next-card cue; this is deliberate.
8. **Offline modal has unused lower space** at 1080; density is acceptable but
   could be tightened.
9. **No cloud sync.** Local saves with two backups; uninstall removes them.
10. **Offline clock is local-clock based.** Rollback is rejected/capped, not
    cryptographically secure offline.
11. **No audio mixing screen**; simple sound/music/haptics toggles.
12. **No real-device performance profiling.**

## Deferred
Generational inheritance, stock market, deep family simulation, rewarded ads,
billing, analytics, cloud saves, leaderboards, additional business types, branch
maps, push notifications, localization, Play publication.
