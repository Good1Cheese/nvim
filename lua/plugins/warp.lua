return {
    "y3owk1n/warp.nvim",
    main = "warp",
    cmd = { "WarpShowList", "WarpAddFile", "WarpGoToIndex", "WarpDelFile" },
    keys = {
        { "<A-d>", function() require("warp").show_list() end, desc = "Warp menu" },
        { "<A-e>", function() require("warp").add() end, desc = "Warp add file" },
        { "<A-1>", function() require("warp").goto_index(1) end, desc = "Warp file 1" },
        { "<A-2>", function() require("warp").goto_index(2) end, desc = "Warp file 2" },
        { "<A-3>", function() require("warp").goto_index(3) end, desc = "Warp file 3" },
        { "<A-4>", function() require("warp").goto_index(4) end, desc = "Warp file 4" },
    },
    opts = {
        keymaps = {
            select = { "<CR>", "l" },
            split_horizontal = { "<C-w>s", "<C-x>" },
            split_vertical = { "<C-w>v", "<C-v>" },
        },
        window = {
            list = { border = "rounded", title_pos = "center" },
        },
    },
    config = function(_, opts)
        local warp = require("warp")
        warp.setup(opts)

        -- Warp has native split actions but no tab action. Use its public
        -- menu/index API to preserve the old <C-t> workflow.
        local group = vim.api.nvim_create_augroup("WarpConfig", { clear = true })
        vim.api.nvim_create_autocmd("FileType", {
            group = group,
            pattern = "warp-list",
            callback = function(event)
                vim.keymap.set("n", "<C-t>", function()
                    local index = vim.api.nvim_win_get_cursor(0)[1]
                    local cwd = vim.fn.getcwd()
                    warp.show_list()
                    vim.cmd("tab split")
                    if vim.fn.getcwd() ~= cwd then
                        vim.cmd.tcd(vim.fn.fnameescape(cwd))
                    end
                    warp.goto_index(index)
                end, { buf = event.buf, desc = "Open Warp item in new tab" })
            end,
        })
    end,
}
