//! The native entry points for the hybrid and Zig examples.
//! Screens 1 and 2 have no native entry points.
const a = @import("android");
const flight = @import("examples/03-flight/flight.zig");
const timer = @import("examples/04-timer/timer.zig");
const crud = @import("examples/05-crud/crud.zig");

comptime {
    for (.{ "dateKey", "dateLabel", "bookingError", "confirmation" }) |name| expose(flight, name);
    for (.{ "tick", "elapsedText", "durationText" }) |name| expose(timer, name);
    for (.{ "changeContact", "contactRow", "contactName", "selectedRow", "canAdd" }) |name| expose(crud, name);
}

fn expose(comptime module: type, comptime name: []const u8) void {
    @export(&@field(module, name), .{ .name = "Java_dev_forgeandroid_seven_Main_" ++ name });
}
