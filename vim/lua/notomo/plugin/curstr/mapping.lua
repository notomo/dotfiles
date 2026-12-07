vim.keymap.set("n", "[keyword]fo", function()
  require("curstr").execute("openable", { action = "open" })
end, { silent = true })
vim.keymap.set("n", "[exec]k", function()
  require("curstr").execute("openable", { action = "open" })
end, { silent = true })
vim.keymap.set("n", "[keyword]ft", function()
  require("curstr").execute("openable", { action = "tab_open" })
end, { silent = true })
vim.keymap.set("n", "[keyword]fv", function()
  require("curstr").execute("openable", { action = "vertical_open" })
end, { silent = true })
vim.keymap.set("n", "[keyword]fh", function()
  require("curstr").execute("openable", { action = "horizontal_open" })
end, { silent = true })
vim.keymap.set("n", "[edit]s", function()
  local cmd = require("curstr").operator("togglable") .. "$"
  vim.cmd.normal({ args = { cmd }, bang = true })
end)
vim.keymap.set("n", "[edit]k", function()
  local cmd = require("curstr").operator("snake_kebab") .. "$"
  vim.cmd.normal({ args = { cmd }, bang = true })
end)
vim.keymap.set("n", "<Space>rj", function()
  local cmd = require("curstr").operator("print", { action = "append" }) .. "$"
  vim.cmd.normal({ args = { cmd }, bang = true })
end)
vim.keymap.set("n", "[edit]J", function()
  vim.ui.input({
    prompt = "Separator: ",
  }, function(separator)
    local cmd = require("curstr").operator("range", { action = "join", action_opts = { separator = separator } }) .. "G"
    vim.cmd.normal({ args = { cmd }, bang = true })
  end)
end)
vim.keymap.set("x", "[edit]J", function()
  vim.ui.input({
    prompt = "Separator: ",
  }, function(separator)
    vim.cmd.normal({ args = { "gv" }, bang = true })

    local cmd = require("curstr").operator("range", {
      action = "join",
      action_opts = {
        separator = separator,
        offset = math.abs(vim.fn.line("v") - vim.fn.line(".")),
      },
    })
    vim.cmd.normal({ args = { cmd }, bang = true })
  end)
end)

vim.keymap.set({ "x", "o" }, "ag", function()
  require("curstr").execute("vim/line/around")
end)
vim.keymap.set({ "x", "o" }, "ij", function()
  require("curstr").execute("vim/surrounded/inner")
end)
vim.keymap.set({ "x", "o" }, "aj", function()
  require("curstr").execute("vim/surrounded/around")
end)
vim.keymap.set({ "x", "o" }, "i/", function()
  require("curstr").execute("vim/surrounded/inner", {
    source_opts = {
      targets = {
        { s = [=[/[^/]]=], e = [=[[^/]\?\zs/]=], single_line = true },
      },
    },
  })
end)
vim.keymap.set({ "x", "o" }, "ix", function()
  require("curstr").execute("vim/surrounded/inner", {
    source_opts = {
      targets = {
        { s = [=[\*[^*]]=], e = [=[[^*]\?\zs\*]=], single_line = true },
      },
    },
  })
end)
