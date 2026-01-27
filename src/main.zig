const std = @import("std");
const nn = @import("nn");
const expect = std.testing.expect;
const expectEqual = std.testing.expectEqual;
const expectApproxEqAbs = std.testing.expectApproxEqAbs;
const eps_value = std.math.floatEps(f32);

const neurons_count: u32 = 2;
const Matrix = [neurons_count]f32;

pub fn main() !void {
    const pre = pre_activation(.{ 0.3, 0.4 }, .{ 0.2, -0.4 }, 0.0);
    std.debug.print("pre_activation: {}\n", .{pre});
    std.debug.print("activation: {}\n", .{activation(pre)});
}

fn activation(pre: f32) f32 {
    if (pre >= 0) {
        return 1 / (1 + @exp(-pre));
    } else {
        // helps to avoid overflow
        const exp = @exp(pre);
        return exp / (1 + exp);
    }
}

test "activation" {
    try expectApproxEqAbs(0.5, activation(-0.0001), 1e-3);
    try expectApproxEqAbs(0, activation(-1000), 1e-3);
    try expectApproxEqAbs(1, activation(1000), 1e-3);
}

fn pre_activation(inputs: Matrix, weights: Matrix, bias: f32) f32 {
    var sum: f32 = 0;
    for (0..neurons_count) |i| {
        sum += inputs[i] * weights[i];
    }
    return sum + bias;
}

test "pre activation" {
    const result = pre_activation(.{ 0.3, 0.4 }, .{ 0.2, -0.1 }, 0.5);
    try expectApproxEqAbs(0.52, result, eps_value);
}
