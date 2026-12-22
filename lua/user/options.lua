local opt = vim.opt
local g = vim.g

-- ============================================================================
-- LEADER AND BASIC SETUP
-- ============================================================================

-- Neovim 0.13: Oil owns directory buffers instead of the builtin dir plugin.
g.loaded_nvim_dir_plugin = true

-- Disable unused providers for faster startup.
local disabled_providers = { "node", "perl", "python3", "ruby" }
for _, provider in ipairs(disabled_providers) do
    g["loaded_" .. provider .. "_provider"] = 0
end

-- ============================================================================
-- UI AND DISPLAY
-- ============================================================================

opt.number = true
opt.relativenumber = true
opt.numberwidth = 2
opt.signcolumn = "yes"
opt.cursorline = true
opt.ruler = false
opt.showmode = false

opt.termguicolors = true
opt.winborder = "rounded"

opt.linebreak = true
opt.breakindent = true

opt.splitbelow = true
opt.splitright = true

-- ============================================================================
-- SCROLLING AND NAVIGATION
-- ============================================================================

opt.scrolloff = 8
opt.sidescrolloff = 8
opt.whichwrap:append("<>[]hl")

-- ============================================================================
-- INDENTATION AND TABS
-- ============================================================================

opt.tabstop = 4
opt.shiftwidth = 4

-- ============================================================================
-- SEARCH SETTINGS
-- ============================================================================

opt.hlsearch = false
opt.ignorecase = true
opt.smartcase = true

-- ============================================================================
-- FILE HANDLING
-- ============================================================================

opt.swapfile = false
opt.undofile = true

if vim.env.SSH_CONNECTION then
    g.clipboard = "osc52"
end

opt.clipboard = "unnamedplus"

opt.mouse = "a"

-- ============================================================================
-- PERFORMANCE AND TIMING
-- ============================================================================

-- 250 ms keeps CursorHold-based plugins responsive without making them run
-- unnecessarily often while typing/navigation is active.
opt.updatetime = 250
-- Keep existing short/long leader aliases usable with Which-key.
opt.timeoutlen = 500

-- ============================================================================
-- FOLDING
-- ============================================================================

opt.foldcolumn = "1"
opt.foldlevel = 99
opt.foldlevelstart = 99

-- ============================================================================
-- AUTOCOMMANDS
-- ============================================================================

local augroup = vim.api.nvim_create_augroup("OptionsConfig", { clear = true })

-- Disable automatic comment continuation, including after ftplugin defaults.
opt.formatoptions:remove({ "c", "r", "o" })
vim.api.nvim_create_autocmd("FileType", {
    group = augroup,
    desc = "Disable auto-commenting after ftplugins",
    callback = function(event)
        vim.schedule(function()
            if vim.api.nvim_buf_is_valid(event.buf) and vim.api.nvim_buf_is_loaded(event.buf) then
                vim.api.nvim_buf_call(event.buf, function()
                    vim.opt_local.formatoptions:remove({ "c", "r", "o" })
                end)
            end
        end)
    end,
})

-- ============================================================================
-- KEYBOARD LAYOUT (Russian/Cyrillic support)
-- ============================================================================

vim.cmd([[
  set langmap=ФИСВУАПРШОЛДЬТЩЗЙКЫЕГМЦЧНЯ;ABCDEFGHIJKLMNOPQRSTUVWXYZ,фисвуапршолдьтщзйкыегмцчня;abcdefghijklmnopqrstuvwxyz
]])

-- ============================================================================
-- DIAGNOSTICS
-- ============================================================================

vim.diagnostic.config({
    virtual_text = { prefix = "" },
    virtual_lines = false,
    signs = {
        text = {
            [vim.diagnostic.severity.ERROR] = "󰅙",
            [vim.diagnostic.severity.WARN] = "",
            [vim.diagnostic.severity.INFO] = "󰋼",
            [vim.diagnostic.severity.HINT] = "󰌵",
        },
    },
    underline = true,
    update_in_insert = false,
})
