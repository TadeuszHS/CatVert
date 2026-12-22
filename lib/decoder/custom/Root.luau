--!strict

const Structure = require("../../model/Structure")
const Custom = require("../../model/property/Custom")

type UnknownElement = Structure.UnknownElement
type RootAbstractElement = Structure.RootAbstractElement
type CustomDecodeFunction = Custom.CustomDecodeFunction

const children: CustomDecodeFunction = function(_element, inst, element_to_inst)
    const element = _element :: RootAbstractElement

    if typeof(element.children) ~= "table" then
		return
	end

	for _, element_child in element.children do
		const inst_child = element_to_inst(element_child :: UnknownElement)

		if inst_child then
			inst_child.Parent = inst
		end
	end
end

const attributes: CustomDecodeFunction = function(_element, inst, _)
    const element = _element :: RootAbstractElement

    if typeof(element.attributes) ~= "table" then
		return
	end

    for _, attribute in element.attributes do
		if typeof(attribute) ~= "table" 
		or typeof(attribute.name) ~= "table"
		or typeof(attribute.value) ~= "table"
		or typeof(attribute.name.value) ~= "string"
		or typeof(attribute.value.value) == "table" then
			continue
		end

		inst:SetAttribute(attribute.name.value, attribute.value.value)
	end
end

return table.freeze({
    children = children,
    attributes = attributes,
})
