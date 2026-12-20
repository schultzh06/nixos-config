-- Statusline matching the tmux bar and the starship prompt: solid mantle bar,
-- an accent-tinted mode tile at the left end, then flat pills one cell apart,
-- each with a thin colored underline and its glyph in the same color.
-- Same color meanings as there: teal = file, peach = git, green = language.
-- Colors come from ~/.config/theme (templates/nvim-colors.lua).
local M = {}

local PALETTE = vim.fn.expand("~/.config/theme/generated/nvim-colors.lua")
-- carbonfox, used until the theme switcher is ported
local FROZEN = {
    mantle = "#0c0c0c",
    pill = "#1c1c1c",
    accent = "#78a9ff",
    accent_tile = "#1f2838",
    text = "#f2f4f8",
    subtext0 = "#a3a5a8",
    overlay1 = "#8a8b8d",
    red = "#ee5396",
    peach = "#ff7eb6",
    yellow = "#08bdba",
    green = "#25be6a",
    teal = "#3ddbd9",
    blue = "#33b1ff",
    mauve = "#78a9ff",
}
local PILLS = { "red", "peach", "yellow", "green", "teal", "blue", "mauve" }
local NARROW = 110 -- below this (e.g. the portrait monitor), drop the extras

local function highlights()
    local ok, c = pcall(dofile, PALETTE)
    if not ok then c = FROZEN end
    local function hl(name, spec) vim.api.nvim_set_hl(0, name, spec) end

    hl("StatusLine", { bg = c.mantle, fg = c.text })
    hl("StatusLineNC", { bg = c.mantle, fg = c.overlay1 })
    for _, name in ipairs({ "accent", "green", "yellow", "red", "peach", "teal" }) do
        hl("SlTile_" .. name, { bg = c.accent_tile, fg = c[name], bold = true })
    end
    for _, name in ipairs(PILLS) do
        local function pill(suffix, fg)
            hl("Sl_" .. name .. suffix, { bg = c.pill, fg = fg, sp = c[name], underline = true })
        end
        pill("", c[name])          -- glyph
        pill("_text", c.text)      -- value
        pill("_dim", c.subtext0)   -- secondary value
    end
end

-- First character of mode() -> label, color
local MODES = {
    n = { "NORMAL", "accent" },
    i = { "INSERT", "green" },
    v = { "VISUAL", "yellow" },
    V = { "V-LINE", "yellow" },
    ["\22"] = { "V-BLOCK", "yellow" },
    s = { "SELECT", "yellow" },
    S = { "S-LINE", "yellow" },
    ["\19"] = { "S-BLOCK", "yellow" },
    R = { "REPLACE", "red" },
    c = { "COMMAND", "peach" },
    r = { "PROMPT", "peach" },
    ["!"] = { "SHELL", "teal" },
    t = { "TERMINAL", "teal" },
}

local function esc(s) return (s:gsub("%%", "%%%%")) end

-- `value` is statusline syntax, so escape anything that isn't ours.
local function pill(color, glyph, value, dim)
    return ("%%#Sl_%s# %s %%#Sl_%s_text#%s%s %%*"):format(
        color, glyph, color, value,
        dim and dim ~= "" and ("%%#Sl_%s_dim# %s"):format(color, dim) or "")
end

local function file(buf)
    local bo = vim.bo[buf]
    local name = vim.api.nvim_buf_get_name(buf)
    local label
    if bo.buftype ~= "" then
        label = bo.filetype ~= "" and bo.filetype or bo.buftype
    elseif name == "" then
        label = "[No Name]"
    else
        -- Fish-style, like the prompt: ~/.c/n/init.lua
        label = vim.fn.pathshorten(vim.fn.fnamemodify(name, ":~:."))
    end
    local flags = {}
    if bo.buftype == "" and bo.modified then table.insert(flags, "●") end
    if bo.buftype == "" and (bo.readonly or not bo.modifiable) then table.insert(flags, "\u{f033e}") end
    local glyph = MiniIcons and MiniIcons.get("file", name ~= "" and name or "x") or "\u{f15b}"
    return pill("teal", glyph, "%<" .. esc(label), table.concat(flags, " "))
end

local function git(buf, wide)
    local head = vim.b[buf].gitsigns_head
    if not head or head == "" then return end
    local counts = {}
    if wide then
        local d = vim.b[buf].gitsigns_status_dict or {}
        for _, k in ipairs({ { "+", "added" }, { "~", "changed" }, { "-", "removed" } }) do
            if (d[k[2]] or 0) > 0 then table.insert(counts, k[1] .. d[k[2]]) end
        end
    end
    if vim.fn.strchars(head) > 24 then head = vim.fn.strcharpart(head, 0, 23) .. "…" end
    return pill("peach", "\u{e725}", esc(head), table.concat(counts, " "))
end

function M.render()
    local win = vim.g.statusline_winid or 0
    local buf = vim.api.nvim_win_get_buf(win)
    local wide = vim.o.columns >= NARROW
    local left, right = {}, {}
    local function add(side, s) if s then table.insert(side, s) end end

    local mode = MODES[vim.fn.mode():sub(1, 1)] or MODES.n
    add(left, ("%%#SlTile_%s# \u{e6ae} %s %%*"):format(mode[2], mode[1]))
    add(left, file(buf))
    add(left, git(buf, wide))

    local reg = vim.fn.reg_recording()
    if reg ~= "" then add(right, pill("red", "\u{f111}", "@" .. esc(reg))) end

    local n = vim.diagnostic.count(buf)
    local sev = vim.diagnostic.severity
    if n[sev.ERROR] then add(right, pill("red", "\u{f057}", n[sev.ERROR])) end
    if n[sev.WARN] then add(right, pill("yellow", "\u{f071}", n[sev.WARN])) end

    if wide and vim.bo[buf].buftype == "" and vim.bo[buf].filetype ~= "" then
        local names = {}
        for _, client in ipairs(vim.lsp.get_clients({ bufnr = buf })) do
            table.insert(names, client.name)
        end
        add(right, pill("green", "\u{f085}", esc(vim.bo[buf].filetype), esc(table.concat(names, " "))))
    end
    add(right, pill("mauve", "\u{f0c9}", "%l:%v", wide and "%P" or nil))

    return table.concat(left, " ") .. "%=" .. table.concat(right, " ")
end

function M.setup()
    vim.o.laststatus = 3     -- one bar for the whole screen, like tmux
    vim.o.showmode = false   -- the tile shows the mode
    vim.g.qf_disable_statusline = 1
    vim.o.statusline = "%!v:lua.require'statusline'.render()"
    highlights()

    local group = vim.api.nvim_create_augroup("user_statusline", { clear = true })
    -- Colorschemes reset these groups; FocusGained catches theme switches.
    vim.api.nvim_create_autocmd({ "ColorScheme", "FocusGained" }, { group = group, callback = highlights })
    local function redraw() vim.cmd.redrawstatus() end
    vim.api.nvim_create_autocmd(
        { "DiagnosticChanged", "LspAttach", "LspDetach", "RecordingEnter", "RecordingLeave", "ModeChanged" },
        { group = group, callback = vim.schedule_wrap(redraw) })
    vim.api.nvim_create_autocmd("User", {
        group = group, pattern = "GitSignsUpdate", callback = vim.schedule_wrap(redraw),
    })
end

return M
