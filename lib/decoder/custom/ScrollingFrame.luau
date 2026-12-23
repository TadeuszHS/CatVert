--!strict

const TypeDecoder = require("../TypeDecoder")
const Structure = require("../../model/Structure")
const Custom = require("../../model/property/Custom")

type UnknownElement = Structure.UnknownElement
type CustomDecodeFunction = Custom.CustomDecodeFunction

--[=[
    Attempts to decode an AssetId and stores the original id as an attribute.

    @private
    @param 
    @param element UnknownElement
    @param inst Instance
    @param catweb_index string
    @param roblox_index string
]=]
const function DecalIdToProperty(element: UnknownElement, inst: Instance, catweb_index: string, roblox_index: string): ()
	const asset_id = TypeDecoder.AssetId(element[catweb_index])

    if asset_id == nil then
        return
    end

    (inst :: any)[roblox_index] = asset_id
	inst:SetAttribute(catweb_index, TypeDecoder.number(element[catweb_index]))
end

const canvassize: CustomDecodeFunction = function(element, _inst, _)
    const auto_size = TypeDecoder.AutomaticSize(element.canvassize)
    const inst = _inst :: ScrollingFrame

	if auto_size then
		inst.AutomaticCanvasSize = auto_size
	else
		inst.CanvasSize = TypeDecoder.UDim2(element.canvassize)
    end
end

const scrollbar_top_image_id: CustomDecodeFunction = function(element, inst, _)
    return DecalIdToProperty(element :: UnknownElement, inst, "scrollbar_top_image_id", "TopImage")
end

const scrollbar_mid_image_id: CustomDecodeFunction = function(element, inst, _)
    return DecalIdToProperty(element, inst, "scrollbar_mid_image_id", "MidImage") 
end

const scrollbar_bottom_image_id: CustomDecodeFunction = function(element, inst, _)
    return DecalIdToProperty(element, inst, "scrollbar_bottom_image_id", "BottomImage")
end

return table.freeze({
    canvassize = canvassize,
    scrollbar_top_image_id = scrollbar_top_image_id,
    scrollbar_mid_image_id = scrollbar_mid_image_id,
    scrollbar_bottom_image_id = scrollbar_bottom_image_id,
})
