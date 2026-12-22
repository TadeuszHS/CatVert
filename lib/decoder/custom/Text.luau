--!strict

const TypeDecoder = require("../TypeDecoder")
const Structure = require("../../model/Structure")
const Custom = require("../../model/property/Custom")

type UnknownElement = Structure.UnknownElement
type TextAbstractElement = Structure.TextAbstractElement
type CustomDecodeFunction = Custom.CustomDecodeFunction

const font: CustomDecodeFunction = function(_element, _inst, _)
    const element = _element :: TextAbstractElement
    const inst = _inst :: TextLabel
    const id = tonumber(element.font) and TypeDecoder.number(element.font) or nil
	local prev_weight = inst.FontFace.Weight
	local prev_style = inst.FontFace.Style

	if id then
		inst.FontFace = Font.fromId(id, prev_weight, prev_style)
	else
		const enum_font = Font.fromEnum(TypeDecoder.Font(element.font) :: Enum.Font)

		if enum_font.Weight ~= Enum.FontWeight.Regular then
			prev_weight = enum_font.Weight
		elseif enum_font.Style ~= Enum.FontStyle.Normal then
			prev_style = enum_font.Style
		end

		inst.FontFace = Font.new(enum_font.Family, prev_weight, prev_style)
	end
end

const font_style: CustomDecodeFunction = function(_element, _inst, _)
    const element = _element :: TextAbstractElement
    const inst = _inst :: TextLabel

    inst.FontFace =
        Font.new(inst.FontFace.Family, inst.FontFace.Weight, TypeDecoder.FontStyle(element.font_style) :: Enum.FontStyle?)
end

const font_weight: CustomDecodeFunction = function(_element, _inst, _)
    const element = _element :: TextAbstractElement
    const inst = _inst :: TextLabel

    inst.FontFace =
        Font.new(inst.FontFace.Family, TypeDecoder.FontWeight(element.font_weight) :: Enum.FontWeight?, inst.FontFace.Style)
end

const font_size: CustomDecodeFunction = function(_element, _inst, _)
    const element = _element :: TextAbstractElement
    const inst = _inst :: TextLabel

    if TypeDecoder.string(element.font_size) == "scaled" then
		inst.TextScaled = true
	else
		inst.TextScaled = false
	    inst.TextSize = TypeDecoder.number(element.font_size) or inst.TextSize
	end
end

return table.freeze({
    font = font,
    font_style = font_style,
    font_weight = font_weight,
    font_size = font_size,
})
