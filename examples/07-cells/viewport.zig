// Sheet coordinates are in dp, including the fixed row and column headers.
const std = @import("std");
const Viewport = @This();
pub const cell_w = 86;
pub const cell_h = 48;
pub const gutter = 38;
const slop = 8;

x: f32 = 0,
y: f32 = 0,
width: f32 = 0,
height: f32 = 0,
origin_x: f32 = 0,
origin_y: f32 = 0,
down_x: f32 = 0,
down_y: f32 = 0,
moved: bool = false,
reveal: bool = true,

// Preserve room for the edited row on short landscape keyboards.
pub fn header(v: Viewport) f32 {
    return if (v.height < 2 * cell_h) 0 else cell_h;
}

fn clamp(v: *Viewport) void {
    v.x = @max(0, @min(gutter + 26 * cell_w - v.width, v.x));
    v.y = @max(0, @min(v.header() + 100 * cell_h - v.height, v.y));
}

fn show(offset: f32, index: usize, size: f32, space: f32) f32 {
    const start = @as(f32, @floatFromInt(index)) * size;
    return @min(start, @max(offset, start + size - space));
}

pub fn layout(v: *Viewport, width: f32, height: f32, selected: usize) void {
    // Reveal only on selection, edits or resizing. A drag must be free to
    // scroll away from the selected cell without snapping back on redraw.
    if (v.reveal or width != v.width or height != v.height) {
        v.width = width;
        v.height = height;
        v.x = show(v.x, selected % 26, cell_w, width - gutter);
        v.y = show(v.y, selected / 26, cell_h, height - v.header());
        v.reveal = false;
        v.clamp();
    }
}

pub fn down(v: *Viewport, x: f32, y: f32) void {
    v.down_x = x;
    v.down_y = y;
    v.origin_x = v.x;
    v.origin_y = v.y;
    v.moved = false;
}

fn beyondSlop(v: Viewport, x: f32, y: f32) bool {
    const dx = x - v.down_x;
    const dy = y - v.down_y;
    return dx * dx + dy * dy > slop * slop;
}

pub fn drag(v: *Viewport, x: f32, y: f32) bool {
    if (!v.moved and !v.beyondSlop(x, y)) return false;
    v.moved = true;
    v.reveal = false;
    v.x = v.origin_x + v.down_x - x;
    v.y = v.origin_y + v.down_y - y;
    v.clamp();
    return true;
}

pub fn tap(v: Viewport, x: f32, y: f32) ?usize {
    if (v.moved or v.beyondSlop(x, y) or x < gutter or y < v.header() or x >= v.width or y >= v.height) return null;
    const col: usize = @intFromFloat((x - gutter + v.x) / cell_w);
    const row: usize = @intFromFloat((y - v.header() + v.y) / cell_h);
    return if (col < 26 and row < 100) row * 26 + col else null;
}

test "a selected lower cell stays above the IME when the board shrinks" {
    var v: Viewport = .{};
    const c9 = 9 * 26 + 2;
    v.layout(360, 600, c9);
    try std.testing.expectEqual(0, v.y);
    v.down(250, 502);
    try std.testing.expectEqual(c9, v.tap(251, 503).?);
    v.layout(360, 192, c9);
    try std.testing.expectEqual(11 * cell_h - 192, v.y);
    v.down(250, 170);
    try std.testing.expectEqual(c9, v.tap(250, 170).?);
    v.layout(360, 600, c9);
    try std.testing.expectEqual(c9, v.tap(250, 170).?);
}

test "swipe scrolls without editing and redraw does not jump back" {
    var v: Viewport = .{};
    v.layout(320, 300, 0);
    v.down(210, 220);
    try std.testing.expect(!v.drag(207, 222));
    try std.testing.expect(v.drag(124, 124));
    try std.testing.expect(v.tap(124, 124) == null);
    v.layout(320, 300, 0);
    try std.testing.expectEqual(cell_w, v.x);
    try std.testing.expectEqual(2 * cell_h, v.y);
    v.down(55, 60);
    try std.testing.expectEqual(2 * 26 + 1, v.tap(55, 60).?);
    v.reveal = true;
    v.layout(320, 300, 0);
    try std.testing.expectEqual(0, v.x);
    try std.testing.expectEqual(0, v.y);
}

test "headers, releases outside the board and fast swipes never start edits" {
    var v: Viewport = .{};
    v.layout(320, 300, 0);
    for ([_][2]f32{ .{ 37, 50 }, .{ 45, 47 }, .{ 320, 60 }, .{ 120, 300 } }) |point| {
        v.down(point[0], point[1]);
        try std.testing.expect(v.tap(point[0], point[1]) == null);
    }
    v.down(115, 115);
    try std.testing.expect(v.tap(80, 80) == null);
}

test "every sheet cell remains selectable across narrow layouts and rotations" {
    var v: Viewport = .{};
    for (0..2600) |i| {
        for ([_][2]f32{ .{ 320, 560 }, .{ 320, 183 }, .{ 640, 126 }, .{ 640, 64 } }) |size| {
            v.layout(size[0], size[1], i);
            const x = gutter + @as(f32, @floatFromInt(i % 26)) * cell_w - v.x;
            const y = v.header() + @as(f32, @floatFromInt(i / 26)) * cell_h - v.y;
            try std.testing.expect(x >= gutter and x + cell_w <= v.width);
            try std.testing.expect(y >= v.header() and y + cell_h <= v.height);
            v.down(x + 1, y + 1);
            try std.testing.expectEqual(i, v.tap(x + 1, y + 1).?);
        }
    }
}
