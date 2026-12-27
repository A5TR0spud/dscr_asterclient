extends RefCounted
class_name TransmissionParser

var _data: Array
var _error: bool = false
var _error_pos: int = 0
var _error_msg: String
var _pos: int = 0

func _init(data: Array) -> void:
	_data = data

## Return the signal at the current cursor position and advance the cursor forward.
## If parser is already at the end of data, sets the fail flag and returns null.
func advance() -> Variant:
	if _error: return null
	if is_at_end():
		_fail("unexpected EOF")
		return null

	var v = _data[_pos]
	_pos += 1

	return v

## Returns true if the signal at the current position equals the given value.
func check(value: int) -> bool:
	return peek() == value

## Checks that the signal at the current position equals the given value, on success will advance, otherwise sets the fail flag.
func expect(value: int) -> void:
	if _error: return

	var v = peek()
	if v == null:
		_fail("expected %d, got EOF" % value)
		return
	if v != value:
		_fail("expected %d, got %d" % [value, v])
		return

	_pos += 1

func get_error_message() -> String:
	return _error_msg

func has_error() -> bool:
	return _error

#iff is not a typo
## Returns true iff the parser has no error and is not at its end
func can_continue() -> bool:
	return not _error and _pos < _data.size()

func is_at_end() -> bool:
	return _pos >= _data.size()

## Gets the value at the current position without advancing the cursor.
func peek(offset: int = 0):
	var i := _pos + offset
	if i < 0 or i >= _data.size(): return null

	return _data[i]

## Loops through a list of items, calling the given function to parse each item.
## Should be called when cursor is at a group start marker.
## Provided Callable will be provided the parser as its only argument.
func read_group_items(item_parser: Callable, collapse_arrays: bool = false) -> Array:
	var items: Array = []
	expect(SigDB.GROUP_START)
	while can_continue() and not check(SigDB.GROUP_END):
		var tmp = item_parser.call(self)
		if collapse_arrays and tmp is Array:
			items.append_array(tmp)
		else:
			items.append(tmp)
	if not is_at_end():
		expect(SigDB.GROUP_END)
	
	return items

## Peeks a number at the current position + offset and returns its length in signals.
## Uses the same logic as [code]read_number()[/code].
func number_length(offset: int = 0) -> int:
	var idx: int = offset
	if peek(idx) == SigDB.NEGATIVE:
		idx += 1
	while peek(idx) == 0:
		idx += 1
	while not _error and idx < _data.size():
		var i = peek(idx)
		if i == SigDB.DECIMAL:
			idx += 1
			continue
		elif i >= 0:
			idx += 1
		else:
			break

	return idx - offset

func has_number() -> bool:
	var p = peek()
	return p != null and (p >= 0 or p == SigDB.NEGATIVE or p == SigDB.DECIMAL)

## Reads an integer at the current position.
## Failed parses result in an output of 0 and setting the parser to an error state.
## [param base] is an integer by convention, not necessity.
func read_int(allow_negative: bool = true, base: int = 10) -> int:
	var negative := try_consume(SigDB.NEGATIVE)
	if negative and not allow_negative:
		_fail("`read_int` `allow_negative` was false but found a negative")
		return 0
	var digits: PackedInt64Array = []
	while can_continue() and peek() >= 0:
		digits.append(advance())
	if digits.is_empty():
		_fail("`read_int` found no numbers")
		return 0
	var o: int = 0
	for i: int in range(digits.size()):
		var digit: int = digits[digits.size() - 1 - i]
		o += digit * (base ** i)
	if negative:
		o *= -1
	return o

## Reads a floating-point number at the current position.
## Failed parses result in an output of 0 and setting the parser to an error state.
## [param base] is an integer by convention, not necessity.
func read_float(allow_negative: bool = true, base: int = 10) -> float:
	var negative := try_consume(SigDB.NEGATIVE)
	if negative and not allow_negative:
		_fail("`read_float` `allow_negative` was false but found a negative")
		return 0
	var digits: PackedInt64Array = []
	while can_continue() and peek() >= 0:
		digits.append(advance())
	var no_integer: bool = digits.is_empty()
	var o_int: int = 0
	for i: int in range(digits.size()):
		var digit: int = digits[digits.size() - 1 - i]
		o_int += digit * (base ** i)
	if negative:
		o_int *= -1
	
	if not no_integer and not try_consume(SigDB.DECIMAL):
		return o_int
	
	digits.clear()
	while can_continue() and peek() >= 0:
		digits.append(advance())
	if digits.is_empty() and no_integer:
		_fail("`read_float` found no numbers")
		return 0
	var o_float: int = 0
	for i: int in range(digits.size()):
		var digit: int = digits[i]
		o_float += digit * (base ** -(i + 1))
	if negative:
		o_float *= -1
	
	return o_int + o_float

## Reads a floating-point number at the current position.
## Failed parses result in an output of 0.
func read_number() -> float:
	var negative := try_consume(SigDB.NEGATIVE)
	while peek() == 0: skip()

	var val_str: String = ""
	while can_continue():
		var i = peek()
		if i == SigDB.DECIMAL:
			val_str += "."
			skip()
			continue
		elif i >= 0:
			val_str += str(i)
			skip()
		else:
			break

	var value: float = val_str.to_float()

	return -value if negative else value

func restore_state(pos: int, clear_error: bool = false) -> void:
	_pos = mini(pos, _data.size())
	if clear_error: _error = false

func save_state() -> int:
	return _pos

func skip(count: int = 1) -> void:
	_pos = mini(_pos + count, _data.size())

## Advance the cursor to the next occurrence of the given value.
## Returns true if the value was found, false otherwise.
func skip_to(value: int) -> bool:
	if _error or is_at_end(): return false
	if peek() == value: return true

	var loc = _data.find(value, _pos)
	if loc > 0:
		_pos = loc
		return true

	return false

## If the current position contains the given value, advances the cursor and returns true.
## Otherwise, the cursor remains unmoved and returns false.
func try_consume(value: int) -> bool:
	if peek() == value:
		_pos += 1
		return true

	return false

func _fail(message: String) -> void:
	if _error: return

	_error = true
	_error_pos = _pos
	_error_msg = "Parse error at index %d: %s" % [_pos, message]
