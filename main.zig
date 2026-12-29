//! The native entry points for the hybrid and Zig examples.
//! Screens 1 and 2 have no native entry points.
const a = @import("android");
const Ui = @import("shared/ui.zig");
const flight = @import("examples/03-flight/flight.zig");
const timer = @import("examples/04-timer/timer.zig");
const crud = @import("examples/05-crud/crud.zig");
const circles = @import("examples/06-circles/circles.zig");
const cells = @import("examples/07-cells/cells.zig");
const V = a.view.View;
const Env = a.jni.Env;
const Activity = a.app.Activity;
const Canvas = a.graphics.Canvas;
const Paint = a.graphics.Paint;
const Event = a.view.MotionEvent;
const Painter = @import("shared/canvas.zig");

comptime {
    for (.{ "dateKey", "dateLabel", "bookingError", "confirmation" }) |name| expose(flight, name);
    for (.{ "tick", "elapsedText", "durationText" }) |name| expose(timer, name);
    for (.{ "changeContact", "contactRow", "contactName", "selectedRow", "canAdd" }) |name| expose(crud, name);
}

fn expose(comptime module: type, comptime name: []const u8) void {
    @export(&@field(module, name), .{ .name = "Java_dev_forgeandroid_seven_Main_" ++ name });
}

export fn Java_dev_forgeandroid_seven_Main_setupBoard(e: *Env, act: Activity.Ref, task: i32, board: V.Ref) callconv(.c) void {
    const u = Ui.init(e, act) catch return;
    const title: [:0]const u8 = if (task == 6) "Circle drawer" else "Cells";
    Activity.setTitle.CharSequence(e, act, e.newStringUTF(title) catch return) catch return;
    if (task == 6) circles.setup(u, board) catch return else cells.setup(u, board) catch return;
}

export fn Java_dev_forgeandroid_seven_Main_boardAction(e: *Env, act: Activity.Ref, id: i32) callconv(.c) void {
    const u = Ui.init(e, act) catch return;
    if (id == 73) cells.action(u, id) catch return else circles.action(u, id) catch return;
}

export fn Java_dev_forgeandroid_seven_Main_editCell(e: *Env, act: Activity.Ref) callconv(.c) void {
    cells.changed(Ui.init(e, act) catch return) catch return;
}

export fn Java_dev_forgeandroid_seven_Main_resizeCircle(e: *Env, act: Activity.Ref, n: i32, commit: u8) callconv(.c) void {
    circles.resize(Ui.init(e, act) catch return, n, commit != 0) catch return;
}

fn f(n: anytype) f32 {
    return @floatFromInt(n);
}

fn boardUi(e: *Env, view: V.Ref) !Ui {
    const ctx = (try V.getContext(e, view)).?;
    return Ui.init(e, (try e.cast(Activity, ctx)).?);
}

fn draw(e: *Env, view: V.Ref, canvas: Canvas.Ref) !void {
    const u = try boardUi(e, view);
    const paint = try Paint.new.none(e);
    try Paint.setAntiAlias(e, paint, true);
    const p = Painter{ .env = e, .canvas = canvas, .paint = paint };
    _ = try Canvas.save(e, canvas);
    try Canvas.scale.float_float(e, canvas, u.density, u.density);
    const width = f(try V.getWidth(e, view)) / u.density;
    const height = f(try V.getHeight(e, view)) / u.density;

    if (try V.getId(e, view) == 70) try cells.draw(p, width, height) else try circles.draw(p, width, height);
    try Canvas.restore(e, canvas);
}

export fn Java_dev_forgeandroid_seven_Board_onDraw(e: *Env, view: V.Ref, canvas: Canvas.Ref) callconv(.c) void {
    draw(e, view, canvas) catch return;
}

fn touch(e: *Env, view: V.Ref, event: Event.Ref) !void {
    const u = try boardUi(e, view);
    const x = (try Event.getX.none(e, event)) / u.density;
    const y = (try Event.getY.none(e, event)) / u.density;
    const kind = try Event.getActionMasked(e, event);

    if (try V.getId(e, view) == 70) try cells.touch(u, kind, x, y) else try circles.touch(u, kind, x, y);
}

export fn Java_dev_forgeandroid_seven_Board_onTouchEvent(e: *Env, view: V.Ref, event: Event.Ref) callconv(.c) u8 {
    touch(e, view, event) catch return 0;
    return 1;
}
