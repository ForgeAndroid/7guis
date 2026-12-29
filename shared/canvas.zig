//! Small drawing vocabulary backed by androidmeta's typed JNI calls.
const android = @import("android");
const Canvas = android.graphics.Canvas;
const Paint = android.graphics.Paint;
const Painter = @This();

env: *android.jni.Env,
canvas: Canvas.Ref,
paint: Paint.Ref,

fn color(p: Painter, argb: u32) !void {
    try Paint.setColor.int(p.env, p.paint, @as(i32, @bitCast(argb)));
}

pub fn circle(p: Painter, x: f32, y: f32, radius: f32, argb: u32) !void {
    try p.color(argb);
    try Canvas.drawCircle(p.env, p.canvas, x, y, radius, p.paint);
}

pub fn box(p: Painter, x: f32, y: f32, right: f32, bottom: f32, radius: f32, argb: u32) !void {
    try p.color(argb);
    try Canvas.drawRoundRect.float_float_float_float_float_float_Paint(p.env, p.canvas, x, y, right, bottom, radius, radius, p.paint);
}

pub fn line(p: Painter, x: f32, y: f32, x2: f32, y2: f32, width: f32, argb: u32) !void {
    try p.color(argb);
    try Paint.setStrokeWidth(p.env, p.paint, width);
    try Canvas.drawLine(p.env, p.canvas, x, y, x2, y2, p.paint);
}

pub fn text(p: Painter, label: [:0]const u8, x: f32, y: f32, size: f32, argb: u32, bold: bool) !void {
    const str = try p.env.newStringUTF(label);
    defer p.env.deleteLocalRef(str);
    try p.color(argb);
    try Paint.setTextSize(p.env, p.paint, size);
    try Paint.setFakeBoldText(p.env, p.paint, bold);
    const width = try Paint.measureText.String(p.env, p.paint, str);
    try Canvas.drawText.String_float_float_Paint(p.env, p.canvas, str, x - width / 2, y, p.paint);
}
