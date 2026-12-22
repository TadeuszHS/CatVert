--!strict

type Warn = {
	read UnknownClassType: "Attempt to '%s' with unknown '%s' class",
	read PropertyApplicationFailure: "Failed to apply '%s' '%s' to '%s'",
	read AssetInformationNotSatisfied: "Expected '%s' to fully '%s' asset",
	read InsertServiceError: "InsertService errored whilst attempting to '%s' '%s'",
	read TypeExpectation: "Expected to '%s' '%s' from '%s'",
	read TypeExpectationOfType: "Expected '%s' of '%s' to be '%s'",
	read TypeCastExpectation: "Expected to '%s' '%s' as '%s'",
	read TypeEitherExpectation: "Expected '%s' to be either '%s' or '%s'",
	read Empty: "",
}

export type Messages = index<Warn, keyof<Warn>>

const Warn: Warn = {
	UnknownClassType = "Attempt to '%s' with unknown '%s' class",
	PropertyApplicationFailure = "Failed to apply '%s' '%s' to '%s'",
	AssetInformationNotSatisfied = "Expected '%s' to fully '%s' asset",
	InsertServiceError = "InsertService errored whilst attempting to '%s' '%s'",
	TypeExpectation = "Expected to '%s' '%s' from '%s'",
	TypeExpectationOfType = "Expected '%s' of '%s' to be '%s'",
	TypeCastExpectation = "Expected to '%s' '%s' as '%s'",
	TypeEitherExpectation = "Expected '%s' to be either '%s' or '%s'",
	Empty = "",
}

return table.freeze(Warn)
