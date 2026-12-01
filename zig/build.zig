const std = @import("std");

pub fn build(b: *std.Build) void {
    const tgt = b.standardTargetOptions(.{ });
    const optimize = b.standardOptimizeOption(.{ });

    const root = b.addModule("advent", .{
        .root_source_file = b.path("src/root.zig"),
        .target = tgt,
        .optimize = optimize,
    });

    const exe = b.addExecutable(.{
        .name = "advent2026",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = tgt,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "Advent", .module = root, },
            }
        }),
    });

    const run = b.step("run", "runn");
    const runcmd = b.addRunArtifact(exe);

    run.dependOn(&runcmd.step);
    runcmd.step.dependOn(b.getInstallStep());
    runcmd.addPassthruArgs();
}
