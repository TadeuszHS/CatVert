--!strict

const Definitions = require("./Definitions")
const Structure = require("./Structure")
const Types = require("./Types")
const Element = require("./element/Element")
const Telemetry = require("../telemetry/Telemetry")
const Error = require("../telemetry/enums/Error")

type Lookup<K, V> = Types.Lookup<K, V>
type ElementClassNames = Structure.ElementClassNames
type Element = Element.Element

export type DefaultClassNames = ElementClassNames | "WebContent"

--[=[
	@class Defaults
	@private
]=]
const Defaults = {}

--[=[
	Builds a default Roblox Instance to clone from.

	@within Defaults
	@private
	@param roblox_class string
	@param default_props { [string]: unknown }
	@param default_attr { [string]: unknown }
	@return Instance
]=]
const function Build(
	roblox_class: string,
	default_props: { [string]: unknown },
	default_attr: { [string]: unknown }
): Instance
	const success, inst = pcall(function()
		const inst = Instance.new(roblox_class)

		for roblox_index, value in default_props do
			(inst :: any)[roblox_index] = value
		end

		for catweb_index, value in default_attr do
			inst:SetAttribute(catweb_index, value)
		end

		return inst
	end)

	if not success then
		Telemetry.Error(Error.BuildDefaultsError)
	end

	return inst
end

--[=[
	Map of Roblox Instances to clone from.

	@within Defaults
	@private
	@readonly
	@prop defaults { [DefaultClassNames]: Instance }
]=]
const defaults: { [DefaultClassNames]: Instance } = {
	WebContent = Build(
		"Frame",
		Definitions.Abstract.WebContent.default_props,
		Definitions.Abstract.WebContent.default_attr
	),
}

for class, element_def in Definitions.Element :: Lookup<ElementClassNames, Element> do
	defaults[class] = Build(element_def.roblox_class, element_def.default_props, element_def.default_attr)
end

table.freeze(defaults)

--[=[
	Returns a Roblox Instance clone of the given class name with specified default properties and attributes.

	@within Defaults
	@param class DefaultClassNames
	@return Instance
]=]
function Defaults.New(class: DefaultClassNames): Instance
	const default_instance = defaults[class]

	return default_instance:Clone()
end

return table.freeze(Defaults)
