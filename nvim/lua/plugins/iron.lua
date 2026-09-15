-- iron.nvim: send code from the buffer to a live REPL.
--
-- The VS Code habit this replaces: select a block, run it, then poke at the
-- variables it produced. Here the REPL is a real IPython session in a split, so
-- the state persists between sends and you can type into it directly --
-- tab-completion, `obj?` introspection and %timeit all come for free, which an
-- inline cell output does not give you.
--
-- Deliberately not a notebook. molten-nvim is the closer analogue to VS Code's
-- interactive window, but it needs pynvim and a Jupyter kernel, and its inline
-- images cannot render in Windows Terminal (no kitty graphics protocol, no
-- ImageMagick passthrough) -- so the one thing it buys over a REPL does not
-- work here anyway. Plots open in a normal window from either.

return {
    "Vigemus/iron.nvim",

    -- Only needed once you actually run something.
    cmd = { "IronRepl", "IronFocus", "IronRestart", "IronHide" },
    keys = {
        { "<leader>rr", "<cmd>IronRepl<cr>",    desc = "REPL: toggle" },
        { "<leader>rf", "<cmd>IronFocus<cr>",   desc = "REPL: focus" },
        { "<leader>rR", "<cmd>IronRestart<cr>", desc = "REPL: restart" },
        -- The send mappings below are registered by iron itself, but they are
        -- listed here so lazy.nvim loads the plugin when they are first pressed.
        { "<leader>r", mode = "v", desc = "REPL: send selection" },
        { "<leader>rl", desc = "REPL: send line" },
        { "<leader>ra", desc = "REPL: send file" },
    },

    config = function()
        local iron = require("iron.core")
        local view = require("iron.view")
        local common = require("iron.fts.common")

        -- Prefer IPython: it handles pasted multi-line blocks properly and has
        -- the introspection that makes this worth doing at all. Fall back to a
        -- bare python -i so the mapping still does something useful on a machine
        -- where IPython was never installed.
        local python_cmd = vim.fn.executable("ipython") == 1
            and { "ipython", "--no-autoindent" }
            or { "python", "-i" }

        iron.setup({
            config = {
                -- Keep the REPL even if the source buffer is closed.
                scratch_repl = true,

                repl_definition = {
                    python = {
                        command = python_cmd,
                        -- Wrap sent text in bracketed paste. Without it IPython
                        -- applies its own auto-indent to each line as it
                        -- arrives, so any indented block -- a function body, a
                        -- for loop -- arrives mangled with runaway indentation.
                        format = common.bracketed_paste_python,
                    },
                    sh = { command = { "bash" } },
                    lua = { command = { "nvim", "-l", "-" } },
                },

                -- Vertical split on the right, 40% wide. Keeps the code on the
                -- left where you are reading it.
                repl_open_cmd = view.split.vertical.botright(0.4),
            },

            keymaps = {
                -- Visual mode: the one you will use most.
                visual_send = "<leader>r",

                send_line = "<leader>rl",
                send_file = "<leader>ra",
                -- Operator-pending: <leader>rc then a motion, e.g. rcip for
                -- "send this paragraph".
                send_motion = "<leader>rc",

                cr = "<leader>r<cr>",
                interrupt = "<leader>r<space>",
                exit = "<leader>rq",
                clear = "<leader>rx",
            },

            -- Blank lines inside a selection terminate a block early in a REPL,
            -- so drop them on the way through.
            ignore_blank_lines = true,
        })
    end,
}
