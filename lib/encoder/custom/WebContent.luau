--!strict

const Structure = require("../../model/Structure")
const Custom = require("../../model/property/Custom")

type UnknownElement = Structure.UnknownElement
type WebContentAbstractElement = Structure.WebContentAbstractElement
type CustomEncodeFunction = Custom.CustomEncodeFunction

const webcontent: CustomEncodeFunction = function(_element, inst, inst_to_element)
    const element = _element :: WebContentAbstractElement
    element.webcontent = {}
	for _, inst_child in inst:GetChildren() do
		table.insert(element.webcontent :: { UnknownElement }, inst_to_element(inst_child) :: UnknownElement)
	end
end

return table.freeze({
    webcontent = webcontent,
})
