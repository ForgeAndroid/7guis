# 7GUIs on Android

Explore three ways to build Android screens in one APK. The seven
[7GUIs tasks](https://eugenkiss.github.io/7guis/tasks/) use the same
Android theme, back stack and navigation. Follow the list from top to
bottom to see how the work moves from Dalvik bytecode to Zig.

| Screen | ForgeDex | Zig |
| --- | --- | --- |
| 01 Counter | [Button and counter](examples/01-counter/counter.inc) | — |
| 02 Temperature converter | [Text watcher, parsing and arithmetic](examples/02-temperature/temperature.inc) | — |
| 03 Flight booker | [Form and Android date picker](examples/03-flight/flight.inc) | [Dates and booking rules](examples/03-flight/flight.zig) |
| 04 Timer | [Seek bar and scheduled callbacks](examples/04-timer/timer.inc) | [Elapsed time and duration](examples/04-timer/timer.zig) |
| 05 Contacts (CRUD) | [Fields, actions and list](examples/05-crud/crud.inc) | [Filtering and edits](examples/05-crud/crud.zig) |
| 06 Circle drawer | Shared Activity and View | [Widgets, drawing and undo](examples/06-circles/circles.zig) |
| 07 Cells | Shared Activity and View | [Editor and grid](examples/07-cells/cells.zig), [formulas](examples/07-cells/sheet.zig) and [scrolling](examples/07-cells/viewport.zig) |

## How the screens work

1. **ForgeDex** — Open Counter or Temperature Converter directly from the
   home screen. Their code runs entirely in DEX. The first two screens
   work before Android loads the native library.
2. **ForgeDex + Zig** — Open Flight Booker and pick a return date.
   The Activity forwards both dates to Zig through JNI. Zig validates
   them and returns a status. The Activity updates the Book button.
   Timer and Contacts use the same division of work.
3. **Zig** — Open Circle Drawer or Cells. The Activity passes a custom
   Android View to Zig. Zig creates the rest of the UI via androidmeta,
   handles gestures and draws on Android Canvas.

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
| Cells | Tap A1 and type 12 over the selected 10. C1 updates from 20 to 24 and C3 from 35 to 39 as you type. Tap C1 to see `=A1*B1` or C3 for `=SUM(C1:C2)`. Enter `=C3` in A1 to see cycle detection. Tap Done to close the keyboard. Swipe to pan. |

In Cells, tap a cell near the bottom of the screen. The formula bar stays
at the top and the selected row scrolls above the keyboard. Try switching
cells with the keyboard open, then rotate the phone. Swiping the grid
should leave the editor and selection unchanged. Edits apply as you type.

## Code map

- [android/main.asm](android/main.asm) assembles the Activity and custom
  View using [ForgeDex](https://github.com/ForgeAndroid/forgedex).
  [activity.inc](shared/activity.inc) routes the seven tasks and loads
  `libseven.so` for tasks 3 through 7. [listeners.inc](shared/listeners.inc)
  forwards clicks, text changes and slider events to the active example.
- [widgets.inc](shared/widgets.inc) contains shared DEX form helpers.
  [ui.zig](shared/ui.zig) and [canvas.zig](shared/canvas.zig) wrap the
  corresponding Android APIs for the last two screens.
- [main.zig](main.zig) exports the JNI entry points. The hybrid tasks
  expose small functions alongside their models. [tests.zig](tests.zig)
  collects model and gesture tests that run without Android.
- [build.zig](build.zig) pins zig-bionic, ForgeDex, fasmg and apksign.
  Both the DEX includes and the typed Zig JNI bindings come from the
  same [androidmeta](https://github.com/ForgeAndroid/androidmeta) revision.

Cells uses A0 through Z99 and supports arithmetic, parentheses,
`add`, `sub`, `mul`, `div`, `sum` and `avg`. An edit invalidates cached values.
Visible cells evaluate on demand.

This is an in-memory demo. It keeps up to 100 people, 128 circles and 512
undo steps. Text inputs accept up to 42 UTF-16 code units. The spreadsheet
limits reference depth to 96 and displays errors for invalid expressions.

## License

The 7GUIs Android implementation is available under the [MIT license](LICENSE).
Third-party code retains its own licenses. The APK includes license texts
and notices in `META-INF/NOTICE`.
