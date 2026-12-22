--!strict
--!optimize 0

const LogService = game:GetService("LogService")
const Error = require("./enums/Error")
const Warn = require("./enums/Warn")
const Info = require("./enums/Info")

--[=[
    @class Telemetry
    @private
]=]
const Telemetry = {}

const err_on_warn: boolean = false
const info_enabled: boolean = false

const prefix = "[ CatVert: %s ] "
const error_prefix = string.format(prefix, "Error")
const error_warn_prefix = string.format(prefix, "Warn on Error")
const warn_prefix = string.format(prefix, "Warn")
const info_prefix = string.format(prefix, "Info")

--[=[
    Checks if a message is valid, if it is invalid it returns an Unknown message.

    Messages are only valid if they:
        * Are typeof string.
        * Are not empty.
        * Do not contain a percent symbol, typical with string formatting.

    @within Telemetry
    @private
    @param message unknown
    @return string
]=]
const function ValidMessageOrUnknown(message: unknown): string
    if typeof(message) ~= "string" or message == "" or message:find("%%") then
        return "Unknown"
    else
        return message
    end
end

--[=[
    Throws a formatted error via LogService.

    @within Telemetry
    @tag noreturn
    @param err Error.Messages
    @param ... string
    @return never
]=]
function Telemetry.Error(err: Error.Messages, ...: string): never
    const message = ValidMessageOrUnknown(string.format(err or "", ...))

    return LogService:Error(error_prefix .. message) :: never
end

--[=[
    Throws a formatted error via LogService on the condition being falsy.

    @within Telemetry
    @param condition unknown
    @param err Error.Messages
    @param ... string
    @return never?
]=]
function Telemetry.ErrorAssert(condition: unknown, err: Error.Messages, ...: string): never?
    return if condition 
        then nil
        else Telemetry.Error(err, ...)
end

--[=[
    Throws or Logs a formatted warning or error via LogService.
    This will throw an error if error on warnings is enabled.

    @within Telemetry
    @param wrn Warn.Messages
    @param ... string
    @return never?
]=]
function Telemetry.Warn(wrn: Warn.Messages, ...: string): never?
    const message = ValidMessageOrUnknown(string.format(wrn or "", ...))

    if err_on_warn then
        return LogService:Error(error_warn_prefix .. message) :: never
    else
        return LogService:Warn(warn_prefix .. message)
    end
end

--[=[
    Throws or Logs a formatted warning or error via LogService on the condition being falsy.
    This will throw an error if error on warnings is enabled.

    @within Telemetry
    @param condition unknown
    @param wrn Warn.Messages
    @param ... string
    @return never?
]=]
function Telemetry.WarnAssert(condition: unknown, wrn: Warn.Messages, ...: string): never?
    return if condition
        then nil
        else Telemetry.Warn(wrn, ...)
end

--[=[
    Logs formatted information via LogService.
    
    @within Telemetry
    @param info Info.Warnings
    @param ... string
    @return nil
]=]
function Telemetry.Info(info: Info.Messages, ...: string): nil
    if not info_enabled then
        return nil
    end

    const message = ValidMessageOrUnknown(string.format(info or "", ...))

    return LogService:Info(info_prefix .. message)
end

--[=[
    Logs formatted information via LogService on the condition being falsy.

    @within Telemetry
    @param condition unknown
    @param info Info.Messages
    @param ... string
    @return nil
]=]
function Telemetry.InfoAssert(condition: unknown, info: Info.Messages, ...: string): nil
    return if condition
        then nil
        else Telemetry.Info(info, ...)
end

return table.freeze(Telemetry)
