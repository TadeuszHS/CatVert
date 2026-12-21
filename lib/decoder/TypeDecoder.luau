--!strict

const HttpService = game:GetService("HttpService")
const InsertService = game:GetService("InsertService")
const Logger = require("../util/Logger")
const Types = require("../model/Types")
const Structure = require("../model/Structure")
const EnumMap = require("../model/EnumMap")

type JSONUnknown = Structure.JSONUnknown
type JSONTable = Structure.JSONTable
type CatWebTypes = Types.CatWebTypes
type CatWebEnums = Types.CatWebEnums

--[=[
	@class TypeDecoder
	@private
]=]
const TypeDecoder = {}

--[=[
	Checks if the keypoint array is valid for being an argument of a sequence.

	Keypoints are only valid if they:
		* Have a minimum of two keypoints.
		* Have a maximum of twenty keypoints.
		* Have keypoints with 0 and 1 for time.
		* Keypoints in the array are ordered in non-descending time value order.
	
	@within TypeDecoder
	@private
	@param t { ColorSequenceKeypoint} | { NumberSequenceKeypoint }
	@return boolean
]=]
const function IsValidKeypointArray(t: { ColorSequenceKeypoint } | { NumberSequenceKeypoint }): boolean
	const size = #t

	if size < 2 or size > 21 then
		return false
	end

	if t[1].Time ~= 0 or t[size].Time ~= 1 then
		return false
	end

	for i = 2, size do
		if t[i].Time < t[i - 1].Time then
			return false
		end
	end

	return true
end

--[=[
	Decodes a JSON-encoded sequence to a two-dimensional array of strings.
	If decoding fails or the structure is incorrect, it will return nil.

	The returned value typically represents:
	```
	{
		{
			[1]: Time,
			[2]: Value,
		}
	}
	```
	@within TypeDecoder
	@private
	@param j JSONUnknown
	@return { { string } }?
]=]
const function SequenceJSON(j: JSONUnknown): { { string } }?
	const success, decoded: { { string } } = pcall(function()
		return HttpService:JSONDecode(j :: string)
	end)

	if not success or typeof(decoded) ~= "table" then
		return Logger.Event("Warn", "Expected to decode JSONTable from string")
	end

	for i, keypoint in decoded do
		if typeof(i) ~= "number" then
			return Logger.Event("Warn", "Expected indexer of sequence to be number")
		elseif typeof(keypoint) ~= "table" then
			return Logger.Event("Warn", "Expected value of sequence to be table")
		end

		for k, x in keypoint do
			if typeof(k) ~= "number" then
				return Logger.Event("Warn", "Expected indexer of keypoint to be number")
			elseif typeof(x) ~= "string" and typeof(x) ~= "number" then
				return Logger.Event("Warn", "Expected indexer of keypoint to be string or number")
			end
		end
	end

	return decoded
end

--[=[
	Decodes a JSON-encoded sequence into a typed sequence value.

	Parses each keypoint's value and time, validates the resulting array,
	and constructs the final sequence. If any keypoint is invalid or the
	array fails validation, it will return nil.

	@within TypeDecoder
	@private
	@param v JSONUnknown
	@param parse (string) -> T?
	@param new_keypoint (time: number, value: T) -> K
	@param new_sequence ({ K }) -> S
	@return S?
]=]
const function DecodeSequence<T, K, S>(
	v: JSONUnknown,
	decode: (string) -> T,
	new_keypoint: (time: number, value: T, ...any) -> K,
	new_sequence: ({ K }) -> S
): S?
	const decoded = SequenceJSON(v)
	if not decoded then
		return nil
	end

	const points = {}
	for i, point in decoded do
		const time = tonumber(point[1])
		const value = decode(point[2])
		if not value or not time then
			return nil
		end
		points[i] = new_keypoint(time, value :: T)
	end

	if IsValidKeypointArray(points) then
		return new_sequence(points)
	end
	return nil
end

--[=[
	Converts numbers separated by commas into a tuple of numbers.
	If tonumber fails on a value, that value will be nil.

	@within TypeDecoder
	@private
	@param t JSONUnknown
	@return (...number?)
]=]
const function NumberTuple(t: JSONUnknown): ...number?
	if typeof(t) ~= "string" then
		return Logger.Event("Warn", "Expected to decode Tuple<Number> from string")
	end

	const values = t:split(",")
	const result: { number? } = {}
	for i, v in values do
		result[i] = tonumber(v)
	end
	return table.unpack(result)
end

