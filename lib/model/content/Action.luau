--!strict

const Structure = require("../Structure")
const Content = require("./Content")

type Inputs = Content.Inputs

export type ActionEmitter = (Structure.Action, Inputs) -> string
export type ActionCompiler = (string) -> Structure.Action

export type ActionTranscompilable = {
    read emitter: ActionEmitter,
    read compiler: ActionCompiler,
}

export type Action = ActionTranscompilable & {
    read id: number,
    read default_inputs: Inputs,
}

const Action = {}

function Action.New(id: number, inputs: Inputs, emitter: ActionEmitter, compiler: ActionCompiler): Action
    return table.freeze({
        id = id,
        default_inputs = inputs,
        emitter = emitter,
        compiler = compiler,
    })
end

return table.freeze(Action)
