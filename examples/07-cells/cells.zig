const std = @import("std");
const a = @import("android");
const Ui = @import("../../shared/ui.zig");
const Painter = @import("../../shared/canvas.zig");
const V = a.view.View;
const Canvas = a.graphics.Canvas;
const Event = a.view.MotionEvent;
var sheet: @import("sheet.zig").Sheet = .{};
var sheet_initialized = false;
const Viewport = @import("viewport.zig");
const cellW = Viewport.cell_w;
const cellH = Viewport.cell_h;
const gutter = Viewport.gutter;
var pan: Viewport = .{};
var loading_cell = false;

pub fn setup(u: Ui, board: V.Ref) !void {
    if (!sheet_initialized) {
        sheet.example();
        sheet_initialized = true;
    }
    try sheetPage(u, board);
    try selectCell(u, sheet.selected);
}

// Only the grid resizes when the IME opens. Its editor stays above the grid.
fn sheetPage(u: Ui, board: V.Ref) !void {
    const Linear = a.widget.LinearLayout;
    const T = a.widget.TextView;
    const Window = a.view.Window;
    const Params = a.view.WindowManager.LayoutParams;
    const Info = a.view.inputmethod.EditorInfo;
    try Window.setSoftInputMode(u.e, (try a.app.Activity.getWindow(u.e, u.act)).?, Params.SOFT_INPUT_ADJUST_RESIZE | Params.SOFT_INPUT_STATE_ALWAYS_HIDDEN);
    const root = try Linear.new.Context(u.e, u.act);
    try Linear.setOrientation(u.e, root, Linear.VERTICAL);
    const bar = try u.row(root);
    const address = try T.new.Context(u.e, u.act);
    try T.setGravity(u.e, address, a.view.Gravity.CENTER);
    try T.setTextColor.int(u.e, address, @as(i32, @bitCast(Ui.accent)));
    try V.setId(u.e, address, 71);
    try V.setLabelFor(u.e, address, 72);
    try a.view.ViewGroup.addView.View_int_int(u.e, bar, address, u.px(52), @as(i32, -2));
    const editor = try u.inputField();
    try T.setHint.CharSequence(u.e, editor, try u.e.newStringUTF("Value or formula"));
    try T.setImeOptions(u.e, editor, Info.IME_ACTION_DONE | Info.IME_FLAG_NO_FULLSCREEN | Info.IME_FLAG_NO_EXTRACT_UI);
    try T.setSelectAllOnFocus(u.e, editor, true);
    // Restoring an EditText independently could overwrite a different cell.
    try V.setSaveEnabled(u.e, editor, false);
    try u.fill(bar, editor, 72, false);
    try T.addTextChangedListener(u.e, editor, (try u.e.cast(a.text.TextWatcher, u.act)).?);
    const done = try u.actionButton("Done");
    try V.setId(u.e, done, 73);
    try a.view.ViewGroup.addView.View_int_int(u.e, bar, done, @as(i32, -2), @as(i32, -2));
    try u.fill(root, board, 70, true);
    try a.app.Activity.setContentView.View(u.e, u.act, root);
}

fn selectCell(u: Ui, i: usize) !void {
    // setText synchronously calls the same watcher as a user edit.
    loading_cell = true;
    defer loading_cell = false;
    sheet.selected = i;
    pan.reveal = true;
    var buf: [8]u8 = undefined;
    try u.set(71, try std.fmt.bufPrintSentinel(&buf, "{c}{d}", .{ @as(u8, @intCast('A' + i % 26)), i / 26 }, 0));
    try u.set(72, sheet.cells[i].source.str());
    try u.redraw(70);
}