--[=[
	Returns the EnumItem of the same name from the given Enum.
	If no match is found, it will return nil.

	@within TypeDecoder
	@private
	@param item_name string
	@param of Enum
	@return EnumItem?
]=]
const function EnumItem(item_name: JSONUnknown?, of: Enum): EnumItem?
	if typeof(item_name) ~= "string" then
		return Logger.Event("Warn", "Expected to decode EnumItem from string")
	end

	if item_name:find(".") then
		const t = item_name:split(".")
		item_name = t[#t]
	end

	for _, v in of:GetEnumItems() do
		if v.Name == item_name then
			return v
		end
	end

	return Logger.Event("Warn", "Unable to find EnumItem from string")
end

--[=[
	Decodes a boolean from a JSONUnknown value.
	Returns true or false if represented as a string, otherwise nil.

	@within TypeDecoder
	@param v JSONUnknown
	@return boolean
]=]
function TypeDecoder.boolean(v: JSONUnknown): boolean?
	Logger.WithStatus("Decoding").WithProcess("TypeConversion").WithArgs(v)

	if typeof(v) ~= "string" then
		return Logger.Event("Warn", "Expected to decode boolean from string")
	elseif v == "true" then
		return true
	elseif v == "false" then
		return false
	end

	return Logger.Event("Warn", 'Expected value to be either "true" or "false"')
end

--[=[
	Decodes a number from a JSONUnknown value.
	If the value cannot be converted, it will return nil.

	@within TypeDecoder
	@param v JSONUnknown
	@return number?
]=]
function TypeDecoder.number(v: JSONUnknown): number?
	Logger.WithStatus("Decoding").WithProcess("TypeConversion").WithArgs(v)

	if typeof(v) ~= "string" then
		return Logger.Event("Warn", "Expected to decode number from string")
	end

	return tonumber(v)
end

--[=[
	Decodes a string from a JSONUnknown value via tostring.

	@within TypeDecoder
	@param v JSONUnknown
	@return string
]=]
function TypeDecoder.string(v: JSONUnknown): string?
	Logger.WithStatus("Decoding").WithProcess("TypeConversion").WithArgs(v)

	if typeof(v) ~= "string" then
		return Logger.Event("Warn", "Expected to decode string from string")
	end

	return tostring(v)
end

--[=[
	Decodes a table from a JSONUnknown value.
	If the value is not a table, it will return nil.

	@within TypeDecoder
	@param v JSONUnknown
	@return JSONTable?
]=]
function TypeDecoder.table(v: JSONUnknown): JSONTable?
	Logger.WithStatus("Decoding").WithProcess("TypeConversion").WithArgs(v)

	if typeof(v) ~= "table" then
		return Logger.Event("Warn", "Expected to decode table from table")
	end

	return v
end

--[=[
	Decodes and retrieves rbxassetid from a JSONUnknown value interpreted as a decal id.
	If the value is not a decal id or the rbxassetid cannot be retrieved, it will return nil.

	@within TypeDecoder
	@param v JSONUnknown
	@return string
]=]
function TypeDecoder.AssetId(v: JSONUnknown): string?
	Logger.WithStatus("Decoding").WithProcess("TypeConversion").WithArgs(v)

	const id = tonumber(v)
	if typeof(v) ~= "string" or typeof(id) ~= "number" then
		return Logger.Event("Warn", "Expected to decode AssetId from string representing number")
	end

	const success, result = pcall(InsertService.LoadAsset, InsertService, id)

	if not success then
		return Logger.Event("Warn", "Unable to Load Asset to decode AssetId")
	end
	const decal = result:FindFirstChild("Decal")
	if not decal then
		return Logger.Event("Warn", "Expected to Load Decal Asset to decode AssetId")
	end

	return (decal :: Decal).ColorMapContent.Uri
end

--[=[
	Decodes a Color3 from a hex string.
	If the value is not a valid hex color, it will return nil.

	@within TypeDecoder
	@param v JSONUnknown
	@return Color3?
]=]
function TypeDecoder.Color3(v: JSONUnknown): Color3?
	Logger.WithStatus("Decoding").WithProcess("TypeConversion").WithArgs(v)

	if typeof(v) ~= "string" then
		return Logger.Event("Warn", "Expected to decode Color3 from string")
	end

	const result = select(2, pcall(Color3.fromHex, v :: string))

	if not result then
		Logger.Event("Warn", "Unable to decode to Color3")
	end

	return result
end

--[=[
	Decodes a Vector2 from a comma-separated string of numbers.

	@within TypeDecoder
	@param v JSONUnknown
	@return Vector2
]=]
function TypeDecoder.Vector2(v: JSONUnknown): Vector2
	Logger.WithStatus("Decoding").WithProcess("TypeConversion").WithArgs(v)

	const x, y = NumberTuple(v)

	return Vector2.new(x, y)
end

--[=[
	Decodes a UDim from a comma-separated string of numbers.

	@within TypeDecoder
	@param v JSONUnknown
	@return UDim
]=]
function TypeDecoder.UDim(v: JSONUnknown): UDim
	Logger.WithStatus("Decoding").WithProcess("TypeConversion").WithArgs(v)

	const scale, offset = NumberTuple(v)

	return UDim.new(scale, offset)
end

--[=[
	Decodes a UDim2 from a string matching the pattern `{x, y}, {x, y}`.

	@within TypeDecoder
	@param v JSONUnknown
	@return UDim2
]=]
function TypeDecoder.UDim2(v: JSONUnknown): UDim2
	Logger.WithStatus("Decoding").WithProcess("TypeConversion").WithArgs(v)

	if typeof(v) ~= "string" then
		Logger.Event("Warn", "Expected to decode UDim2 from string")
		return UDim2.new()
	end

	const values = { v:match("{?%s*(-?[%d%.]+)%s*,%s*(-?[%d%.]+)%s*}?%s*,%s*{?%s*(-?[%d%.]+)%s*,%s*(-?[%d%.]+)%s*}?") }
	const result: { number } = {}
	for i, value in values do
		result[i] = TypeDecoder.number(value) or 0
	end

	const x_scale, x_offset, y_scale, y_offset = table.unpack(result)
	return UDim2.new(x_scale, x_offset, y_scale, y_offset)
end

--[=[
	Decodes a Rect from a comma-separated string of numbers.

	@within TypeDecoder
	@param v JSONUnknown
	@return Rect
]=]
function TypeDecoder.Rect(v: JSONUnknown): Rect
	Logger.WithStatus("Decoding").WithProcess("TypeConversion").WithArgs(v)

	const minX, minY, maxX, maxY = NumberTuple(v)

	return Rect.new(minX :: number, minY :: number, maxX :: number, maxY :: number)
end

--[=[
	Decodes a ColorSequence from a JSON-encoded keypoint array.
	If the value is invalid or keypoints fail validation, it will return nil.

	@within TypeDecoder
	@param v JSONUnknown
	@return ColorSequence?
]=]
function TypeDecoder.ColorSequence(v: JSONUnknown): ColorSequence?
	Logger.WithStatus("Decoding").WithProcess("TypeConversion").WithArgs(v)

	return DecodeSequence(v, TypeDecoder.Color3 :: (string) -> Color3, ColorSequenceKeypoint.new, ColorSequence.new)
end

--[=[
	Decodes a NumberSequence from a JSON-encoded keypoint array.
	If the value is invalid or keypoints fail validation, it will return nil.

	@within TypeDecoder
	@param v JSONUnknown
	@return NumberSequence?
]=]
function TypeDecoder.NumberSequence(v: JSONUnknown): NumberSequence?
	Logger.WithStatus("Decoding").WithProcess("TypeConversion").WithArgs(v)

	return DecodeSequence(v, tonumber :: (string) -> number, NumberSequenceKeypoint.new, NumberSequence.new)
end

--[=[
	Decodes Enum.AutomaticSize from a JSON-encoded string.
	If the value is invalid, it will return nil.
	Enum.AutomaticSize.None has no representation in the encoded format, and is what nil can be inferred as.

	@within TypeDecoder
	@param v JSONUnknown
	@return Enum.AutomaticSize?
]=]
function TypeDecoder.AutomaticSize(v: JSONUnknown): Enum.AutomaticSize?
	Logger.WithStatus("Decoding").WithProcess("TypeConversion").WithArgs(v)

	const decoded_size = TypeDecoder.string(v)

	if decoded_size == "auto" then
		return Enum.AutomaticSize.XY
	elseif decoded_size == "auto_x" then
		return Enum.AutomaticSize.X
	elseif decoded_size == "auto_y" then
		return Enum.AutomaticSize.Y
	end

	return nil
end

for name, enum in EnumMap :: { [CatWebEnums]: Enum } do
	--[=[
		Generated decoder for a given Enum.
		Decodes a string to an EnumItem.
		Returns nil if there is no match.

		@within TypeDecoder
		@param JSONUnknown?
		@return EnumItem?
	]=]
	TypeDecoder[name] = function(v: JSONUnknown?): EnumItem?
		Logger.WithStatus("Decoding").WithProcess("TypeConversion").WithArgs(v, name, enum)

		return EnumItem(v, enum)
	end
end

return table.freeze(TypeDecoder :: typeof(TypeDecoder))
