const std = @import("std");
const Path = std.Build.LazyPath;

const Abi = enum { arm64, x86_64 };
const min_sdk = 29;
const package = "dev.forgeandroid.seven";
const name = "seven";

pub fn build(b: *std.Build) void {
    const abi = b.option(Abi, "abi", "Android device architecture") orelse .arm64;
    const optimize = b.option(std.builtin.Optimize, "optimize", "Native optimization") orelse .small;
    const bionic = source(b, "ForgeAndroid/zig-bionic", "dbf800406ee540033c23afb840c79ba105fa5f4a");
    const meta = source(b, "ForgeAndroid/androidmeta", "0975aa1e47432344b13af69c152f3ce72b7fda86");
    const lib = nativeLibrary(b, abi, optimize, bionic, meta);
    b.step("native", "Compile just the Android shared library").dependOn(&b.addInstallArtifact(lib, .{}).step);

    const dex = source(b, "ForgeAndroid/forgedex", "bfdcc9d7f8417d22306fde1dcf99541606c90cf1");
    const sign = source(b, "ForgeAndroid/apksign", "2119744ec5f42a293e684c1c7cab040d21f018b8");
    const signer = b.addExecutable(.{ .name = "apksign", .root_module = b.createModule(.{
        .root_source_file = sign.path(b, "src/main.zig"),
        .target = b.graph.host,
        .optimize = .safe,
    }) });
    const pack = b.addSystemCommand(&.{ "sh", "tools/package.sh" });
    if (b.findProgram(.{ .names = &.{"fasmg"} })) |asm_path| {
        pack.addArg(asm_path);
    } else {
        const src = source(b, "tgrysztar/fasmg", "e6113304d59c9345176ba20c88956ec5ae6c5b65");
        const fasm = b.findProgramLazy(.{ .names = &.{"fasm"} });
        const assemble = std.Build.Step.Run.create(b, "Bootstrap fasmg from source");
        assemble.addFileArg(fasm);
        assemble.addArgs(&.{ "-m", "65536" });
        assemble.addFileArg(src.path(b, "core/source/linux/x64/fasmg.asm"));
        const exe = assemble.addOutputFileArg("fasmg");
        const chmod = b.addSystemCommand(&.{ "chmod", "+x" });
        chmod.addFileArg(exe);
        pack.step.dependOn(&chmod.step);
        pack.addFileArg(exe);
    }
    pack.addDirectoryArg(dex);
    pack.addDirectoryArg(meta);
    pack.addArtifactArg(signer);
    pack.addArtifactArg(lib);
    pack.addArgs(&.{ if (abi == .arm64) "arm64-v8a" else "x86_64", b.fmt("{d}", .{min_sdk}), package, name });
    const apk = pack.addOutputFileArg(name ++ ".apk");
    pack.addDirectoryArg(bionic);
    // fasmg follows nested includes outside Zig's dependency graph.
    pack.has_side_effects = true;
    b.getInstallStep().dependOn(&b.addInstallFile(apk, name ++ ".apk").step);

    const check = b.addSystemCommand(&.{ "sh", "tools/check-apk.sh" });
    check.addFileArg(apk);
    b.step("check-apk", "Check the DEX, JNI exports and ABI").dependOn(&check.step);

    const install = b.addSystemCommand(&.{ "adb", "install", "-r" });
    install.addFileArg(apk);
    b.step("install-apk", "Install on the selected adb device").dependOn(&install.step);
    const launch = b.addSystemCommand(&.{ "adb", "shell", "am", "start", "-n", package ++ "/.Main" });
    launch.step.dependOn(&install.step);
    b.step("run", "Install and launch on the selected adb device").dependOn(&launch.step);

    const tests = b.addTest(.{ .root_module = b.createModule(.{
        .root_source_file = b.path("tests.zig"),
        .target = b.graph.host,
    }) });
    b.step("test", "Test 7GUIs models on the host").dependOn(&b.addRunArtifact(tests).step);
}

fn nativeLibrary(b: *std.Build, abi: Abi, optimize: std.builtin.Optimize, bionic: Path, meta: Path) *std.Build.Step.Compile {
    const target = b.resolveTargetQuery(.{
        .cpu_arch = if (abi == .arm64) .aarch64 else .x86_64,
        .os_tag = .linux,
        .abi = .android,
        .android_api_level = min_sdk,
    });
    const api = b.createModule(.{
        .root_source_file = meta.path(b, "output/zig/android.zig"),
        .target = target,
        .optimize = optimize,
    });
    const config = b.addOptions();
    config.addOption(?u32, "min_sdk", min_sdk);
    api.addOptions("androidmeta_options.zig", config);
    const mod = b.createModule(.{
        .root_source_file = b.path("main.zig"),
        .target = target,
        .optimize = optimize,
    });
    mod.addImport("android", api);
    const lib = b.addLibrary(.{ .name = name, .linkage = .dynamic, .root_module = mod });
    lib.link_z_max_page_size = 16384;
    mod.link_libc = true;
    const profile = b.addSystemCommand(&.{"sh"});
    profile.addFileArg(bionic.path(b, "profile.sh"));
    profile.addArgs(&.{ @tagName(target.result.cpu.arch), b.fmt("{d}", .{min_sdk}) });
    mod.addLibraryPath(profile.addOutputDirectoryArg2("stubs", .{}));
    profile.addFileArg2(.zig_exe, .{ .make_absolute = true });
    profile.has_side_effects = true;
    lib.setLibCFile(profile.captureStdOut(.{}));
    lib.link_z_defs = true;
    mod.linkSystemLibrary("m", .{ .use_pkg_config = .no });
    return lib;
}

// Use Git for authenticated private repos and plain C sources whose own
// build scripts target older Zig versions. Zig caches each immutable tree.
fn source(b: *std.Build, repo: []const u8, rev: []const u8) Path {
    const fetch = b.addSystemCommand(&.{"sh"});
    fetch.addFileArg(b.path("tools/source.sh"));
    fetch.addArgs(&.{ repo, rev });
    return fetch.addOutputDirectoryArg2("source", .{});
}
