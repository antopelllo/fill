class_name PinService
extends RefCounted

const PIN_HASH_VERSION := 2
const PIN_ITERATIONS := 50000
const PIN_SALT_BYTES := 16


static func make_record(pin: String, iterations: int = PIN_ITERATIONS, version: int = PIN_HASH_VERSION) -> Dictionary:
	var salt := Crypto.new().generate_random_bytes(PIN_SALT_BYTES)
	var digest := pbkdf2_sha256(pin, salt, iterations)
	return {
		"pin_salt": Marshalls.raw_to_base64(salt),
		"pin_hash": Marshalls.raw_to_base64(digest),
		"pin_iterations": iterations,
		"pin_version": version
	}


static func pbkdf2_sha256(password: String, salt: PackedByteArray, iterations: int) -> PackedByteArray:
	var crypto := Crypto.new()
	var key := password.to_utf8_buffer()
	var block_salt := salt.duplicate()
	block_salt.append_array(PackedByteArray([0, 0, 0, 1]))
	var u := crypto.hmac_digest(HashingContext.HASH_SHA256, key, block_salt)
	var result := u.duplicate()
	for i in range(1, iterations):
		u = crypto.hmac_digest(HashingContext.HASH_SHA256, key, u)
		for j in result.size():
			result[j] = result[j] ^ u[j]
	return result


static func constant_time_compare_bytes(a: PackedByteArray, b: PackedByteArray) -> bool:
	if a.size() != b.size():
		return false
	var diff := 0
	for i in a.size():
		diff |= int(a[i]) ^ int(b[i])
	return diff == 0


static func constant_time_compare_str(a: String, b: String) -> bool:
	return constant_time_compare_bytes(a.to_utf8_buffer(), b.to_utf8_buffer())


static func verify_hash(pin: String, parent: Dictionary, default_iterations: int = PIN_ITERATIONS) -> bool:
	var salt := Marshalls.base64_to_raw(str(parent.get("pin_salt", "")))
	var expected := Marshalls.base64_to_raw(str(parent.get("pin_hash", "")))
	if salt.is_empty() or expected.is_empty():
		return false
	var iterations := maxi(1, int(parent.get("pin_iterations", default_iterations)))
	var actual := pbkdf2_sha256(pin, salt, iterations)
	return constant_time_compare_bytes(expected, actual)
