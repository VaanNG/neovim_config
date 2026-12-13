--=============================================================================
-- look.tabline — the buffer row
--
-- The open buffer is an ink stamp, as tmux's current window and kitty's active
-- tab. The other listed buffers are plain names on the dim strip (bg_dim). A
-- modified buffer gets a yellow ● (yellow means changed, as in the prompt).
-- No dividing lines and no ×: close a buffer with :Bdelete (look.buffers).
--
-- Two buffers with the same file name show their parent directory. When the
-- row does not fit, buffers are dropped from the far side of the open one and
-- … marks where. With more than one tab page their numbers sit on the right.
-- A click on a name opens that buffer; a middle click closes it.
--
-- items() reads nvim; build(items, width, tabs) is pure, for the tests.
--=============================================================================

local M = {}

local function esc(s)
    return (s:gsub("%%", "%%%%"))
end

local function width(s)
    return vim.fn.strdisplaywidth(s)
end

--- The listed buffers, in buffer-number order, as the row shows them.
function M.items()
    local current = vim.api.nvim_get_current_buf()
    local items = {}
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buflisted then
            local name = vim.api.nvim_buf_get_name(buf)
            if vim.bo[buf].buftype == "terminal" then
                name = vim.fs.basename(name:match(":([^:]*)$") or name)
            end
            items[#items + 1] = {
                buf = buf,
                name = name,
                current = buf == current,
                modified = vim.bo[buf].modified
            }
        end
    end
    return items
end

--- Labels: the file name, or parent/name where two buffers share a name.
function M.labels(items)
    local count = {}
    for _, it in ipairs(items) do
        it.label = it.name == "" and "[No Name]" or vim.fs.basename(it.name:gsub("/$", ""))
        count[it.label] = (count[it.label] or 0) + 1
    end
    for _, it in ipairs(items) do
        if it.name ~= "" and count[it.label] > 1 then
            local parent = vim.fs.basename(vim.fs.dirname(it.name:gsub("/$", "")))
            if parent and parent ~= "" and parent ~= "." then
                it.label = parent .. "/" .. it.label
            end
        end
    end
    return items
end

-- One buffer, as text (for its width) and as a statusline-format string.
local function cell(it)
    local click = "%" .. it.buf .. "@v:lua.__look_tabline_click@"
    local mark = it.modified and " ●" or ""
    if it.current then
        -- the stamp, then the dot on the strip so yellow stays readable
        local text = " " .. it.label .. " " .. mark .. " "
        local fmt = click .. "%#LookTabSel# " .. esc(it.label) .. " " ..
            (it.modified and "%#LookTabModified# ●" or "") .. "%#LookTabFill# %X"
        return text, fmt
    end
    local text = " " .. it.label .. mark .. "  "
    local fmt = click .. "%#LookTab# " .. esc(it.label) ..
        (it.modified and "%#LookTabModified# ●" or "") .. "%#LookTabFill#  %X"
    return text, fmt
end

--- The row for a list of items, `cols` wide, with `tabs` = {count, current}.
function M.build(items, cols, tabs)
    M.labels(items)
    local cells, cur = {}, nil
    for i, it in ipairs(items) do
        local text, fmt = cell(it)
        cells[i] = {w = width(text), fmt = fmt}
        if it.current then
            cur = i
        end
    end

    -- tab pages on the right, only when there is more than one
    local right, right_w = "", 0
    if tabs and tabs.count > 1 then
        local parts = {}
        for t = 1, tabs.count do
            local g = t == tabs.current and "LookTabPageSel" or "LookTabPage"
            parts[#parts + 1] = "%" .. t .. "T%#" .. g .. "# " .. t .. " "
            right_w = right_w + width(" " .. t .. " ")
        end
        right = "%=" .. table.concat(parts) .. "%T"
    end

    local avail = cols - 1 - right_w
    local total = 0
    for _, c in ipairs(cells) do
        total = total + c.w
    end

    local first, last = 1, #cells
    if total > avail and #cells > 0 then
        -- grow outwards from the open buffer (or the first) while it fits,
        -- keeping room for the … marks
        local mid = cur or 1
        first, last = mid, mid
        local used = cells[mid].w + 4
        local grew = true
        while grew do
            grew = false
            if last < #cells and used + cells[last + 1].w <= avail then
                last = last + 1
                used = used + cells[last].w
                grew = true
            end
            if first > 1 and used + cells[first - 1].w <= avail then
                first = first - 1
                used = used + cells[first].w
                grew = true
            end
        end
    end

    local out = {"%#LookTabFill# "}
    if first > 1 then
        out[#out + 1] = "%#LookTabMore#… "
    end
    for i = first, last do
        out[#out + 1] = cells[i].fmt
    end
    if last < #cells then
        out[#out + 1] = "%#LookTabMore#…"
    end
    out[#out + 1] = "%#LookTabFill#" .. right
    return table.concat(out)
end

function M.render()
    local ok, out = pcall(function()
        return M.build(M.items(), vim.o.columns, {
            count = #vim.api.nvim_list_tabpages(),
            current = vim.fn.tabpagenr()
        })
    end)
    if ok then
        return out
    end
    return "%#LookTabFill# " .. esc(tostring(out))
end

-- A click on a buffer: left opens it, middle closes it.
_G.__look_tabline_click = function(buf, _, button)
    if not vim.api.nvim_buf_is_valid(buf) then
        return
    end
    if button == "m" then
        require("look.buffers").delete(buf, false)
    else
        vim.api.nvim_set_current_buf(buf)
    end
end

return M
