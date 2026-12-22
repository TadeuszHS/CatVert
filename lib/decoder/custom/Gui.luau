--!strict

const TypeDecoder = require("../TypeDecoder")
const Structure = require("../../model/Structure")
const Custom = require("../../model/property/Custom")

type UnknownElement = Structure.UnknownElement
type GuiAbstractElement = Structure.GuiAbstractElement
type CustomDecodeFunction = Custom.CustomDecodeFunction

const size: CustomDecodeFunction = function(_element, _inst, _)
    const element = _element :: GuiAbstractElement
    const inst = _inst :: GuiObject
    const auto_size = TypeDecoder.AutomaticSize(element.size)

    if auto_size then
		inst.AutomaticSize = auto_size

		if auto_size == Enum.AutomaticSize.XY then
			inst.Size = UDim2.fromScale(0, 0)
		elseif auto_size == Enum.AutomaticSize.X then
			inst.Size = UDim2.new(UDim.new(0, 0), inst.Size.Y)
	    elseif auto_size == Enum.AutomaticSize.Y then
			inst.Size = UDim2.new(inst.Size.X, UDim.new(0, 0))
		end
	else
		inst.Size = TypeDecoder.UDim2(element.size)
	end
end

const width: CustomDecodeFunction = function(_element, _inst, _)
    const element = _element :: GuiAbstractElement
    const inst = _inst :: GuiObject

    if TypeDecoder.AutomaticSize(element.size) == Enum.AutomaticSize.Y then
		inst.Size = UDim2.new(TypeDecoder.UDim(element.width), UDim.new(0, 0))
	end
end

const height: CustomDecodeFunction = function(_element, _inst, _)
    const element = _element :: GuiAbstractElement
    const inst = _inst :: GuiObject

    if TypeDecoder.AutomaticSize(element.size) == Enum.AutomaticSize.X then
		inst.Size = UDim2.new(UDim.new(0, 0), TypeDecoder.UDim(element.height))
	end
end

return table.freeze({
    size = size,
    width = width,
    height = height,
})
