--!strict

const HttpService = game:GetService("HttpService")

const TypeDecoder = require("./TypeDecoder") :: Lookup<CatWebTypes, (JSONUnknown) -> unknown>
const Definitions = require("../model/Definitions")
const Defaults = require("../model/Defaults")
const Structure = require("../model/Structure")
const Types = require("../model/Types")
const Element = require("../model/element/Element")
const Property = require("../model/property/Property")
const Attribute = require("../model/property/Attribute")
const Custom = require("../model/property/Custom")
const Telemetry = require("../telemetry/Telemetry")
const Error = require("../telemetry/enums/Error")
const Warn = require("../telemetry/enums/Warn")
const State = require("../telemetry/enums/State")
const Info = require("../telemetry/enums/Info")

type Lookup<K, V> = Types.Lookup<K, V>
type CatWebTypes = Types.CatWebTypes
type JSONUnknown = Structure.JSONUnknown
type JSONTable = Structure.JSONTable
type UnknownElement = Structure.UnknownElement
type WebContentAbstractElement = Structure.WebContentAbstractElement
type ElementGroup = Structure.ElementGroup
type StructureType = Structure.StructureType
type ElementClassNames = Structure.ElementClassNames
type Element = Element.Element
type Property = Property.Property
type Attribute = Attribute.Attribute
type Custom = Custom.Custom

--[=[
	@class Decoder
	@private
]=]
const Decoder = {}

--[=[
	Determines the structure type of a JSONTable, 

	@within Decoder
	@private
	@error "Unable to determine StructureType"
	@param decoded JSONTable
	@return StructureType?
]=]
const function DetermineStructureType(decoded: JSONTable): StructureType?
	if typeof(decoded.webcontent) == "table" then
		return "WebContent"
	elseif typeof(decoded[1]) == "table" then
		return "ElementGroup"
	end

	return Telemetry.Error(Error.UnknownStructureType)
end

--[=[
	Applies CatWeb Element properties to a Roblox Instance using an Element definition.

	@within Decoder
	@private
	@param element_def Element
	@param element UnknownElement
	@param inst Instance
	@return Instance
]=]
const function Apply(element_def: Element, element: UnknownElement, inst: Instance): Instance
	for catweb_index, property in element_def.properties do
		const roblox_index: string? = (property :: Property).roblox_index
		const value_type: CatWebTypes? = (property :: Property | Attribute).value_type
		local success
		
		if element[catweb_index] == nil then
			Telemetry.Info(Info.PropertyApplicationSkip, roblox_index or catweb_index, property.class, "nil", element_def.class)
			continue
		end

		if property.class == "Property" then
			success = pcall(function()
				const decoded = TypeDecoder[value_type :: CatWebTypes](element[catweb_index])
				if decoded ~= nil then
					(inst :: any)[roblox_index] = decoded
				end
			end)
		elseif property.class == "Attribute" then
			success = pcall(function()
				inst:SetAttribute(property.catweb_index, TypeDecoder[value_type :: CatWebTypes](element[catweb_index]))
			end)
		elseif property.class == "Custom" then
			success = pcall(function()
				(property :: Custom).decode(element, inst, Decoder.Element)
			end)
		end

		Telemetry.WarnAssert(success, Warn.PropertyApplicationFailure, roblox_index or catweb_index, property.class, element_def.class)
		Telemetry.InfoAssert(not success, Info.PropertyApplicationSuccess, roblox_index or catweb_index, catweb_index, element_def.class)
	end

	return inst
end

--[=[
	Decodes a CatWeb Element to a Roblox Instance.
	Returns nil if an Element is unsupported.

	@within Decoder
	@param element UnknownElement
	@return Instance?
]=]
function Decoder.Element(element: UnknownElement): Instance?
	const class = TypeDecoder.string(element.class) :: ElementClassNames
	const element_def = (Definitions.Element :: Lookup<ElementClassNames, Element>)[class]

	if not element_def then
		return Telemetry.Warn(Warn.UnknownClassType, State.Decode, tostring(element.class))
	end

	const inst = Defaults.New(class)
	return Apply(element_def, element, inst)
end

--[=[
	Decodes CatWeb WebContent to a Frame.

	@within Decoder
	@param element WebContentAbstractElement
	@return Frame
]=]
function Decoder.WebContent(element: WebContentAbstractElement): Frame
	const inst = Defaults.New("WebContent")
	--WebContent is not actually an Element, only true for the purposes of this function.
	return Apply(Definitions.Abstract.WebContent :: Element, element :: UnknownElement, inst) :: Frame
end

--[=[
	Decodes an ElementGroup to an array of Roblox Instances.

	@within Decoder
	@param elements ElementGroup
	@return { Instance }
]=]
function Decoder.ElementGroup(elements: ElementGroup): { Instance }
	const instances = {}

	for i, element in elements do
		const inst = Decoder.Element(element)

		if inst then
			table.insert(instances, inst)
		end
	end

	return instances
end

--[=[
	Decodes a string containing CatWeb structured JSON into a Frame (WebContent) or array of Instances (Element Group).

	@within Decoder
	@error "HttpService failed to decode JSON, this is likely due to a syntax error"
	@error "Expected to decode table"
	@error "Unable to determine StructureType"
	@param json string
	@return Frame | { Instance }
]=]
function Decoder.JSONDecode(json: string): Frame | { Instance }
	const success, decoded = pcall(function()
		return HttpService:JSONDecode(json) :: JSONUnknown
	end)

	Telemetry.ErrorAssert(success, Error.HttpServiceError, State.Decode)
	Telemetry.ErrorAssert(typeof(decoded) == "table", Error.TypeAssertion, State.Decode, "table")

	const structure_type = DetermineStructureType(decoded :: JSONTable)

	if structure_type == "WebContent" then
		return Decoder.WebContent(decoded :: WebContentAbstractElement)
	end

	return Decoder.ElementGroup(decoded :: ElementGroup)
end

return table.freeze(Decoder)
