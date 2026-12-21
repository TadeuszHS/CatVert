--!strict

const Structure = require("../model/Structure")
const Custom = require("../model/property/Custom")
const Element = require("../model/element/Element")
const TypeEncoder = require("./TypeEncoder")

type Element = Element.Element
type Attribute = Structure.Attribute
type JSONUnknown = Structure.JSONUnknown
type UnknownElement = Structure.UnknownElement
type ElementClassNames = Structure.ElementClassNames
type WebContentAbstractElement = Structure.WebContentAbstractElement
type RootAbstractElement = Structure.RootAbstractElement
type GuiAbstractElement = Structure.GuiAbstractElement
type TextAbstractElement = Structure.TextAbstractElement
type ScrollingFrameElement = Structure.ScrollingFrameElement
type CustomEncodeFunction = Custom.CustomEncodeFunction

const CustomEncoder = table.freeze({
	Abstract = table.freeze({
		WebContent = table.freeze({
			webcontent = function(
				element: WebContentAbstractElement,
				inst: Instance,
				inst_to_element: (Instance) -> UnknownElement
			): ()
				element.webcontent = {}
				for _, inst_child in inst:GetChildren() do
					table.insert(element.webcontent :: { UnknownElement }, inst_to_element(inst_child))
				end
			end :: CustomEncodeFunction,
		}),

		Root = table.freeze({
			children = function(
				element: RootAbstractElement,
				inst: Instance,
				inst_to_element: (Instance) -> UnknownElement
			): ()
				element.children = {}
				for _, inst_child in inst:GetChildren() do
					table.insert(element.children :: { UnknownElement }, inst_to_element(inst_child))
				end
			end :: CustomEncodeFunction,
			attributes = function(element: RootAbstractElement, inst: Instance): ()
				const attributes = inst:GetAttributes()
				const element_class: ElementClassNames = (attributes.class or element.class) :: ElementClassNames
				const element_def = (require("../data/Conversion").Element[element_class]) :: Element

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
		}),

		Gui = table.freeze({
			size = function(element: GuiAbstractElement, inst: GuiObject, _): ()
				const auto_size = TypeEncoder.AutomaticSize(inst.AutomaticSize)

				element.size = auto_size or TypeEncoder.UDim2(inst.Size)
			end :: CustomEncodeFunction,

			height = function(element: GuiAbstractElement, inst: GuiObject, _): ()
				if inst.AutomaticSize == Enum.AutomaticSize.X then
					element.height = TypeEncoder.UDim(inst.Size.Y)
				end
			end :: CustomEncodeFunction,

			width = function(element: GuiAbstractElement, inst: GuiObject, _): ()
				if inst.AutomaticSize == Enum.AutomaticSize.Y then
					element.width = TypeEncoder.UDim(inst.Size.X)
				end
			end :: CustomEncodeFunction,
		}),

		Text = table.freeze({
			font = function(element: TextAbstractElement, inst: TextLabel, _): ()
				const enum_font = inst.Font

				if enum_font ~= Enum.Font.Unknown then
					element.font = TypeEncoder.Font(enum_font)
				else
					const t = inst.FontFace.Family:split("/")
					const id = t[#t]:split(".")[1]
					element.font = TypeEncoder.string(id)
				end
			end :: CustomEncodeFunction,

			font_style = function(element: TextAbstractElement, inst: TextLabel, _): ()
				element.font_style = TypeEncoder.FontStyle(inst.FontFace.Style)
			end :: CustomEncodeFunction,

			font_weight = function(element: TextAbstractElement, inst: TextLabel, _): ()
				element.font_weight = TypeEncoder.FontWeight(inst.FontFace.Weight)
			end :: CustomEncodeFunction,

			font_size = function(element: TextAbstractElement, inst: TextLabel, _): ()
				if inst.TextScaled then
					element.font_size = TypeEncoder.string("scaled")
				else
					element.font_size = TypeEncoder.number(inst.TextSize)
				end
			end :: CustomEncodeFunction,
		}),
	}),

	Element = table.freeze({
		ScrollingFrame = table.freeze({
			canvassize = function(element: ScrollingFrameElement, inst: ScrollingFrame, _): ()
				const auto_size = TypeEncoder.AutomaticSize(inst.AutomaticCanvasSize)

				element.canvassize = auto_size or TypeEncoder.UDim2(inst.CanvasSize)
			end :: CustomEncodeFunction,
			scrollbar_bottom_image_id = function(element: ScrollingFrameElement, inst: ScrollingFrame, _): ()
				element.scrollbar_bottom_image_id = TypeEncoder.number(inst:GetAttribute("scrollbar_bottom_image_id"))
			end :: CustomEncodeFunction,
			scrollbar_mid_image_id = function(element: ScrollingFrameElement, inst: ScrollingFrame, _): ()
				element.scrollbar_mid_image_id = TypeEncoder.number(inst:GetAttribute("scrollbar_mid_image_id"))
			end :: CustomEncodeFunction,
			scrollbar_top_image_id = function(element: ScrollingFrameElement, inst: ScrollingFrame, _): ()
				element.scrollbar_top_image_id = TypeEncoder.number(inst:GetAttribute("scrollbar_top_image_id"))
			end :: CustomEncodeFunction,
		}),
	}),
})

return CustomEncoder
