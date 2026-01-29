const std = @import("std");
const nn = @import("nn");

const expect = std.testing.expect;
const expectEqual = std.testing.expectEqual;
const expectApproxEqAbs = std.testing.expectApproxEqAbs;
const eps_value = std.math.floatEps(f32);

pub fn main() !void {
    const gpa = std.heap.DebugAllocator(.{}).init;

    // training data
    const ins = [_]f32{ 1, 0, 0.2 };
    const want: f32 = 0.5;

    const Neuron = struct {
        weight: f32,
        bias: f32,
        fn print(self: *const @This(), buf: []u8) ![]u8 {
            return try std.fmt.bufPrint(buf, "{} | {}", .{ self.weight, self.bias });
        }
    };

    // initial network
    const network = [_]Neuron{
        .{
            .weight = 0.5,
            .bias = 0.1,
        },
        .{ .weight = -0.4, .bias = -0.1 },
    };
    var buf: [100]u8 = undefined;
    std.debug.print("STARTING\n{s}\n{s}\n\n", .{
        try network[0].print(buf[0..50]),
        try network[1].print(buf[50..]),
    });

    for (1..11) |i| {
        std.debug.print("GENERATION={}\n", .{i});
        for (ins) |in| {
            const Layer = struct { pre: f32, act: f32 };
            const stack = try std.array_list.Aligned(Layer, null).initCapacity(gpa.allocator(), 2);

            // run
            var l = stack.addOneAssumeCapacity();
            l.pre = weightedSum(in, network[0].weight, network[0].bias);
            l.act = normalize(l.pre);

            // run
            l = stack.addOneAssumeCapacity();
            l.pre = weightedSum(in, network[0].weight, network[0].bias);
            l.act = normalize(l.pre);
            std.debug.print("gave={}\twant={}\tgot={}\n", .{ in, want, l.act });

            // train
            l = try stack.pop();
            const d = dNormalize(l.pre) * 2 * (l.act - want);
            bias += d;
            weight += in * d;
            std.debug.print("weight={}\tbias={}\n", .{ weight, bias });
        }
        std.debug.print("\n", .{});
    }

    // std.debug.print("DONE TRAINING\n", .{});

    // for (ins) |in| {
    //     // run
    //     std.debug.print("weight={}\tbias={}\n", .{ weight, bias });
    //     const z = weightedSum(in, weight, bias);
    //     const a = normalize(z);
    //     std.debug.print("gave={}\twant={}\tgot={}\n", .{ in, want, a });
    // }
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
