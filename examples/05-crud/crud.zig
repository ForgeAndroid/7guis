const std = @import("std");
const a = @import("android");
const Env = a.jni.Env;
const Activity = a.app.Activity;
const String = a.java.lang.String.Ref;
const text = @import("../../shared/text.zig");
const Text = text.Text;
pub const Person = struct {
    first: Text,
    last: Text,
    pub fn matches(p: *const Person, filter: []const u8) bool {
        return std.ascii.startsWithIgnoreCase(p.last.str(), filter);
    }
};

pub const People = struct {
    items: [100]Person = undefined,
    len: usize = 0,
    selected: ?usize = null,
    pub fn add(p: *People, first: Text, last: Text) void {
        if (p.len == p.items.len) return;
        p.items[p.len] = .{ .first = first, .last = last };
        p.selected = p.len;
        p.len += 1;
    }
    pub fn remove(p: *People) void {
        const i = p.selected orelse return;
        p.len -= 1;
        std.mem.copyForwards(Person, p.items[i..p.len], p.items[i + 1 .. p.len + 1]);
        p.selected = null;
    }
};

test "deletion preserves prefix matches" {
    var p = People{};
    p.add(Text.init("A"), Text.init("Bell"));
    p.add(Text.init("B"), Text.init("Brown"));
    p.selected = 0;
    p.remove();
    try std.testing.expect(p.len == 1 and p.items[0].matches("br"));
}

const Contacts = struct {
    people: People = .{},
    rows: [100]usize = undefined,
    len: usize = 0,
    selected: i32 = -1,
    seeded: bool = false,

    fn change(self: *Contacts, id: i32, filter: []const u8, first: Text, last: Text) bool {
        const list = &self.people;
        if (!self.seeded) {
            self.seeded = true;
            list.add(Text.init("Hans"), Text.init("Emil"));
            list.add(Text.init("Max"), Text.init("Mustermann"));
            list.add(Text.init("Roman"), Text.init("Tisch"));
            list.selected = null;
        }
        switch (id) {
            0, 50 => list.selected = null,
            53, 54 => {
                if (first.str().len == 0 or last.str().len == 0) return false;
                if (id == 53) list.add(first, last) else if (list.selected) |i| {
                    list.items[i] = .{ .first = first, .last = last };
                }
            },
            55 => list.remove(),
            100...199 => {
                const row: usize = @intCast(id - 100);
                if (row < self.len) list.selected = self.rows[row];
            },
            else => {},
        }
        self.len = 0;
        self.selected = -1;
        for (list.items[0..list.len], 0..) |*person, i| {
            if (!person.matches(filter)) continue;
            self.rows[self.len] = i;
            if (list.selected == i) self.selected = @intCast(self.len);
            self.len += 1;
        }
        if (self.selected < 0) list.selected = null;
        return true;
    }
};

var contacts: Contacts = .{};
pub fn changeContact(e: *Env, _: Activity.Ref, id: i32, filter: String, first: String, last: String) callconv(.c) ?String {
    const prefix = text.read(e, filter) catch return null;
    const ok = contacts.change(id, prefix.str(), text.read(e, first) catch return null, text.read(e, last) catch return null);
    var buf: [64]u8 = undefined;
    const msg = if (ok) std.fmt.bufPrintSentinel(&buf, "{d} of {d} people", .{ contacts.len, contacts.people.len }, 0) catch return null else "Enter both names.";
    return e.newStringUTF(msg) catch null;
}

pub fn contactName(e: *Env, _: Activity.Ref, last: u8) callconv(.c) ?String {
    const i = contacts.people.selected orelse return e.newStringUTF("") catch null;
    const p = &contacts.people.items[i];
    return e.newStringUTF(if (last != 0) p.last.str() else p.first.str()) catch null;
}

pub fn contactRow(e: *Env, _: Activity.Ref, row: i32) callconv(.c) ?String {
    if (row < 0 or row >= contacts.len) return null;
    const p = &contacts.people.items[contacts.rows[@intCast(row)]];
    var buf: [260]u8 = undefined;
    const label = std.fmt.bufPrintSentinel(&buf, "{s}, {s}", .{ p.last.str(), p.first.str() }, 0) catch return null;
    return e.newStringUTF(label) catch null;
}

pub fn selectedRow(_: *Env, _: Activity.Ref) callconv(.c) i32 {
    return contacts.selected;
}

pub fn canAdd(_: *Env, _: Activity.Ref) callconv(.c) u8 {
    return @intFromBool(contacts.people.len < contacts.rows.len);
}

test "filtered edit and delete target the visible contact" {
    var c = Contacts{};
    try std.testing.expect(c.change(50, "mu", .{}, .{}));
    try std.testing.expect(c.change(100, "mu", .{}, .{}));
    try std.testing.expectEqual(1, c.people.selected.?);
    try std.testing.expect(!c.change(54, "mu", .{}, .{}));
    try std.testing.expect(c.change(54, "mu", Text.init("Sam"), Text.init("Muller")));
    try std.testing.expect(c.change(55, "mu", .{}, .{}));
    try std.testing.expectEqual(0, c.len);
    try std.testing.expectEqual(2, c.people.len);
    try std.testing.expectEqualStrings("Emil", c.people.items[0].last.str());
    try std.testing.expect(c.change(53, "mu", Text.init("Alex"), Text.init("Murray")));
    try std.testing.expectEqual(0, c.selected);
}
