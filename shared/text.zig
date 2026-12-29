const std = @import("std");
const a = @import("android");

pub const Text = struct {
    buf: [128:0]u8 = @splat(0),
    pub fn init(s: []const u8) Text {
        std.debug.assert(s.len <= 128);
        var t: Text = .{};
        @memcpy(t.buf[0..s.len], s);
        return t;
    }
    pub fn str(t: *const Text) [:0]const u8 {
        return std.mem.sliceTo(&t.buf, 0);
    }
};

// EditText limits input to 42 UTF-16 units (up to 126 modified UTF-8 bytes).
pub fn read(e: *a.jni.Env, value: a.java.lang.String.Ref) !Text {
    const bytes = try e.getStringUTFChars(value);
    defer e.releaseStringUTFChars(value, bytes);
    if (bytes.len > 128) return error.TooLong;
    return Text.init(bytes);
}
