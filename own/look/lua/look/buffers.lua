--=============================================================================
-- look.buffers — close a buffer and keep its windows (was vim-bbye)
--
--   :Bdelete[!] [N]   close buffer N or a buffer by name (default: the current one)
--
-- :bdelete on its own also closes every window showing the buffer, which
-- breaks a layout of splits. This first shows another buffer in each of
-- those windows: the alternate buffer (#) if it is listed, else the nearest
-- listed buffer before it, else a new empty one. Then it runs :bdelete.
-- Without !, a modified buffer is left open with an error, as :bdelete does.
--=============================================================================

local M = {}

local function listed(buf)
    return vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buflisted
end

--- The buffer to show instead of `buf` in a window.
local function replacement(buf, win)
    local alt = vim.api.nvim_win_call(win, function()
        return vim.fn.bufnr("#")
    end)
    if alt > 0 and alt ~= buf and listed(alt) then
        return alt
    end
    local before, after
    for _, b in ipairs(vim.api.nvim_list_bufs()) do
        if b ~= buf and listed(b) then
            if b < buf then
                before = b
            elseif not after then
                after = b
            end
        end
    end
    return before or after
end

--- Close `buf` (default: current) and keep its windows.
--- @param buf integer|nil
--- @param force boolean|nil  close even if modified (changes are lost)
--- @return boolean closed
function M.delete(buf, force)
    if not buf or buf == 0 then
        buf = vim.api.nvim_get_current_buf()
    end
    if not vim.api.nvim_buf_is_valid(buf) then
        return false
    end
    if vim.bo[buf].modified and not force then
        vim.notify(
            ("E89: No write since last change for buffer %d (add ! to override)"):format(buf),
            vim.log.levels.ERROR
        )
        return false
    end

    for _, win in ipairs(vim.fn.win_findbuf(buf)) do
        local other = replacement(buf, win)
        if other then
            vim.api.nvim_win_set_buf(win, other)
        else
            vim.api.nvim_win_call(win, function()
                vim.cmd("enew")
            end)
        end
    end

    if vim.api.nvim_buf_is_valid(buf) then
        -- a terminal buffer always needs the force
        local bang = (force or vim.bo[buf].buftype == "terminal") and "!" or ""
        local ok, err = pcall(vim.cmd, ("bdelete%s %d"):format(bang, buf))
        if not ok then
            vim.notify(tostring(err), vim.log.levels.ERROR)
            return false
        end
    end
    return true
end

function M.setup()
    vim.api.nvim_create_user_command("Bdelete", function(args)
        local a = args.args
        local buf = a == "" and 0 or tonumber(a) or vim.fn.bufnr(a)
        if buf == -1 then
            vim.notify("Bdelete: no buffer " .. a, vim.log.levels.ERROR)
            return
        end
        M.delete(buf, args.bang)
    end, {
        bang = true,
        nargs = "?",
        complete = "buffer",
        desc = "Close a buffer and keep its windows"
    })
end

return M
