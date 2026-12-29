const std = @import("std");
const a = @import("android");
const Ui = @import("../../shared/ui.zig");
const Painter = @import("../../shared/canvas.zig");
const V = a.view.View;
const Paint = a.graphics.Paint;
const Event = a.view.MotionEvent;
var circles: Circles = .{};

pub fn setup(u: Ui, board: V.Ref) !void {
    const root = try u.page();
    try u.label(root, 0, "Tap to add or select. Use the slider to resize.", 15, Ui.muted);
    try u.attach(root, board, 60, 280);
    try u.slider(root, 61, 176, 32);
    const actions = try u.row(root);
    try u.button(actions, 62, "Undo");
    try u.button(actions, 63, "Redo");
    try syncCircles(u);
}

pub fn action(u: Ui, id: i32) !void {
    if (id == 62) circles.undo() else if (id == 63) circles.redo();
    try syncCircles(u);
}

pub fn resize(u: Ui, n: i32, commit: bool) !void {
    if (commit) {
        circles.commit();
        try syncCircles(u);
    } else {
        circles.preview = n + 16;
        try u.redraw(60);
    }
}

pub fn touch(u: Ui, kind: i32, x: f32, y: f32) !void {
    if (kind == Event.ACTION_UP) {
        circles.tap(x, y);
        try syncCircles(u);
    }
}

fn syncCircles(u: Ui) !void {
    try u.enabled(62, circles.cursor > 0);
    try u.enabled(63, circles.cursor < circles.end);
    try u.enabled(61, circles.selected != null);
    if (circles.selected) |i| try u.update(61, circles.items[i].d - 16);
    try u.redraw(60);
}

fn f(n: anytype) f32 {
    return @floatFromInt(n);
}

pub fn draw(p: Painter, width: f32, height: f32) !void {
    const e = p.env;
    const paint = p.paint;
    try p.box(0, 0, width, height, 10, Ui.card);
    if (circles.selected) |i| {
        const c = circles.items[i];
        try p.circle(c.x, c.y, f(circles.preview orelse c.d) / 2, 0xffc6cfce);
    }
    try Paint.setStyle(e, paint, try Paint.Style.STROKE.get(e));
    try Paint.setStrokeWidth(e, paint, 2);
    for (circles.items[0..circles.len], 0..) |c, i| {
        const selected = circles.selected == i;
        const d = if (selected) circles.preview orelse c.d else c.d;
        try p.circle(c.x, c.y, f(d) / 2, if (selected) Ui.accent else Ui.ink);
    }
}

pub const Circles = struct {
    const Circle = struct { x: f32, y: f32, d: i32 };
    const Edit = struct { index: usize, before: ?Circle, after: Circle };
    items: [128]Circle = undefined,
    len: usize = 0,
    history: [512]Edit = undefined,
    cursor: usize = 0,
    end: usize = 0,
    selected: ?usize = null,
    preview: ?i32 = null,

    fn apply(s: *Circles, e: Edit) void {
        if (s.cursor == s.history.len) {
            std.mem.copyForwards(Edit, s.history[0 .. s.cursor - 1], s.history[1..]);
            s.cursor -= 1;
        }
        s.history[s.cursor] = e;
        s.cursor += 1;
        s.end = s.cursor;
        s.items[e.index] = e.after;
        s.len = @max(s.len, e.index + 1);
        s.selected = e.index;
    }
    pub fn tap(s: *Circles, x: f32, y: f32) void {
        var best: f32 = std.math.inf(f32);
        s.selected = null;
        s.preview = null;
        for (s.items[0..s.len], 0..) |c, i| {
            const dist = (x - c.x) * (x - c.x) + (y - c.y) * (y - c.y);
            const d: f32 = @floatFromInt(c.d);
            if (dist <= d * d / 4 and dist < best) {
                best = dist;
                s.selected = i;
            }
        }
        if (s.selected == null and s.len < s.items.len) s.apply(.{ .index = s.len, .before = null, .after = .{ .x = x, .y = y, .d = 48 } });
    }
    pub fn commit(s: *Circles) void {
        const i = s.selected orelse return;
        const d = s.preview orelse return;
        s.preview = null;
        const c = s.items[i];
        if (c.d != d) s.apply(.{ .index = i, .before = c, .after = .{ .x = c.x, .y = c.y, .d = d } });
    }
    pub fn undo(s: *Circles) void {
        if (s.cursor == 0) return;
        s.cursor -= 1;
        const e = s.history[s.cursor];
        if (e.before) |old| {
            s.items[e.index] = old;
            s.selected = e.index;
        } else {
            s.len -= 1;
            s.selected = null;
        }
        s.preview = null;
    }
    pub fn redo(s: *Circles) void {
        if (s.cursor >= s.end) return;
        const e = s.history[s.cursor];
        s.items[e.index] = e.after;
        s.len = @max(s.len, e.index + 1);
        s.selected = e.index;
        s.cursor += 1;
    }
};

test "nearest circle, one edit per gesture, undo and branch" {
    var s = Circles{};
    s.tap(0, 0);
    s.tap(30, 0);
    s.tap(12, 0);
    try std.testing.expectEqual(0, s.selected.?);
    s.preview = 60;
    s.preview = 80;
    s.commit();
    s.undo();
    try std.testing.expectEqual(48, s.items[0].d);
    s.redo();
    try std.testing.expectEqual(80, s.items[0].d);
    s.undo();
    s.undo();
    s.tap(100, 100);
    s.redo();
    try std.testing.expectEqual(100, s.items[1].x);
}
