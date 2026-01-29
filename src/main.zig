const std = @import("std");
const nn = @import("nn");

const expect = std.testing.expect;
const expectEqual = std.testing.expectEqual;
const expectApproxEqAbs = std.testing.expectApproxEqAbs;
const eps_value = std.math.floatEps(f32);

pub fn main() !void {
    // training data
    const in: f32 = 1;
    const want: f32 = 1;

    // initial network
    var weight: f32 = 0.5;
    var bias: f32 = 0.1;

    // 1st run
    std.debug.print("w={}\tb={}\n", .{ weight, bias });
    var z = weightedSum(in, weight, bias);
    var a = normalize(z);
    std.debug.print("want={},got={}\n", .{ want, a });

    // 1st train
    var d = dNormalize(z) * 2 * (a - want);
    bias += d;
    weight += in * d;

    // 2nd run
    std.debug.print("w={}\tb={}\n", .{ weight, bias });
    z = weightedSum(in, weight, bias);
    a = normalize(z);
    std.debug.print("want={},got={}\n", .{ want, a });

    // 2nd train
    d = dNormalize(z) * 2 * (a - want);
    bias += d;
    weight += in * d;

    // 3rd run
    std.debug.print("w={}\tb={}\n", .{ weight, bias });
    z = weightedSum(in, weight, bias);
    a = normalize(z);
    std.debug.print("want={},got={}\n", .{ want, a });
}

fn normalize(pre: f32) f32 {
    if (pre >= 0) {
        return 1 / (1 + @exp(-pre));
    } else {
        // helps to avoid overflow
        const exp = @exp(pre);
        return exp / (1 + exp);
    }
}

fn weightedSum(act_prev: f32, weight: f32, bias: f32) f32 {
    return act_prev * weight + bias;
}

inline fn dNormalize(pre: f32) f32 {
    // -e^x/(e^x - 1)^2
    const etox = std.math.exp(pre);
    const denom = std.math.pow(f32, etox - 1, 2);
    return -(etox / denom);
}
