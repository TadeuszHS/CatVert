--!strict

const HttpService = game:GetService("HttpService")

const TypeEncoder = require("./TypeEncoder") :: Lookup<CatWebTypes, (unknown) -> JSONUnknown>
const Definitions = require("../model/Definitions")
const Structure = require("../model/Structure")
const Types = require("../model/Types")
const Element = require("../model/element/Element")
const Attribute = require("../model/property/Attribute")
const Custom = require("../model/property/Custom")
const Property = require("../model/property/Property")
const Telemetry = require("../telemetry/Telemetry")
const Error = require("../telemetry/enums/Error")
const Warn = require("../telemetry/enums/Warn")
const Info = require("../telemetry/enums/Info")
const State = require("../telemetry/enums/State")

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
	@class Encoder
	@private
]=]
const Encoder = {}

--[=[
	Applies Roblox Instance properties to a CatWeb Instance using an Element definition.

	@within Encoder
	@private
	@param element_def Element
	@param element UnknownElement
	@param inst Instance
	@return UnknownElement
]=]
const function Apply(element_def: Element, element: UnknownElement, inst: Instance): UnknownElement
	for catweb_index, property in element_def.properties do
		const encoded_type = (property :: Property | Attribute).value_type
		const roblox_index: string? = (property :: Property).roblox_index
		local success

		if property.class == "Property" then
			success = pcall(function()
				element[catweb_index] = TypeEncoder[encoded_type]((inst :: any)[roblox_index])
			end)	
		elseif property.class == "Attribute" then
			success = pcall(function()
				const value = TypeEncoder[encoded_type](inst:GetAttribute(catweb_index))
				if value ~= nil then
					element[catweb_index] = value
				end
			end)
		elseif property.class == "Custom" then
			success = pcall(function()
				(property :: Custom).encode(element, inst, Encoder.Element)
			end)
		end

		Telemetry.WarnAssert(success, Warn.PropertyApplicationFailure, roblox_index or catweb_index, property.class, element_def.class)
		Telemetry.InfoAssert(not success, Info.PropertyApplicationSuccess, roblox_index or catweb_index, catweb_index, element_def.class)
	end

	return element
end

--[=[
	Encodes a Roblox Instance to a CatWeb Element.
	Returns nil if the class is not supported.

	@within Encoder
	@param inst Instance
	@return UnknownElement?
]=]
function Encoder.Element(inst: Instance): UnknownElement?
	local class = (inst:GetAttribute("class") or inst.ClassName) :: ElementClassNames 
	const element_def = (Definitions.Element :: Lookup<ElementClassNames, Element>)[class]

	if not element_def then
		return Telemetry.Warn(Warn.UnknownClassType, State.Encode, inst.ClassName)
	end

	const element = {}
	element.class = class
	return Apply(element_def, element :: UnknownElement, inst)
end

--[=[
	Encodes a Roblox Instance to CatWeb WebContent.

	@within Encoder
	@param inst Frame
	@return WebContentAbstractElement
]=]
function Encoder.WebContent(inst: Frame): WebContentAbstractElement
	const element = {}
	--WebContent is not actually an Element, only true for the purposes of this function.
	return Apply(Definitions.Abstract.WebContent :: Element, element, inst)
end

--[=[
	Encodes an array of Roblox Instances into an ElementGroup.

	@within Encoder
	@param instances { Instance }
	@return ElementGroup
]=]
function Encoder.ElementGroup(instances: { Instance }): ElementGroup
	const elements = {}

	for _, inst in instances do
		const element = Encoder.Element(inst)

		if element then
			table.insert(elements, element)
		end
	end

	return elements
end

--[=[
	Encodes a Roblox Instance Frame that represents WebContent or an array of 
	Roblox Instances representing an ElementGroup into CatWeb structured JSON.

	@within Encoder
	@error "Expected to encode Frame as WebContent"
	@error "Expected to encode Frame | { Instance }"
	@error "HttpService failed to encode JSON"
	@param data Frame | { Instance }
	@return string?
]=]
function Encoder.JSONEncode(data: Frame | { Instance }): string?
	local encoded: WebContentAbstractElement | ElementGroup

	if typeof(data) == "Instance" then
		Telemetry.ErrorAssert(data:IsA("Frame"), Error.TypeCastAssertion, State.Encode, "Frame", "WebContent")
		encoded = Encoder.WebContent(data :: Frame)
	elseif typeof(data) == "table" then
		encoded = Encoder.ElementGroup(data)
	else
		Telemetry.Error(Error.TypeAssertion, State.Encode, "Frame | { Instance }")
	end

	const success, result = pcall(function()
		return HttpService:JSONEncode(encoded)
	end)

	Telemetry.ErrorAssert(success, Error.HttpServiceError, State.Encode)

	return result
end

return table.freeze(Encoder)
