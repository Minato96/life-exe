# LIFE.EXE — Privacy, Data Safety & Policy Notes

## Data collected
**None.** LIFE.EXE does not collect, transmit or share personal data.
- No account, login, email, phone or advertising identifier.
- No analytics, telemetry, attribution SDK, crash-reporting SDK or remote config.
- No ads and no in-app purchases in this MVP.
- No network permission is requested in the Android export preset.
- The simulation is fully local.

## Data stored on device
The game stores a local save containing only:
- the chosen character name,
- simulated life/economy state,
- gameplay preferences (currency display, sound, music, haptics, reduced motion).

The save is stored in the app's private `user://` directory and is not shared.
The player can delete it via Settings → Reset all local progress.

## Android permissions
The export preset sets `permissions/internet=false` and
`permissions/access_network_state=false`. The only manifest permission is the
normal `android.permission.VIBRATE`, used for the optional haptic feedback
setting; it grants no data access and has no runtime prompt.
Verify the final merged manifest with:
```bash
aapt dump permissions build/android/life-exe-debug.apk
```

## Data safety checklist (Google Play)
- Does your app collect or share any required user data types? **No.**
- Is data encrypted in transit? **N/A (no transmission).**
- Can users request data deletion? **Yes, local reset; no server copy exists.**
- Is data processed ephemerally? **All data is local.**
- Third-party SDKs? **None.**
- Ads? **None.**
- Account creation? **None.**

## Content and ratings preparation
- No violence, sexual content, profanity, drugs, gambling, loot boxes,
  user-generated content or real-money transactions.
- Simulated money and businesses only; no real-world financial advice or trading.
- No external links, social features or user communication.
- Suggested content rating: Everyone / PEGI 3 (verify in Play Console).
- No families policy declarations are assumed; verify target audience in Play Console.

## Store review
No store upload, publication or signing with owner credentials is performed by
the build agent. A local debug APK and a locally signed release-configured AAB
are produced for verification only.
