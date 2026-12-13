--=============================================================================
-- Test runner for our own plugins (own/*/tests/*_spec.lua)
--
--   make test                                          everything
--   nvim --headless -u NONE -i NONE -l tests/run.lua [filter]
--
-- No test framework: a spec file is plain Lua that calls the globals below.
-- nvim starts with no config and no plugins (-u NONE), with this repo and
-- each own/<name> put on the runtimepath, and with the built-in palette (the
-- dotfiles' palette files are not read), so a run is the same on every
-- machine. The exit code is the number of failed tests (capped at 1).
--
--   test(name, fn)        a test; it fails if fn raises an error
--   eq(want, got, msg)    deep equality
--   ok(cond, msg)
--   render(fmt, opts)     evaluate a statusline/tabline format string:
--                         returns {text = ..., hl = {{start, group}, ...}}
--   group_at(r, needle[, init])  the group drawing the first `needle` in r
--                         (searching from byte `init`)
--=============================================================================

local root = vim.fn.getcwd()
local filter = _G.arg and _G.arg[1]

-- The repo (colors/, lua/colorscheme) and each of our plugins on the runtimepath.
vim.env.DOTFILES = "/nonexistent" -- the built-in palette, not this machine's
vim.opt.runtimepath:prepend(root)
for _, dir in ipairs(vim.fn.glob(root .. "/own/*", false, true)) do
    vim.opt.runtimepath:prepend(dir)
end

local results = {pass = 0, fail = 0, failures = {}}
local current_file

function _G.test(name, fn)
    if filter and not (current_file .. " " .. name):find(filter, 1, true) then
        return
    end
    local ok, err = xpcall(fn, debug.traceback)
    if ok then
        results.pass = results.pass + 1
        io.write(".")
    else
        results.fail = results.fail + 1
        io.write("F")
        results.failures[#results.failures + 1] = ("%s: %s\n%s"):format(current_file, name, err)
    end
end

function _G.eq(want, got, msg)
    if not vim.deep_equal(want, got) then
        error(("%sexpected %s, got %s"):format(msg and (msg .. ": ") or "", vim.inspect(want), vim.inspect(got)), 2)
    end
end

function _G.ok(cond, msg)
    if not cond then
        error(msg or "expected true", 2)
    end
end

function _G.render(fmt, opts)
    opts = opts or {}
    local r = vim.api.nvim_eval_statusline(fmt, {
        highlights = true,
        maxwidth = opts.width or 120,
        use_tabline = opts.tabline or false
    })
    local hl = {}
    for _, h in ipairs(r.highlights or {}) do
        hl[#hl + 1] = {h.start, h.group}
    end
    return {text = r.str, hl = hl, width = r.width}
end

function _G.group_at(r, needle, init)
    local i = r.text:find(needle, init or 1, true)
    if not i then
        error(("%q not in %q"):format(needle, r.text), 2)
    end
    local group
    for _, h in ipairs(r.hl) do
        if h[1] <= i - 1 then
            group = h[2]
        end
    end
    return group
end

-- Everything a spec may need: the theme, then the plugin.
vim.o.termguicolors = true
vim.cmd.colorscheme("gruvbox_dark")

local specs = vim.fn.glob(root .. "/own/*/tests/*_spec.lua", false, true)
table.sort(specs)
for _, file in ipairs(specs) do
    current_file = file:sub(#root + 2)
    local chunk, err = loadfile(file)
    if not chunk then
        results.fail = results.fail + 1
        results.failures[#results.failures + 1] = current_file .. ": " .. err
    else
        local ok, run_err = xpcall(chunk, debug.traceback)
        if not ok then
            results.fail = results.fail + 1
            results.failures[#results.failures + 1] = current_file .. ": " .. run_err
        end
    end
end

io.write("\n")
for _, f in ipairs(results.failures) do
    io.write("\nFAIL " .. f .. "\n")
end
io.write(("\n%d passed, %d failed (%d spec files)\n"):format(results.pass, results.fail, #specs))
os.exit(results.fail == 0 and 0 or 1)
