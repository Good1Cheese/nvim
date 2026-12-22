local main_terminal

local function jump_reference(direction, fallback)
    if Snacks.words.is_enabled() then
        Snacks.words.jump(direction * vim.v.count1)
        return
    end
    -- Keep native section motions in buffers without document highlights.
    vim.cmd.normal({ tostring(vim.v.count1) .. fallback, bang = true })
end

local function terminal_running(term)
    if not term or not term:buf_valid() then
        return false
    end

    local job_id = vim.bo[term.buf].channel
    if job_id <= 0 then
        return false
    end

    return vim.fn.jobwait({ job_id }, 0)[1] == -1
end

local function toggle_main_terminal()
    if terminal_running(main_terminal) then
        main_terminal:toggle()
        return
    end

    main_terminal = Snacks.terminal.open(nil, {
        cwd = vim.fn.getcwd(0),
    })
end

return {
    "folke/snacks.nvim",
    priority = 1000,
    dependencies = { "nvim-mini/mini.icons" },
    lazy = false,

    opts = {
        bigfile = { enabled = true },
        indent = { enabled = true },
        rename = { enabled = true },
        notifier = {
            enabled = true,
            timeout = 3000,
        },
        picker = { enabled = true },
        quickfile = { enabled = true },
        scope = { enabled = true },
        scroll = { enabled = true },
        statuscolumn = { enabled = true },
        words = {
            enabled = true,
            filter = function(buf)
                return vim.bo[buf].buftype == "" and vim.bo[buf].filetype ~= "oil"
                    and vim.g.snacks_words ~= false and vim.b[buf].snacks_words ~= false
            end,
        },
        terminal = {
            shell = { "zsh" },
            win = {
                keys = {
                    term_normal = {
                        "<Esc>",
                        function()
                            vim.cmd("stopinsert")
                        end,
                        mode = "t",
                        desc = "Terminal normal mode",
                    },
                },
            },
        },
        styles = {
            notification = {
                wo = { wrap = true },
            },
        },
    },
    keys = {
        { "<leader>f",  function() Snacks.picker.files() end,              desc = "Find files" },
        { "<leader>s",  function() Snacks.picker.grep() end,               desc = "Live grep" },
        { "<leader>S",  function() Snacks.picker.resume() end,             desc = "Resume picker" },
        { "<leader>n",  function() Snacks.picker.notifications() end,      desc = "Notification History" },
        { "<leader>xx", function() Snacks.picker.diagnostics() end,        desc = "Diagnostics" },
        { "<leader>xX", function() Snacks.picker.diagnostics_buffer() end, desc = "Buffer Diagnostics" },
        { "<leader>a",  function() Snacks.picker.lsp_symbols({ layout = "right" }) end, desc = "Code outline" },
        { "<leader>xs", function() Snacks.picker.lsp_symbols({ layout = "right" }) end, desc = "Symbols" },
        { "<leader>xl", function()
            Snacks.picker.pick({
                title = "LSP locations",
                multi = { "lsp_definitions", "lsp_references", "lsp_implementations", "lsp_type_definitions", "lsp_declarations" },
                format = "file",
                auto_confirm = false,
            })
        end, desc = "LSP locations" },
        { "<leader>xL", function() Snacks.picker.loclist() end, desc = "Location list" },
        { "<leader>xQ", function() Snacks.picker.qflist() end, desc = "Quickfix list" },
        { "]]", function() jump_reference(1, "]]") end, desc = "Next reference / section" },
        { "[[", function() jump_reference(-1, "[[") end, desc = "Previous reference / section" },
        { "<leader>u",  function() Snacks.picker.undo() end,               desc = "Undo History" },
        { "<leader>t",  toggle_main_terminal,                              desc = "Terminal" },
        { "<leader>9c", function() Snacks.picker.colorschemes() end,       desc = "Colorschemes" },
        { "<leader>r",  function() Snacks.rename.rename_file() end,        desc = "Rename File" },
        { "<leader>L",  function() Snacks.lazygit() end,                   desc = "Lazygit" },
    },
    init = function()
        vim.api.nvim_create_autocmd("User", {
            pattern = "OilActionsPost",
            callback = function(event)
                for _, action in ipairs(event.data.actions or {}) do
                    if action.type == "move" then
                        Snacks.rename.on_rename_file(action.src_url, action.dest_url)
                    end
                end
            end,
        })
    end,
}
