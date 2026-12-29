const std = @import("std");
const Path = std.Build.LazyPath;

const min_sdk = 29;
const package = "dev.forgeandroid.seven";
const name = "seven";

pub fn build(b: *std.Build) void {
    const meta = source(b, "ForgeAndroid/androidmeta", "0975aa1e47432344b13af69c152f3ce72b7fda86");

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
    pack.addArgs(&.{ b.fmt("{d}", .{min_sdk}), package, name });
    const apk = pack.addOutputFileArg(name ++ ".apk");
    // fasmg follows nested includes outside Zig's dependency graph.
    pack.has_side_effects = true;
    b.getInstallStep().dependOn(&b.addInstallFile(apk, name ++ ".apk").step);

    const check = b.addSystemCommand(&.{ "sh", "tools/check-apk.sh" });
    check.addFileArg(apk);
    b.step("check-apk", "Check the DEX and APK signature").dependOn(&check.step);

    const install = b.addSystemCommand(&.{ "adb", "install", "-r" });
    install.addFileArg(apk);
    b.step("install-apk", "Install on the selected adb device").dependOn(&install.step);
    const launch = b.addSystemCommand(&.{ "adb", "shell", "am", "start", "-n", package ++ "/.Main" });
    launch.step.dependOn(&install.step);
    b.step("run", "Install and launch on the selected adb device").dependOn(&launch.step);
}

// Use Git for authenticated private repos and plain C sources whose own
// build scripts target older Zig versions. Zig caches each immutable tree.
fn source(b: *std.Build, repo: []const u8, rev: []const u8) Path {
    const fetch = b.addSystemCommand(&.{"sh"});
    fetch.addFileArg(b.path("tools/source.sh"));
    fetch.addArgs(&.{ repo, rev });
    return fetch.addOutputDirectoryArg2("source", .{});
}
