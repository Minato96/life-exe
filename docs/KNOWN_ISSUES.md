# LIFE.EXE — Known Issues & Limitations

## Known issues
1. **Whole-empire tile tap is inconsistent.** The visible Manage action reliably
   opens Business HQ; tapping some non-interactive artwork may require using the
   Manage button. The UI copy now points to Manage.
2. **Desktop capture vs Android aspect.** The 720×1280 reference and tall Android
   viewport both work; desktop preview needs `--width/--height` capture tooling.
3. **No physical Android device test.** Verification used an API 35 x86_64
   emulator with software rendering; performance targets on real hardware are
   not separately measured.
4. **Emulator instability on this host.** `-gpu swiftshader_indirect` segfaults;
   the emulator eventually hangs with `-gpu off` under memory pressure. Use
   `-gpu guest`, stop heavy jobs, and relaunch if it hangs. The APK itself
   installs and launches; this is a host tooling issue.
5. **Release AAB is signed with a local throwaway verification key.** The owner's
   upload key is not present. The AAB is release-configured but not publishable.
6. **Business visual tiers change at levels 1/3/5.** Level 2 and 4 upgrades show
   numeric/visual growth but may not change the building sprite tier until 3/5.
7. **No cloud sync.** Saves are local with two backups; uninstall removes them
   unless the OS retains app data.
8. **Offline time is local-clock based.** Rollback is rejected and capped, but a
   determined local clock manipulator cannot be made fully secure offline.
9. **No audio mixing screen.** Sound, music and haptics have simple toggles.
10. **Art is stylistically mixed in one place:** employee portraits are Kenney
    toon characters, while the main relationship portraits are original editorial
    illustrations. They are small and framed consistently, but a future pack
    should unify them.

## Deferred features (post-MVP, per spec)
- Generational inheritance and dynasty systems.
- Full stock market/investment simulation and economic cycles.
- Deep relationship/family simulation and full social engine.
- Real rewarded ads, Google Play Billing, monetization and analytics.
- Cloud saves, accounts, leaderboards, multiplayer.
- Additional business types/upgrades, employee management depth and branch maps.
- Push/local notifications.
- Localization beyond English and additional display currencies.
- Real-device performance profiling and store publication.
