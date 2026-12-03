const std = @import("std");
const Io = std.Io;

const shared = @import("shared");

pub fn main(init: std.process.Init) !void {
    var debug_allocator = std.heap.DebugAllocator(.{}){};
    defer std.debug.assert(debug_allocator.deinit() == .ok);

    const gpa = debug_allocator.allocator();

    const lines = try shared.read_file_to_slice(gpa, init.io, "input1a.txt");
    defer lines.deinit();

    var id_counts = try countIds_and_sort(gpa, lines.items);
    defer id_counts.deinit(gpa);
    var answer: u32 = 1;
    for (id_counts.keys()[0..3]) |id| {
        const id_as_int = try std.fmt.parseInt(u32, id, 10);
        answer = answer * id_as_int;
    }
    std.debug.print("{d}\n", .{answer});
    answer = 1;
    for (id_counts.keys()[id_counts.keys().len - 3 .. id_counts.keys().len]) |id| {
        const id_as_int = try std.fmt.parseInt(u32, id, 10);
        answer = answer * id_as_int;
    }
    std.debug.print("{d}\n", .{answer});
}

fn countIds_and_sort(gpa: std.mem.Allocator, lines: []const []const u8) !std.StringArrayHashMapUnmanaged(u32) {
    var id_counts: std.StringArrayHashMapUnmanaged(u32) = .empty;
    errdefer id_counts.deinit(gpa);

    for (lines) |line| {
        const id = try id_counts.getOrPut(gpa, line);
        if (!id.found_existing) id.value_ptr.* = 0;
        id.value_ptr.* += 1;
    }

    const Sort_Ctx = struct {
        values: []const u32,

        pub fn lessThan(ctx: @This(), a: usize, b: usize) bool {
            return ctx.values[a] > ctx.values[b];
        }
    };

    id_counts.sort(Sort_Ctx{ .values = id_counts.values() });

    return id_counts;
}
