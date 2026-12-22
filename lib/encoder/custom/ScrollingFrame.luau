--!strict

const TypeEncoder = require("../TypeEncoder")
const Structure = require("../../model/Structure")
const Custom = require("../../model/property/Custom")

type ScrollingFrameElement = Structure.ScrollingFrameElement
type CustomEncodeFunction = Custom.CustomEncodeFunction

const canvassize: CustomEncodeFunction = function(_element, _inst, _)
    const element = _element :: ScrollingFrameElement
    const inst = _inst :: ScrollingFrame
    const auto_size = TypeEncoder.AutomaticSize(inst.AutomaticCanvasSize)

	element.canvassize = auto_size or TypeEncoder.UDim2(inst.CanvasSize)
end

const scrollbar_bottom_image_id: CustomEncodeFunction = function(_element, inst, _)
    const element = _element :: ScrollingFrameElement
	element.scrollbar_bottom_image_id = TypeEncoder.number(inst:GetAttribute("scrollbar_bottom_image_id"))
end

const scrollbar_mid_image_id: CustomEncodeFunction = function(_element, inst, _)
    const element = _element :: ScrollingFrameElement
    element.scrollbar_mid_image_id = TypeEncoder.number(inst:GetAttribute("scrollbar_mid_image_id"))
end

const scrollbar_top_image_id: CustomEncodeFunction = function(_element, inst, _)
    const element = _element :: ScrollingFrameElement
	element.scrollbar_top_image_id = TypeEncoder.number(inst:GetAttribute("scrollbar_top_image_id"))
end

return table.freeze({
    canvassize = canvassize,
    scrollbar_bottom_image_id = scrollbar_bottom_image_id,
    scrollbar_mid_image_id = scrollbar_mid_image_id,
    scrollbar_top_image_id = scrollbar_top_image_id,
})
