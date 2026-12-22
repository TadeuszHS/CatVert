--!strict

type Error = {
	read BuildDefaultsError: "An error occurred whilst building default instances",
	read HttpServiceError: "HttpService errored whilst attempting to '%s' JSON",
	read TypeAssertion: "Asserted to '%s' '%s'",
	read TypeCastAssertion: "Asserted to '%s' '%s' as '%s'",
}

export type Messages = index<Error, keyof<Error>>

const Error: Error = {
	BuildDefaultsError = "An error occurred whilst building default instances",
	HttpServiceError = "HttpService errored whilst attempting to '%s' JSON",
	TypeAssertion = "Asserted to '%s' '%s'",
	TypeCastAssertion = "Asserted to '%s' '%s' as '%s'",
}

return table.freeze(Error)
