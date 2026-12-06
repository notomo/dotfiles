vim.keymap.set("n", "<RightMouse>", [[<LeftMouse><Cmd>lua require("piemenu").start("lsp")<CR>]])
vim.keymap.set("x", "<RightMouse>", function()
  require("piemenu").start("lsp")
end)

local group = vim.api.nvim_create_augroup("notomo.piemenu", {})
vim.api.nvim_create_autocmd({ "FileType" }, {
  group = group,
  pattern = { "piemenu" },
  callback = function()
    vim.o.mousemoveevent = true
    vim.keymap.set("n", "<MouseMove>", function()
      require("piemenu").highlight()
    end, { buf = 0 })
    vim.api.nvim_create_autocmd({ "BufWipeout" }, {
      buf = 0,
      once = true,
      callback = function()
        vim.o.mousemoveevent = false
      end,
    })
    vim.keymap.set("n", "<LeftDrag>", function()
      require("piemenu").highlight()
    end, { buf = 0 })
    vim.keymap.set("n", "<LeftRelease>", function()
      require("piemenu").finish()
    end, { buf = 0 })
    vim.keymap.set("n", "<RightMouse>", function()
      require("piemenu").cancel()
    end, { buf = 0 })
    vim.keymap.set("x", "<RightMouse>", function()
      require("piemenu").cancel()
    end, { buf = 0 })
    vim.keymap.set("n", "q", function()
      require("piemenu").cancel()
    end, { nowait = true, buf = 0 })
    vim.keymap.set("n", "<C-w>", function()
      require("piemenu").cancel()
    end, { nowait = true, buf = 0 })
  end,
})
