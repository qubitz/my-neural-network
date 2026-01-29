const std = @import("std");
const nn = @import("nn");

const expect = std.testing.expect;
const expectEqual = std.testing.expectEqual;
const expectApproxEqAbs = std.testing.expectApproxEqAbs;
const eps_value = std.math.floatEps(f32);

pub fn main() !void {
    // const gpa = std.heap.DebugAllocator(.{}).init;

    // training data
    const ins = [_]f32{ 1, 0, 0.2 };
    const want: f32 = 0.5;

    const Neuron = struct {
        weight: f32,
        bias: f32,
        pre: f32 = 0,
        act: f32 = 0,
        c: f32 = 0,
        fn print(self: *const @This(), buf: []u8) ![]u8 {
            return try std.fmt.bufPrint(buf, "{} | {}", .{ self.weight, self.bias });
        }
    };

    // initial network
    var network = [_]Neuron{
        .{ .weight = 0.5, .bias = 0.1 },
        .{ .weight = -0.4, .bias = -0.1 },
    };
    var buf: [100]u8 = undefined;
    std.debug.print("STARTING\n0: {s}\n1: {s}\n", .{
        try network[0].print(buf[0..50]),
        try network[1].print(buf[50..]),
    });
    for (ins) |in| {
        const layer0 = &network[0];
        const act0 = normalize(weightedSum(in, layer0.weight, layer0.bias));

        const layer1 = &network[1];
        const act1 = normalize(weightedSum(act0, layer1.weight, layer1.bias));

        std.debug.print("gave={}\twant={}\tgot={}\n", .{ in, want, act1 });
    }
    std.debug.print("\n", .{});

    for (0..5) |i| {
        std.debug.print("GENERATION={}\n", .{i + 1});
        for (ins) |in| {
            // run
            var layer0 = &network[0];
            layer0.pre = weightedSum(in, layer0.weight, layer0.bias);
            layer0.act = normalize(layer0.pre);

            var layer1 = &network[1];
            layer1.pre = weightedSum(layer0.act, layer1.weight, layer1.bias);
            layer1.act = normalize(layer1.pre);
            std.debug.print("gave={}\twant={}\tgot={}\n", .{ in, want, layer1.act });

            // train
            var d = dNormalize(layer1.pre) * 2 * (layer1.act - want);
            layer1.bias += d;
            layer1.weight += layer0.act * d;
            layer1.c = layer1.weight * d;

            d = dNormalize(layer0.pre) * layer1.c;
            layer0.bias += d;
            layer0.weight += in * d;

            std.debug.print("0: {s}\n", .{try layer0.print(&buf)});
            std.debug.print("1: {s}\n", .{try layer1.print(&buf)});
        }
        std.debug.print("\n", .{});
    }

    std.debug.print("DONE TRAINING\n", .{});

    for (ins) |in| {
        const layer0 = &network[0];
        const act0 = normalize(weightedSum(in, layer0.weight, layer0.bias));

        const layer1 = &network[1];
        const act1 = normalize(weightedSum(act0, layer1.weight, layer1.bias));

        std.debug.print("gave={}\twant={}\tgot={}\n", .{ in, want, act1 });
    }
}

inline fn normalize(pre: f32) f32 {
    if (pre >= 0) {
        return 1 / (1 + @exp(-pre));
    } else {
        // helps to avoid overflow
        const exp = @exp(pre);
        return exp / (1 + exp);
    }
}

inline fn weightedSum(act_prev: f32, weight: f32, bias: f32) f32 {
    return act_prev * weight + bias;
}

inline fn dNormalize(pre: f32) f32 {
    // -e^x/(e^x - 1)^2
    const etox = std.math.exp(pre);
    const denom = std.math.pow(f32, etox - 1, 2);
    return -(etox / denom);
}
