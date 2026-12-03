const std = @import("std");

const days = [_][]const u8{ "day1", "day2" };

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const mod = b.addModule("shared", .{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
    });

    for (days) |day| {
        const exe = b.addExecutable(.{
            .name = day,
            .root_module = b.createModule(.{
                .root_source_file = b.path(b.fmt("src/{s}/main.zig", .{day})),
                .target = target,
                .optimize = optimize,
                .imports = &.{
                    .{ .name = "shared", .module = mod },
                },
            }),
        });

        // `zig build` (install) baut weiterhin alle Tage
        const install = b.addInstallArtifact(exe, .{});
        b.getInstallStep().dependOn(&install.step);

        // `zig build dayN` baut und startet nur diesen Tag
        const run_cmd = b.addRunArtifact(exe);
        run_cmd.step.dependOn(&install.step);
        run_cmd.addPassthruArgs();

        const run_step = b.step(day, b.fmt("Run {s}", .{day}));
        run_step.dependOn(&run_cmd.step);
    }
}
