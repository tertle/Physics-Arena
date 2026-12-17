package cases

import "core:crypto/sha2"
import "core:testing"
import "polygon:common"

// Pin the full motion stream so ports can check their input independently of solver output.
@(test)
debris_revision_3 :: proc(t: ^testing.T)
{
	ctx: sha2.Context_256
	sha2.init_256(&ctx)
	for index: u32 = 0; index < 10000; index += 1
	{
		rotation, velocity := debris_motion(index)
		row: [40]u8
		writer := common.Writer{bytes = row[:]}
		common.write_f32(&writer, rotation.x)
		common.write_f32(&writer, rotation.y)
		common.write_f32(&writer, rotation.z)
		common.write_f32(&writer, rotation.w)
		common.write_vector(&writer, velocity.linear)
		common.write_vector(&writer, velocity.angular)
		sha2.update(&ctx, row[:])
	}
	expected := [sha2.DIGEST_SIZE_256]u8{
		0x14, 0x5e, 0xf2, 0xc4, 0x4b, 0xa9, 0xc8, 0xb5,
		0xa1, 0x50, 0x02, 0x37, 0x65, 0xa2, 0xf0, 0x06,
		0x9a, 0x5f, 0x1d, 0x1d, 0xd3, 0x70, 0x50, 0x22,
		0x8c, 0xac, 0x3b, 0x10, 0x34, 0xbf, 0x89, 0x37,
	}
	actual: [sha2.DIGEST_SIZE_256]u8
	sha2.final(&ctx, actual[:])
	testing.expect_value(t, actual, expected)
}
