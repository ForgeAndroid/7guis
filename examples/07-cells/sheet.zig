// Evaluate only requested cells. An edit invalidates cached values, and a
// visiting marker detects cycles without retaining a second dependency graph.
const std = @import("std");
const Text = @import("../../shared/text.zig").Text;
const Error = error{ Invalid, Cycle, TooDeep };
pub const Sheet = struct {
    const State = enum { dirty, visiting, ready, invalid, cycle };
    const Cell = struct { source: Text = .{}, state: State = .dirty, result: f64 = 0 };
    cells: [2600]Cell = @splat(.{}),
    selected: usize = 0,

    pub fn example(s: *Sheet) void {
        const rows = [_][3][]const u8{
            .{ "Price", "Qty", "Total" },
            .{ "10", "2", "=A1*B1" },
            .{ "5", "3", "=A2*B2" },
            .{ "Sum", "", "=SUM(C1:C2)" },
        };
        for (rows, 0..) |row, y| {
            for (row, 0..) |source, x| s.cells[y * 26 + x].source = Text.init(source);
        }
        s.selected = 26; // A1
    }

    pub fn set(s: *Sheet, i: usize, t: Text) void {
        if (std.mem.eql(u8, s.cells[i].source.str(), t.str())) return;
        s.cells[i].source = t;
        for (&s.cells) |*c| c.state = .dirty;
    }
    pub fn value(s: *Sheet, i: usize, depth: usize) Error!f64 {
        const c = &s.cells[i];
        switch (c.state) {
            .ready => return c.result,
            .visiting, .cycle => return error.Cycle,
            .invalid => return error.Invalid,
            .dirty => {},
        }
        if (depth > 96) return error.TooDeep;
        c.state = .visiting;
        const n = s.evaluate(c, depth) catch |err| {
            c.state = switch (err) {
                error.Invalid => .invalid,
                error.Cycle => .cycle,
                error.TooDeep => .dirty,
            };
            return err;
        };
        c.result = n;
        c.state = .ready;
        return n;
    }

    fn evaluate(s: *Sheet, c: *const Cell, depth: usize) Error!f64 {
        const text = std.mem.trim(u8, c.source.str(), " ");
        const n = if (text.len == 0) 0 else if (text[0] == '=') blk: {
            var parse = Parser{ .s = s, .rest = text[1..], .depth = depth };
            const v = try parse.expr(0);
            if (parse.rest.len != 0) return error.Invalid;
            break :blk v;
        } else std.fmt.parseFloat(f64, text) catch return error.Invalid;
        if (!std.math.isFinite(n)) return error.Invalid;
        return n;
    }
};

