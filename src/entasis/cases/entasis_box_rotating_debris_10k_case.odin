package cases

import "core:crypto/sha2"
import "core:encoding/endian"
import "core:math"
import "polygon:common"
import entasis "entasis:entasis"

// Each stable slot has its own sample. Warmup and measurement can build in any order.
debris_motion :: proc(index: u32) -> (common.Quaternion, entasis.Body_Velocity)
{
	input: [8]u8
	endian.put_u32(input[:4], .Little, 304799)
	endian.put_u32(input[4:], .Little, index)
	ctx: sha2.Context_512
	digest: [sha2.DIGEST_SIZE_512]u8
	sha2.init_512(&ctx)
	sha2.update(&ctx, input[:])
	sha2.final(&ctx, digest[:])

	// Signed little-endian words map to [-1, 1). Normalize in f64 before rounding to f32.
	v: [11]f64
	for i in 0..<len(v)
	{
		word, _ := endian.get_i32(digest[4 * i:], .Little)
		v[i] = f64(word) / 2147483648.0
	}
	length := math.sqrt(v[0] * v[0] + v[1] * v[1] + v[2] * v[2] + v[3] * v[3])
	rotation := common.Quaternion{f32(v[0] / length), f32(v[1] / length), f32(v[2] / length), f32(v[3] / length)}
	axis_length := math.sqrt(v[4] * v[4] + v[5] * v[5] + v[6] * v[6])
	speed := 5 + 3 * v[10]
	velocity := entasis.Body_Velocity{
		linear = {f32(6 * v[7]), f32(2 * v[8]), f32(6 * v[9])},
		angular = {f32(v[4] * speed / axis_length), f32(v[5] * speed / axis_length), f32(v[6] * speed / axis_length)},
	}
	return rotation, velocity
}
