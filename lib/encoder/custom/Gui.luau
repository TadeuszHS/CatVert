--!strict

const TypeEncoder = require("../TypeEncoder")
const Structure = require("../../model/Structure")
const Custom = require("../../model/property/Custom")

type GuiAbstractElement = Structure.GuiAbstractElement
type CustomEncodeFunction = Custom.CustomEncodeFunction

const size: CustomEncodeFunction = function(_element, _inst, _)
    const element = _element :: GuiAbstractElement
    const inst = _inst :: GuiObject
    const auto_size = TypeEncoder.AutomaticSize(inst.AutomaticSize)

	element.size = auto_size or TypeEncoder.UDim2(inst.Size)
end

const height: CustomEncodeFunction = function(_element, _inst, _)
    const element = _element :: GuiAbstractElement
    const inst = _inst :: GuiObject

    if inst.AutomaticSize == Enum.AutomaticSize.X then
	    element.height = TypeEncoder.UDim(inst.Size.Y)
	end
end

const width: CustomEncodeFunction = function(_element, _inst, _)
    const element = _element :: GuiAbstractElement
    const inst = _inst :: GuiObject

    if inst.AutomaticSize == Enum.AutomaticSize.Y then
		element.width = TypeEncoder.UDim(inst.Size.X)
	end
end

return table.freeze({
    size = size,
    height = height,
    width = width,
})
