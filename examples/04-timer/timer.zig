const std = @import("std");
const a = @import("android");
const Env = a.jni.Env;
const Activity = a.app.Activity;
const String = a.java.lang.String.Ref;
pub const Timer = struct {
    last: i64,
    elapsed: i64 = 0,
    duration: i64 = 15000,
    pub fn tick(t: *Timer, now: i64) void {
        if (t.elapsed < t.duration) t.elapsed = @min(t.duration, t.elapsed + @max(0, now - t.last));
        t.last = now;
    }
};

test "a completed timer can be extended after waiting" {
    var t = Timer{ .last = 0 };
    t.tick(17000);
    t.tick(25000);
    t.duration = 20000;
    t.tick(25500);
    try std.testing.expectEqual(15500, t.elapsed);
}

var timer: Timer = .{ .last = 0 };

fn advance(clock: *Timer, now: i64, seconds: i32, reset: bool) i32 {
    if (reset) clock.* = .{ .last = now };
    clock.tick(now);
    clock.duration = @as(i64, seconds) * 1000;
    clock.elapsed = @min(clock.elapsed, clock.duration);
    return @intCast(clock.elapsed);
}

pub fn tick(e: *Env, _: Activity.Ref, seconds: i32, reset: u8) callconv(.c) i32 {
    return advance(&timer, a.os.SystemClock.elapsedRealtime(e) catch return 0, seconds, reset != 0);
}

pub fn elapsedText(e: *Env, _: Activity.Ref, ms: i32) callconv(.c) ?String {
    var buf: [32]u8 = undefined;
    const label = std.fmt.bufPrintSentinel(&buf, "{d}.{d} s", .{ @divTrunc(ms, 1000), @mod(@divTrunc(ms, 100), 10) }, 0) catch return null;
    return e.newStringUTF(label) catch null;
}

pub fn durationText(e: *Env, _: Activity.Ref, seconds: i32) callconv(.c) ?String {
    var buf: [48]u8 = undefined;
    const label = std.fmt.bufPrintSentinel(&buf, "Duration    {d} s", .{seconds}, 0) catch return null;
    return e.newStringUTF(label) catch null;
}

test "dragging to zero, extending, then resetting the timer" {
    var t: Timer = .{ .last = 0 };
    try std.testing.expectEqual(3000, advance(&t, 8000, 3, false));
    try std.testing.expectEqual(0, advance(&t, 8500, 0, false));
    try std.testing.expectEqual(0, advance(&t, 9500, 10, false));
    try std.testing.expectEqual(250, advance(&t, 9750, 10, false));
    try std.testing.expectEqual(0, advance(&t, 9999, 10, true));
}
