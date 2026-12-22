--!strict
--!optimize 0

const LogService = game:GetService("LogService")
const Error = require("./enums/Error")
const Warn = require("./enums/Warn")
const Info = require("./enums/Info")

const Telemetry = {}

const err_on_warn: boolean = false
const info_enabled: boolean = false

const prefix = "[ CatVert: %s ] "
const error_prefix = string.format(prefix, "Error")
const error_warn_prefix = string.format(prefix, "Warn on Error")
const warn_prefix = string.format(prefix, "Warn")
const info_prefix = string.format(prefix, "Info")

const function ValidMessageOrUnknown(message: unknown): string
    if typeof(message) ~= "string" or message == "" or message:find("%%") then
        return "Unknown"
    else
        return message
    end
end

function Telemetry.Error(err: Error.Messages, ...: string): never
    const message = ValidMessageOrUnknown(string.format(err or "", ...))

    return LogService:Error(error_prefix .. message) :: never
end

function Telemetry.ErrorAssert(condition: unknown, err: Error.Messages, ...: string): never?
    return if condition 
        then nil
        else Telemetry.Error(err, ...)
end

function Telemetry.Warn(wrn: Warn.Messages, ...: string): never?
    const message = ValidMessageOrUnknown(string.format(wrn or "", ...))

    if err_on_warn then
        return LogService:Error(error_warn_prefix .. message) :: never
    else
        return LogService:Warn(warn_prefix .. message)
    end
end

function Telemetry.WarnAssert(condition: unknown, wrn: Warn.Messages, ...: string): never?
    return if condition
        then nil
        else Telemetry.Warn(wrn, ...)
end

function Telemetry.Info(info: Info.Messages, ...: string): nil
    if not info_enabled then
        return nil
    end

    const message = ValidMessageOrUnknown(string.format(info or "", ...))

    return LogService:Info(info_prefix .. message)
end

function Telemetry.InfoAssert(condition: unknown, info: Info.Messages, ...: string): nil
    return if condition
        then nil
        else Telemetry.Info(info, ...)
end

return table.freeze(Telemetry)
