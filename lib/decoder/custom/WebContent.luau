--!strict

const Structure = require("../../model/Structure")
const Custom = require("../../model/property/Custom")

type UnknownElement = Structure.UnknownElement
type WebContentAbstractElement = Structure.WebContentAbstractElement
type CustomDecodeFunction = Custom.CustomDecodeFunction

const webcontent: CustomDecodeFunction = function(_element, inst, element_to_inst)
    const element = _element :: WebContentAbstractElement

    if typeof(element.webcontent) ~= "table" then
	    return
	end

	for _, element_child in element.webcontent do
		const inst_child = element_to_inst(element_child :: UnknownElement)

		if inst_child then
			inst_child.Parent = inst
		end
	end
end

return table.freeze({
    webcontent = webcontent,
})
