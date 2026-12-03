const std = @import("std");

pub const Lines = struct {
    arena: *std.heap.ArenaAllocator,
    items: []const []const u8,

    pub fn deinit(self: Lines) void {
        const gpa = self.arena.child_allocator;
        self.arena.deinit();
        gpa.destroy(self.arena);
    }
};

pub fn read_file_to_slice(gpa: std.mem.Allocator, io: std.Io, filename: []const u8) !Lines {
    const arena = try gpa.create(std.heap.ArenaAllocator);
    errdefer gpa.destroy(arena);
    arena.* = .init(gpa);
    errdefer arena.deinit();

    const aa = arena.allocator();

    const file = try std.Io.Dir.cwd().openFile(io, filename, .{});
    defer file.close(io);

    var buffer: [4096]u8 = undefined;
    var file_reader = file.reader(io, &buffer);

    var lines: std.ArrayList([]const u8) = .empty;

    while (try file_reader.interface.takeDelimiter('\n')) |line| {
        try lines.append(aa, try aa.dupe(u8, line));
    }
    return .{ .arena = arena, .items = lines.items };
}

pub fn read_file_to_string(gpa: std.mem.Allocator, io: std.Io, filename: []const u8) ![]const u8 {
    const content = try std.Io.Dir.cwd().readFileAlloc(io, filename, gpa, .unlimited);
    return content;
}