const Parser = struct {
    s: *Sheet,
    rest: []const u8,
    depth: usize,
    fn peek(p: *Parser) u8 {
        p.rest = std.mem.trimStart(u8, p.rest, " ");
        return if (p.rest.len == 0) 0 else p.rest[0];
    }
    fn eat(p: *Parser, c: u8) bool {
        if (p.peek() != c) return false;
        p.rest = p.rest[1..];
        return true;
    }
    fn ref(p: *Parser) Error!usize {
        const col = std.ascii.toUpper(p.peek());
        if (!std.ascii.isAlphabetic(col)) return error.Invalid;
        p.rest = p.rest[1..];
        var n: usize = 0;
        while (n < p.rest.len and std.ascii.isDigit(p.rest[n])) n += 1;
        const row = std.fmt.parseInt(usize, p.rest[0..n], 10) catch return error.Invalid;
        if (row > 99) return error.Invalid;
        p.rest = p.rest[n..];
        return row * 26 + (col - 'A');
    }
    fn atom(p: *Parser) Error!f64 {
        if (p.eat('-')) return -try p.atom();
        if (p.eat('(')) {
            const v = try p.expr(0);
            if (!p.eat(')')) return error.Invalid;
            return v;
        }
        if (std.ascii.isAlphabetic(p.peek())) {
            const n = std.mem.indexOfNone(u8, p.rest, "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ") orelse p.rest.len;
            if (n == 1) return p.s.value(try p.ref(), p.depth + 1);
            const name = p.rest[0..n];
            p.rest = p.rest[n..];
            if (!p.eat('(')) return error.Invalid;
            if (std.ascii.eqlIgnoreCase(name, "sum") or std.ascii.eqlIgnoreCase(name, "avg")) {
                const start = try p.ref();
                if (!p.eat(':')) return error.Invalid;
                const end = try p.ref();
                if (!p.eat(')') or start / 26 > end / 26 or start % 26 > end % 26) return error.Invalid;
                var total: f64 = 0;
                var count: f64 = 0;
                for (start / 26..end / 26 + 1) |y| for (start % 26..end % 26 + 1) |x| {
                    total += try p.s.value(y * 26 + x, p.depth + 1);
                    count += 1;
                };
                return if (std.ascii.eqlIgnoreCase(name, "sum")) total else total / count;
            }
            const a = try p.expr(0);
            if (!p.eat(',')) return error.Invalid;
            const b = try p.expr(0);
            if (!p.eat(')')) return error.Invalid;
            inline for (.{ "add", "sub", "mul", "div" }, "+-*/") |op, c| if (std.ascii.eqlIgnoreCase(name, op)) return calc(c, a, b);
            return error.Invalid;
        }
        const n = std.mem.indexOfNone(u8, p.rest, "0123456789.") orelse p.rest.len;
        const v = std.fmt.parseFloat(f64, p.rest[0..n]) catch return error.Invalid;
        p.rest = p.rest[n..];
        return v;
    }
    fn calc(op: u8, a: f64, b: f64) Error!f64 {
        return switch (op) {
            '+' => a + b,
            '-' => a - b,
            '*' => a * b,
            '/' => if (b != 0) a / b else error.Invalid,
            else => error.Invalid,
        };
    }
    fn expr(p: *Parser, min: u8) Error!f64 {
        var v = try p.atom();
        while (true) {
            const c = p.peek();
            const priority: u8 = switch (c) {
                '+', '-' => 1,
                '*', '/' => 2,
                else => break,
            };
            if (priority < min) break;
            p.rest = p.rest[1..];
            v = try calc(c, v, try p.expr(priority + 1));
        }
        return v;
    }
};
test "sheet references, ranges, edits, cycles and recovery" {
    const s = try std.testing.allocator.create(Sheet);
    defer std.testing.allocator.destroy(s);
    s.* = .{};
    s.set(0, Text.init("2"));
    s.set(26, Text.init("=A0 * 2 + 1"));
    s.set(2599, Text.init("=add(sum(A0:A1), 3)"));
    try std.testing.expectEqual(10, try s.value(2599, 0));
    s.set(0, Text.init("=Z99"));
    try std.testing.expectError(error.Cycle, s.value(2599, 0));
    s.set(0, Text.init("3"));
    try std.testing.expectEqual(13, try s.value(2599, 0));
    for ([_][]const u8{ "=A100", "=1/0", "=sum(B1:A2)", "=1 2", "=A0+" }) |bad| {
        s.set(1, Text.init(bad));
        try std.testing.expectError(error.Invalid, s.value(1, 0));
    }
}

test "changing A1 recalculates C1 and the linked range in C3" {
    const s = try std.testing.allocator.create(Sheet);
    defer std.testing.allocator.destroy(s);
    s.* = .{};
    s.example();
    const a1 = 26;
    const c1 = a1 + 2;
    const c3 = 3 * 26 + 2;
    try std.testing.expectEqual(35, try s.value(c3, 0));
    s.set(a1, Text.init("12"));
    try std.testing.expectEqual(24, try s.value(c1, 0));
    try std.testing.expectEqual(39, try s.value(c3, 0));
    s.set(a1, Text.init("=C3"));
    try std.testing.expectError(error.Cycle, s.value(c3, 0));
    s.set(a1, Text.init("10"));
    try std.testing.expectEqual(35, try s.value(c3, 0));
}
