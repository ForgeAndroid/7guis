// Short-lived UI access. All JNI references stay in the current callback.
const a = @import("android");
const w = a.widget;
const V = a.view.View;
const Group = a.view.ViewGroup;
const T = w.TextView;
const Activity = a.app.Activity;
const Text = @import("text.zig").Text;
const Ui = @This();
const Linear = w.LinearLayout;
const Gravity = a.view.Gravity;
const Ime = a.view.inputmethod.InputMethodManager;
pub const accent: u32 = 0xff00695c;
pub const ink: u32 = 0xff212121;
pub const muted: u32 = 0xff5b6266;
pub const bg: u32 = 0xffeeeeee;
pub const card: u32 = 0xffffffff;

e: *a.jni.Env,
act: Activity.Ref,
density: f32,

pub fn init(e: *a.jni.Env, act: Activity.Ref) !Ui {
    const res = (try a.content.Context.getResources(e, act)).?;
    const metrics = (try a.content.res.Resources.getDisplayMetrics(e, res)).?;
    return .{ .e = e, .act = act, .density = try a.util.DisplayMetrics.density.get(e, metrics) };
}

pub fn px(u: Ui, n: i32) i32 {
    return @intFromFloat(@round(@as(f32, @floatFromInt(n)) * u.density));
}

pub fn find(u: Ui, comptime C: type, id: i32) !C.Ref {
    const v = try Activity.findViewById(u.e, u.act, id) orelse return error.MissingView;
    return try u.e.cast(C, v) orelse error.WrongView;
}

pub fn attach(u: Ui, parent: anytype, view: anytype, id: i32, h: i32) !void {
    if (id != 0) try V.setId(u.e, view, id);
    try Group.addView.View_int_int(u.e, parent, view, -1, if (h > 0) u.px(h) else h);
}

pub fn column(u: Ui, parent: anytype, id: i32) !w.LinearLayout.Ref {
    const l = try w.LinearLayout.new.Context(u.e, u.act);
    try w.LinearLayout.setOrientation(u.e, l, w.LinearLayout.VERTICAL);
    try u.attach(parent, l, id, -2);
    return l;
}

pub fn row(u: Ui, parent: Linear.Ref) !Linear.Ref {
    const layout = try Linear.new.Context(u.e, u.act);
    try Linear.setOrientation(u.e, layout, Linear.HORIZONTAL);
    try Linear.setGravity(u.e, layout, Gravity.CENTER_VERTICAL | Gravity.END);
    try u.attach(parent, layout, 0, -2);
    return layout;
}

pub fn fill(u: Ui, parent: Linear.Ref, view: anytype, id: i32, vertical: bool) !void {
    const width: i32 = if (vertical) -1 else 0;
    const height: i32 = if (vertical) 0 else -2;
    const layout = try Linear.LayoutParams.new.int_int_float(u.e, width, height, @as(f32, 1));
    try V.setId(u.e, view, id);
    try Group.addView.View_LayoutParams(u.e, parent, view, layout);
}

pub fn page(u: Ui) !Linear.Ref {
    const scroll = try w.ScrollView.new.Context(u.e, u.act);
    const root = try u.column(scroll, 0);
    const pad = u.px(16);
    try V.setPadding(u.e, root, pad, pad, pad, pad);
    try Activity.setContentView.View(u.e, u.act, scroll);
    return root;
}

fn write(u: Ui, v: anytype, text: [:0]const u8) !void {
    const str = try u.e.newStringUTF(text);
    defer u.e.deleteLocalRef(str);
    try T.setText.CharSequence(u.e, v, str);
}

pub fn set(u: Ui, id: i32, text: [:0]const u8) !void {
    try u.write(try u.find(T, id), text);
}

pub fn enabled(u: Ui, id: i32, ok: bool) !void {
    try V.setEnabled(u.e, try u.find(V, id), ok);
}

pub fn read(u: Ui, id: i32) !Text {
    const cs = (try T.getText(u.e, try u.find(T, id))).?;
    const str = (try a.java.lang.Object.toString(u.e, cs)).?;
    return @import("text.zig").read(u.e, str);
}

pub fn label(u: Ui, parent: anytype, id: i32, text: [:0]const u8, size: f32, color: u32) !void {
    const t = try T.new.Context(u.e, u.act);
    try u.write(t, text);
    try T.setTextSize.float(u.e, t, size);
    try T.setTextColor.int(u.e, t, @as(i32, @bitCast(color)));
    try V.setPadding(u.e, t, 0, u.px(6), 0, u.px(8));
    try u.attach(parent, t, id, -2);
}

pub fn actionButton(u: Ui, text: [:0]const u8) !w.Button.Ref {
    const b = try w.Button.new.Context_AttributeSet_int(u.e, u.act, null, a.R.attr.buttonBarButtonStyle);
    try u.write(b, text);
    try T.setMinHeight(u.e, b, u.px(48));
    try V.setOnClickListener(u.e, b, (try u.e.cast(V.OnClickListener, u.act)).?);
    return b;
}

pub fn button(u: Ui, parent: Linear.Ref, id: i32, text: [:0]const u8) !void {
    try u.fill(parent, try u.actionButton(text), id, false);
}

pub fn inputField(u: Ui) !w.EditText.Ref {
    const input = try w.EditText.new.Context(u.e, u.act);
    try T.setSingleLine.boolean(u.e, input, true);
    try T.setInputType(u.e, input, @as(i32, 0x80001));
    try T.setMinHeight(u.e, input, u.px(48));
    // JNI modified UTF-8 takes up to three bytes per UTF-16 code unit.
    const limit = try a.text.InputFilter.LengthFilter.new(u.e, @as(i32, 42));
    try T.setFilters(u.e, input, try u.e.newObjectArray(a.text.InputFilter, 1, limit));
    return input;
}

pub fn keyboard(u: Ui, id: i32, show: bool) !void {
    const editor = try u.find(w.EditText, id);
    const name = try u.e.newStringUTF(a.content.Context.INPUT_METHOD_SERVICE);
    const service = try Activity.getSystemService(u.e, u.act, name) orelse return;
    const ime = (try u.e.cast(Ime, service)).?;
    if (show) {
        if (!try V.requestFocus.none(u.e, editor)) return;
        try w.EditText.selectAll(u.e, editor);
        _ = try Ime.showSoftInput.View_int(u.e, ime, editor, Ime.SHOW_IMPLICIT);
    } else {
        _ = try Ime.hideSoftInputFromWindow.IBinder_int(u.e, ime, try V.getWindowToken(u.e, editor), @as(i32, 0));
        try V.clearFocus(u.e, editor);
    }
}

pub fn slider(u: Ui, parent: anytype, id: i32, max: i32, progress: i32) !void {
    const bar = try w.SeekBar.new.Context(u.e, u.act);
    try w.ProgressBar.setMax(u.e, bar, max);
    try w.ProgressBar.setProgress.int(u.e, bar, progress);
    try w.SeekBar.setOnSeekBarChangeListener(u.e, bar, (try u.e.cast(w.SeekBar.OnSeekBarChangeListener, u.act)).?);
    try u.attach(parent, bar, id, 52);
}

pub fn update(u: Ui, id: i32, progress: i32) !void {
    try w.ProgressBar.setProgress.int(u.e, try u.find(w.ProgressBar, id), progress);
}

pub fn redraw(u: Ui, id: i32) !void {
    try V.invalidate.none(u.e, try u.find(V, id));
}
