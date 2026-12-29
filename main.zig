//! The native entry points for the hybrid and Zig examples.
//! Screens 1 and 2 have no native entry points.
const a = @import("android");
const flight = @import("examples/03-flight/flight.zig");

comptime {
    for (.{ "dateKey", "dateLabel", "bookingError", "confirmation" }) |name| expose(flight, name);
}

fn expose(comptime module: type, comptime name: []const u8) void {
    @export(&@field(module, name), .{ .name = "Java_dev_forgeandroid_seven_Main_" ++ name });
}
