return {
    {
        "nvim-mini/mini.icons",
        main = "mini.icons",
        lazy = false,
        priority = 1100,
        opts = {},
        config = function(_, opts)
            local icons = require("mini.icons")
            icons.setup(opts)
            -- Lualine, Differ, Warp and other consumers can keep using the
            -- devicons API without installing a second icon provider.
            icons.mock_nvim_web_devicons()
        end,
    },
}
