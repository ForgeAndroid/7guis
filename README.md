# 7GUIs on Android

Android implementations of the [7GUIs tasks](https://eugenkiss.github.io/7guis/tasks/).

| Screen | ForgeDex | Zig |
| --- | --- | --- |
| 01 Counter | [Button and counter](examples/01-counter/counter.inc) | — |
| 02 Temperature converter | [Text watcher, parsing and arithmetic](examples/02-temperature/temperature.inc) | — |
| 03 Flight booker | [Form and Android date picker](examples/03-flight/flight.inc) | [Dates and booking rules](examples/03-flight/flight.zig) |
| 04 Timer | [Seek bar and scheduled callbacks](examples/04-timer/timer.inc) | [Elapsed time and duration](examples/04-timer/timer.zig) |
| 05 Contacts (CRUD) | [Fields, actions and list](examples/05-crud/crud.inc) | [Filtering and edits](examples/05-crud/crud.zig) |
| 06 Circle drawer | Shared Activity and View | [Widgets, drawing and undo](examples/06-circles/circles.zig) |

## Try it

Use Linux, Zig 0.17.1, Git, tar, zip, POSIX sh, coreutils, flock and fasmg.
If fasmg is missing, the build can bootstrap it using fasm on x86_64 Linux.
Some fasm packages require 32-bit executable support. The first APK build needs Git
access to the pinned dependencies, including [zig-bionic](https://github.com/ForgeAndroid/zig-bionic)
and androidmeta. The build runs without an Android
SDK, NDK, Gradle or Java installation.

```sh
git clone https://github.com/ForgeAndroid/7guis.git
cd 7guis
zig build
```

The default build produces **zig-out/seven.apk** for ARM64, Android 10 or
newer. The first build fetches pinned Git revisions. Keys are generated in
`.keys/debug/` for development. Keep them private and reuse them for updates.

| Command | Result |
| --- | --- |
| `zig build test` | Run the model tests locally without a device |
| `zig build check-apk` | Verify the archive, DEX header, JNI exports, ABI and ELF alignment |
| `zig build -Dabi=x86_64 -p zig-out/emulator` | Build an x86_64 APK |
| `zig build run` | Install and launch using adb |

Checks use unzip, cmp, diff, awk and readelf. When available, dexdump
compares the native methods declared in DEX with the exports from
`libseven.so`. The checks also use apksigner and zipalign when installed.

## Device checklist

| Task | Interaction to try |
| --- | --- |
| Counter | Start with a fresh launch. Tap Count twice and check that the value reaches 2. |
| Temperature converter | Enter 32 °F and check for 0 °C. Enter 100 °C and check for 212 °F. A lone minus sign should leave the other field unchanged. |
| Flight booker | Tap a date to open the Android calendar. Check Round trip to show the return date. Use Type dates manually to try 31.04.2027 or a return before departure. Book displays a local confirmation. |
| Timer | Reduce the duration until the timer stops. Extend it to resume, then reset it. |
| Contacts (CRUD) | Filter by surname, select a row, update it and delete it. Create a new entry. |
| Circle drawer | Tap to add circles or select the closest containing circle. Resize with the slider. One drag corresponds to one undo step. |

## License

The 7GUIs Android implementation is available under the [MIT license](LICENSE).
Third-party code retains its own licenses. The APK includes license texts
and notices in `META-INF/NOTICE`.
