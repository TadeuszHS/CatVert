--!strict

const Structure = require("../../model/Structure")
const Element = require("../../model/element/Element")
const Custom = require("../../model/property/Custom")

type Element = Element.Element
type Attribute = Structure.Attribute
type JSONUnknown = Structure.JSONUnknown
type ElementClassNames = Structure.ElementClassNames
type UnknownElement = Structure.UnknownElement
type RootAbstractElement = Structure.RootAbstractElement
type CustomEncodeFunction = Custom.CustomEncodeFunction

const children: CustomEncodeFunction = function(_element, inst, inst_to_element)
    const element = _element :: RootAbstractElement
    element.children = {}
	for _, inst_child in inst:GetChildren() do
	    table.insert(element.children :: { UnknownElement }, inst_to_element(inst_child) :: UnknownElement)
	end
end

const attributes: CustomEncodeFunction = function(_element, inst, _)
    const element = _element :: RootAbstractElement
    const attributes = inst:GetAttributes()
	const element_class: ElementClassNames = (attributes.class or element.class) :: ElementClassNames
	const element_def = (require("../../model/Data").Element[element_class]) :: Element

	const element_attributes: { Attribute } = {}

	for name, value in attributes do
		if element_def.properties[name] then
			continue
		end

		const attribute: Attribute  = {
			name = {
			    value = name,
			},
			value = {
			    value = tostring(value)
		    }
		}

		table.insert(element_attributes, attribute)
	end

	element.attributes = element_attributes :: JSONUnknown
end

return table.freeze({
    children = children,
    attributes = attributes,
})