fn cellLabel(i: usize, buf: *[48]u8) [:0]const u8 {
    const source = sheet.cells[i].source.str();
    if (source.len == 0) return "";
    const n = sheet.value(i, 0) catch |err| return switch (err) {
        error.Cycle => "#CYCLE",
        error.TooDeep => "#DEPTH",
        error.Invalid => if (source[0] == '=') "#ERROR" else source,
    };
    if (@abs(n) > 9999999) return std.fmt.bufPrintSentinel(buf, "{e:.2}", .{n}, 0) catch "#NUM";
    return if (@trunc(n) == n) std.fmt.bufPrintSentinel(buf, "{d:.0}", .{n}, 0) catch "#NUM" else std.fmt.bufPrintSentinel(buf, "{d:.2}", .{n}, 0) catch "#NUM";
}

fn f(n: anytype) f32 {
    return @floatFromInt(n);
}

pub fn draw(p: Painter, width: f32, height: f32) !void {
    try p.box(0, 0, width, height, 0, 0xffcdd3d5);
    var buf: [48]u8 = undefined;
    pan.layout(width, height, sheet.selected);
    const left: usize = @intFromFloat(pan.x / cellW);
    const top: usize = @intFromFloat(pan.y / cellH);
    for (top..100) |row| {
        const y = pan.header() + f(row) * cellH - pan.y;
        if (y >= height) break;
        for (left..26) |col| {
            const x = gutter + f(col) * cellW - pan.x;
            if (x >= width) break;
            const i = row * 26 + col;
            const selected = i == sheet.selected;
            const formula = std.mem.startsWith(u8, sheet.cells[i].source.str(), "=");
            try p.box(x + 1, y + 1, x + cellW, y + cellH, 0, if (selected) 0xffdaf2ed else Ui.card);
            const label = cellLabel(i, &buf);
            if (label.len != 0) {
                _ = try Canvas.save(p.env, p.canvas);
                _ = try Canvas.clipRect.float_float_float_float(p.env, p.canvas, x + 4, y, x + cellW - 4, y + cellH);
                try p.text(label, x + cellW / 2, y + 29, 15, if (formula) Ui.accent else Ui.ink, formula);
                try Canvas.restore(p.env, p.canvas);
            }
            if (selected) {
                try p.line(x + 1, y + 1, x + cellW - 1, y + 1, 2, Ui.accent);
                try p.line(x + 1, y + cellH - 1, x + cellW - 1, y + cellH - 1, 2, Ui.accent);
                try p.line(x + 1, y + 1, x + 1, y + cellH - 1, 2, Ui.accent);
                try p.line(x + cellW - 1, y + 1, x + cellW - 1, y + cellH - 1, 2, Ui.accent);
            }
        }
        try p.box(0, y, gutter, y + cellH, 0, Ui.bg);
        try p.text(try std.fmt.bufPrintSentinel(&buf, "{d}", .{row}, 0), gutter / 2, y + 29, 14, if (row == sheet.selected / 26) Ui.accent else Ui.muted, true);
    }
    if (pan.header() == 0) return;
    try p.box(0, 0, width, cellH, 0, Ui.bg);
    for (left..26) |col| {
        const x = gutter + f(col) * cellW - pan.x;
        if (x >= width) break;
        try p.text(try std.fmt.bufPrintSentinel(&buf, "{c}", .{@as(u8, @intCast('A' + col))}, 0), x + cellW / 2, 29, 14, if (col == sheet.selected % 26) Ui.accent else Ui.muted, true);
    }
    try p.box(0, 0, gutter, cellH, 0, Ui.bg);
}

pub fn changed(u: Ui) !void {
    if (loading_cell) return;
    sheet.set(sheet.selected, try u.read(72));
    pan.reveal = true;
    try u.redraw(70);
}

pub fn action(u: Ui, id: i32) !void {
    if (id == 73) try u.keyboard(72, false);
}

pub fn touch(u: Ui, kind: i32, x: f32, y: f32) !void {
    switch (kind) {
        Event.ACTION_DOWN => pan.down(x, y),
        Event.ACTION_MOVE => if (pan.drag(x, y)) try u.redraw(70),
        Event.ACTION_UP => {
            if (pan.tap(x, y)) |i| {
                try selectCell(u, i);
                try u.keyboard(72, true);
            }
        },
        Event.ACTION_CANCEL => pan.moved = true,
        else => {},
    }
}
