--!strict

const Structure = require("../Structure")
const Content = require("./Content")

type Inputs = Content.Inputs

export type EventEmitter = (Structure.Event, Inputs) -> string
export type EventCompiler = (string) -> Structure.Event

export type EventTranscompilable = {
    read emitter: EventEmitter,
    read compiler: EventCompiler
}

export type Event = EventTranscompilable & {
    read id: number,
    read default_inputs: Inputs,
}

const Event = {}

function Event.New(id: number, inputs: Inputs, emitter: EventEmitter, compiler: EventCompiler): Event
    return table.freeze({
        id = id,
        default_inputs = inputs,
        emitter = emitter,
        compiler = compiler,
    })
end

return table.freeze(Event)
