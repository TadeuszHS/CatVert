--!strict

type Error = {
	read UnknownStructureType: "Unknown StructureType",
	read BuildDefaultsError: "An error occurred whilst building default instances",
	read HttpServiceError: "HttpService errored whilst attempting to '%s' JSON",
	read TypeAssertion: "Asserted to '%s' '%s'",
	read TypeCastAssertion: "Asserted to '%s' '%s' as '%s'",
	read Empty: "",
}

export type Messages = index<Error, keyof<Error>>

const Error: Error = {
	UnknownStructureType = "Unknown StructureType",
	BuildDefaultsError = "An error occurred whilst building default instances",
	HttpServiceError = "HttpService errored whilst attempting to '%s' JSON",
	TypeAssertion = "Asserted to '%s' '%s'",
	TypeCastAssertion = "Asserted to '%s' '%s' as '%s'",
	Empty = "",
}

return table.freeze(Error)
