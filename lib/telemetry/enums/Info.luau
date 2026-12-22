--!strict

type Info = {
	read StructureIdentification: "Structure was identified as '%s'",
	read ElementIdentification: "Element '%s' was identified as '%s'",
	read PropertyIdentification: "Index of '%s' was identified as '%s' '%s'",
	read ValueTypeIdentification: "'%s' '%s' value type was identified as '%s'",
	read PropertyApplicationSuccess: "Successfully applied '%s' to '%s' of '%s'",
}

export type Messages = index<Info, keyof<Info>>

const Info: Info = {
	StructureIdentification = "Structure was identified as '%s'",
	ElementIdentification = "Element '%s' was identified as '%s'",
	PropertyIdentification = "Index of '%s' was identified as '%s' '%s'",
	ValueTypeIdentification = "'%s' '%s' value type was identified as '%s'",
	PropertyApplicationSuccess = "Successfully applied '%s' to '%s' of '%s'",
}

return table.freeze(Info)
