--- waf rules check ---
local ngxmatch = ngx.re.match
local optl = require("optl")
local waf_rules = optl.config.waf_rules or {}

local url_rules  = waf_rules.url_rules
local args_rules = waf_rules.args_rules
local uar_rules  = waf_rules.uar_rules
local cookie_rules = waf_rules.cookie_rules
local post_rules   = waf_rules.post_rules

local M = {}

function M.common_check(val, rules)
    if val ~= nil then
        for _, rule in pairs(rules) do
            if rule ~= "" and ngxmatch(val, rule, "isjo") then
                return true
            end
        end
    end
    return false
end

function M.check_ua(ua)
    return M.common_check(ua, uar_rules)
end

function M.check_url(request_uri)
    return M.common_check(request_uri, url_rules)
end

function M.check_args(args)
    local data = {}
    for _, val in pairs(args) do
        if type(val) == 'table' then
            local t = {}
            for k, v in pairs(val) do
                if v == true then
                    v = ""
                end
                table.insert(t, v)
            end
            table.insert(data, t)
        else
            table.insert(val)
        end
    end

    for _, rule in pairs(args_rules) do
        for _, val in pairs(data) do
            if val and type(val) ~= "boolean" and rule ~= nil and ngxmatch(val, rule, "isjo") then
                return true
            end
        end
    end

    return false
end

function M.check_cookie(cookie)
    return M.common_check(cookie, cookie_rules)
end

function M.check_body(body)
    return M.common_check(body, post_rules)
end

function M.rule_check(base_msg)
    if M.check_ua(base_msg.useragent) then
        return true, "useragent"
    elseif M.check_url(base_msg.request_uri) then
        return true, "url"
    elseif M.check_args(base_msg.args) then
        return true, "args"
    elseif M.check_cookie(base_msg.cookie) then
        return true, "cookie"
    elseif M.check_post(base_msg.posts_data) then
        return true, "post"
    end

    return false, nil
end

return M