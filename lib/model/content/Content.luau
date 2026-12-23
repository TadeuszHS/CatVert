--!strict

export type Inputs = { string | Input }

export type Input = {
	read t: string,
	read l: string,
	read value: unknown,
}

return table.freeze({})
