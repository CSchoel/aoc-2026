const std = @import("std");

const shared = @import("shared");

const waypoint = enum(u8) {
    r = 1,
    o = 2,
    y = 3,
    g = 4,
    b = 5,
    v = 6,
};

pub fn main(init: std.process.Init) !void {
    var debug_allocator = std.heap.DebugAllocator(.{}){};
    defer std.debug.assert(debug_allocator.deinit() == .ok);

    const gpa = debug_allocator.allocator();

    const file_content = try shared.read_file_to_string(gpa, init.io, "input2.txt");
    const file_content_clear = std.mem.trim(u8, file_content, &std.ascii.whitespace);
    defer gpa.free(file_content);
    try print_steps(file_content_clear);

    const sorted = try gpa.dupe(u8, file_content_clear);
    defer gpa.free(sorted);

    std.mem.sortUnstable(u8, sorted, {}, less_than);

    try print_steps(sorted);
}

fn print_steps(sequence: []const u8) !void {
    var currentPos = waypoint.r;
    var steps: u32 = 0;
    for (sequence) |char| {
        const targetPos = std.meta.stringToEnum(waypoint, &.{char}) orelse return error.UnknownLetter;

        const a = @backingInt(currentPos);
        const b = @backingInt(targetPos);

        var steps_added: u32 = 0;
        if (a < b) {
            steps_added = b - a;
        }
        if (a > b) {
            steps_added = (6 - a) + b;
        }
        if (a == b) {
            steps_added += 6;
        }
        std.debug.assert(steps_added <= 6);
        steps += steps_added;
        std.debug.print("a: {t}({d}) b: {t}({d}) -> steps: {d}({d})\n", .{ currentPos, a, targetPos, b, steps_added, steps });
        currentPos = targetPos;
    }
    std.debug.print("{d}\n", .{steps});
}

fn rank_table(comptime order: []const u8) [256]u8 {
    var table: [256]u8 = @splat(255);
    for (order, 0..) |c, i| {
        table[c] = @intCast(i);
    }
    return table;
}

const rank = rank_table("rvbgyo");

fn less_than(_: void, a: u8, b: u8) bool {
    return rank[a] < rank[b];
}
