--!strict

const WebContent = require("./custom/WebContent")
const Root = require("./custom/Root")
const Gui = require("./custom/Gui")
const Text = require("./custom/Text")
const ScrollingFrame = require("./custom/ScrollingFrame")
const Custom = require("../model/property/Custom")

type CustomDecodeFunction = Custom.CustomDecodeFunction

return table.freeze({
	Abstract = table.freeze({
		WebContent = WebContent,
		Root = Root,
		Gui = Gui,
		Text = Text,
	}),
	Element = table.freeze({
		ScrollingFrame = ScrollingFrame,
	}),
})
