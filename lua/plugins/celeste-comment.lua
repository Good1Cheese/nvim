return {
    "celeste3z/celeste_comment.nvim",
    main = "celeste_comment",
    event = { "BufReadPre", "BufNewFile", "VeryLazy" },
    opts = {
        mappings = {
            line_toggle_cur = { "gcc", "<A-/>" },
            line_toggle_visual = { "gc", "<A-/>" },
            line_toggle_insert = "<A-/>",
            line_add_below = "gco",
            line_add_above = "gcO",
            line_add_eol = "gcA",
        },
    },
}
