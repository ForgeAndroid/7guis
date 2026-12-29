# 7GUIs on Android

Android implementations of the [7GUIs tasks](https://eugenkiss.github.io/7guis/tasks/).

| Screen | ForgeDex | Zig |
| --- | --- | --- |
| 01 Counter | [Button and counter](examples/01-counter/counter.inc) | — |
| 02 Temperature converter | [Text watcher, parsing and arithmetic](examples/02-temperature/temperature.inc) | — |

## Try it

Use Linux, Zig 0.17.1, Git, tar, zip, POSIX sh, coreutils, flock and fasmg.
If fasmg is missing, the build can bootstrap it using fasm on x86_64 Linux.
The build uses ForgeDex and androidmeta to produce a signed DEX-only APK.

```sh
git clone https://github.com/ForgeAndroid/7guis.git
cd 7guis
zig build
```

Install `zig-out/seven.apk` on Android 10 or newer. Run
`zig build check-apk` to check the archive and its DEX header.

## Device checklist

| Task | Interaction to try |
| --- | --- |
| Counter | Start with a fresh launch. Tap Count twice and check that the value reaches 2. |
| Temperature converter | Enter 32 °F and check for 0 °C. Enter 100 °C and check for 212 °F. A lone minus sign should leave the other field unchanged. |

## License

The 7GUIs Android implementation is available under the [MIT license](LICENSE).
Third-party code retains its own licenses. The APK includes license texts
and notices in `META-INF/NOTICE`.
