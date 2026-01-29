const std = @import("std");
const nn = @import("nn");

const expect = std.testing.expect;
const expectEqual = std.testing.expectEqual;
const expectApproxEqAbs = std.testing.expectApproxEqAbs;
const eps_value = std.math.floatEps(f32);

pub fn main() !void {
    // training data
    const ins = [_]f32{ 1, 0, 0.2 };
    const want: f32 = 0.5;

    // initial network
    var weight: f32 = 0.5;
    var bias: f32 = 0.1;
    std.debug.print("STARTING weight={}\tbias={}\n\n", .{ weight, bias });

    for (1..11) |i| {
        std.debug.print("GENERATION={}\n", .{i});
        for (ins) |in| {
            // run
            const z = weightedSum(in, weight, bias);
            const a = normalize(z);
            std.debug.print("gave={}\twant={}\tgot={}\n", .{ in, want, a });

            // train
            const d = dNormalize(z) * 2 * (a - want);
            bias += d;
            weight += in * d;
            std.debug.print("weight={}\tbias={}\n", .{ weight, bias });
        }
        std.debug.print("\n", .{});
    }

    std.debug.print("DONE TRAINING\n", .{});

    for (ins) |in| {
        // run
        std.debug.print("weight={}\tbias={}\n", .{ weight, bias });
        const z = weightedSum(in, weight, bias);
        const a = normalize(z);
        std.debug.print("gave={}\twant={}\tgot={}\n", .{ in, want, a });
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
