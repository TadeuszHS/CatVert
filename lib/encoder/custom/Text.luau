--!strict

const TypeEncoder = require("../TypeEncoder")
const Structure = require("../../model/Structure")
const Custom = require("../../model/property/Custom")

type TextAbstractElement = Structure.TextAbstractElement
type CustomEncodeFunction = Custom.CustomEncodeFunction

const font: CustomEncodeFunction = function(_element, _inst, _)
    const element = _element :: TextAbstractElement
    const inst = _inst :: TextLabel
    const enum_font = inst.Font

	if enum_font ~= Enum.Font.Unknown then
		element.font = TypeEncoder.Font(enum_font)
	else
		const t = inst.FontFace.Family:split("/")
		const id = t[#t]:split(".")[1]
		element.font = TypeEncoder.string(id)
	end
end

const font_style: CustomEncodeFunction = function(_element, _inst, _)
    const element = _element :: TextAbstractElement
    const inst = _inst :: TextLabel
	element.font_style = TypeEncoder.FontStyle(inst.FontFace.Style)
end

const font_weight: CustomEncodeFunction = function(_element, _inst, _)
    const element = _element :: TextAbstractElement
    const inst = _inst :: TextLabel
	element.font_weight = TypeEncoder.FontWeight(inst.FontFace.Weight)
end

const font_size: CustomEncodeFunction = function(_element, _inst, _)
    const element = _element :: TextAbstractElement
    const inst = _inst :: TextLabel
    if inst.TextScaled then
		element.font_size = TypeEncoder.string("scaled")
	else
	    element.font_size = TypeEncoder.number(inst.TextSize)
	end
end

return table.freeze({
    font = font,
    font_style = font_style,
    font_weight = font_weight,
    font_size = font_size,
})
