const std = @import("std");
const a = @import("android");
const Env = a.jni.Env;
const Activity = a.app.Activity;
const String = a.java.lang.String.Ref;
const strings = @import("../../shared/text.zig");

// Numeric keys sort chronologically. The editor uses DD.MM.YYYY.
pub fn date(s: []const u8) ?u32 {
    if (s.len != 10 or s[2] != '.' or s[5] != '.') return null;
    for (s, 0..) |ch, i| if (i != 2 and i != 5 and !std.ascii.isDigit(ch)) return null;
    const d = std.fmt.parseInt(u32, s[0..2], 10) catch return null;
    const m = std.fmt.parseInt(u32, s[3..5], 10) catch return null;
    const y = std.fmt.parseInt(u32, s[6..], 10) catch return null;
    const leap = y % 4 == 0 and (y % 100 != 0 or y % 400 == 0);
    const days = [_]u32{ 31, if (leap) 29 else 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 };
    if (y == 0 or m < 1 or m > 12 or d < 1 or d > days[m - 1]) return null;
    return y * 10000 + m * 100 + d;
}

// Android numbers months from zero. The date fields show DD.MM.YYYY.
pub const PickerDate = struct {
    year: i32,
    month: i32,
    day: i32,

    pub fn parse(text: []const u8) ?PickerDate {
        const key = date(text) orelse return null;
        return .{ .year = @intCast(key / 10000), .month = @as(i32, @intCast(key / 100 % 100)) - 1, .day = @intCast(key % 100) };
    }

    pub fn formatDate(d: PickerDate, buf: *[11]u8) ![:0]const u8 {
        if (d.year < 1 or d.year > 9999 or d.month < 0 or d.month > 11 or d.day < 1 or d.day > 31) return error.InvalidDate;
        const text = try std.fmt.bufPrintSentinel(buf, "{d:0>2}.{d:0>2}.{d:0>4}", .{ @as(u32, @intCast(d.day)), @as(u32, @intCast(d.month + 1)), @as(u32, @intCast(d.year)) }, 0);
        if (date(text) == null) return error.InvalidDate;
        return text;
    }
};

pub fn canBook(first: ?u32, last: ?u32, round: bool) bool {
    return first != null and (!round or (last != null and last.? >= first.?));
}

test "picker round-trips calendar dates and Android month indices" {
    var buf: [11]u8 = undefined;
    for ([_][]const u8{ "01.01.2027", "29.02.2028", "31.12.2030" }, [_]i32{ 0, 1, 11 }) |text, month| {
        const d = PickerDate.parse(text).?;
        try std.testing.expectEqual(month, d.month);
        try std.testing.expectEqualStrings(text, try d.formatDate(&buf));
    }
    try std.testing.expectError(error.InvalidDate, (PickerDate{ .year = 2027, .month = 1, .day = 29 }).formatDate(&buf));
}

test "return validation applies only to round trips" {
    const d = date("01.01.2027");
    try std.testing.expect(canBook(d, null, false));
    try std.testing.expect(canBook(d, d, true));
    try std.testing.expect(!canBook(d, date("31.12.2026"), true));
    try std.testing.expect(!canBook(d, null, true));
    try std.testing.expect(!canBook(null, d, false));
}

test "calendar boundaries and ordering" {
    try std.testing.expect(date("29.02.1900") == null and date("31.04.2026") == null);
    try std.testing.expect(date("29.02.2000").? < date("01.03.2000").?);
}

fn today(e: *Env) !PickerDate {
    const Calendar = a.java.util.Calendar;
    const now = try a.java.util.GregorianCalendar.new.none(e);
    return .{ .year = try Calendar.get(e, now, Calendar.YEAR), .month = try Calendar.get(e, now, Calendar.MONTH), .day = try Calendar.get(e, now, Calendar.DAY_OF_MONTH) };
}

pub fn dateKey(e: *Env, _: Activity.Ref, input: String) callconv(.c) i32 {
    const field = strings.read(e, input) catch return 0;
    if (date(field.str())) |key| return @intCast(key);
    const d = today(e) catch return 0;
    return d.year * 10000 + (d.month + 1) * 100 + d.day;
}

pub fn dateLabel(e: *Env, _: Activity.Ref, year: i32, month: i32, day: i32) callconv(.c) ?String {
    const d = if (year == 0) today(e) catch return null else PickerDate{ .year = year, .month = month, .day = day };
    var buf: [11]u8 = undefined;
    return e.newStringUTF(d.formatDate(&buf) catch return null) catch null;
}

// 0 means bookable, 1 is an invalid date, 2 is an invalid order.
fn status(first: []const u8, last: []const u8, round: bool) i32 {
    const dep = date(first);
    const ret = date(last);
    if (canBook(dep, ret, round)) return 0;
    return if (dep == null or ret == null) 1 else 2;
}

pub fn bookingError(e: *Env, _: Activity.Ref, first: String, last: String, round: u8) callconv(.c) i32 {
    const start = strings.read(e, first) catch return 1;
    const end = strings.read(e, last) catch return 1;
    return status(start.str(), end.str(), round != 0);
}

pub fn confirmation(e: *Env, _: Activity.Ref, first: String, last: String, round: u8) callconv(.c) ?String {
    const start = strings.read(e, first) catch return null;
    const end = strings.read(e, last) catch return null;
    var buf: [160]u8 = undefined;
    const msg = if (round != 0)
        std.fmt.bufPrintSentinel(&buf, "Return flight booked for {s} to {s}.", .{ start.str(), end.str() }, 0)
    else
        std.fmt.bufPrintSentinel(&buf, "One-way flight booked for {s}.", .{start.str()}, 0);
    return e.newStringUTF(msg catch return null) catch null;
}

test "flight form distinguishes invalid dates from return order" {
    try std.testing.expectEqual(0, status("02.01.2027", "", false));
    try std.testing.expectEqual(1, status("31.02.2027", "", false));
    try std.testing.expectEqual(2, status("02.01.2027", "01.01.2027", true));
}
