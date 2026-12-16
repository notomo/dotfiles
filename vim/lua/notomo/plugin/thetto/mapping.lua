local function action(action_name, execute_opts)
  return function()
    require("thetto.util.action").execute(action_name, {}, execute_opts)
  end
end

local function action_with_fallback(action_names, execute_opts)
  return function()
    require("thetto.util.action").execute_with_fallback(action_names, {}, execute_opts)
  end
end

local function thetto_starter(source_name, fields, opts)
  return function()
    require("thetto").start(require("thetto.util.source").by_name(source_name, fields), opts)
  end
end

local function call_consumer(action_name, opts)
  return function()
    return require("thetto").call_consumer(action_name, opts)
  end
end

local function quit()
  return function()
    return require("thetto").quit()
  end
end

local function call_consumer_key(prev, action_name, next)
  return ([[%s<Cmd>lua require("thetto").call_consumer(%q)<CR>%s]]):format(prev, action_name, next)
end

vim.keymap.set("n", "[finder]<CR>", function()
  require("thetto").resume()
end)

vim.keymap.set("n", "[finder]n", function()
  local action_name = vim.wo.diff and "compare_open" or nil
  require("thetto").resume({
    item_cursor_factory = require("thetto.util.item_cursor").offset(1),
    consumer_factory = require("thetto.util.consumer").immediate({
      is_valid = function(item)
        return item.kind_name ~= "git/status/message"
      end,
      action_name = action_name,
    }),
  })
end)
vim.keymap.set("n", "[finder]N", function()
  local action_name = vim.wo.diff and "compare_open" or nil
  require("thetto").resume({
    item_cursor_factory = require("thetto.util.item_cursor").offset(-1),
    consumer_factory = require("thetto.util.consumer").immediate({
      is_valid = function(item)
        return item.kind_name ~= "git/status/message"
      end,
      action_name = action_name,
    }),
  })
end)

local thetto_group = vim.api.nvim_create_augroup("notomo.thetto.mapping", {})
vim.api.nvim_create_autocmd({ "FileType" }, {
  group = thetto_group,
  pattern = { "thetto" },
  callback = function()
    vim.keymap.set("n", "<2-LeftMouse>", action(), { buf = 0, silent = true })
    vim.keymap.set("n", "<2-LeftMouse>", action(), { buf = 0, silent = true })
    vim.keymap.set("n", "<RightMouse>", [[<Nop>]], { buf = 0 })
    vim.keymap.set("n", "<RightDrag>", [[<Nop>]], { buf = 0 })
    vim.keymap.set("n", "<C-w>", quit(), { buf = 0, nowait = true })

    vim.keymap.set("n", "dd", call_consumer_key("", "move_to_input", "<Cmd>silent delete _<CR>"), { buf = 0 })
    vim.keymap.set("n", "cc", call_consumer_key("<ESC>", "move_to_input", "<Cmd>silent delete _<CR>"), { buf = 0 })

    vim.keymap.set("n", "i", call_consumer("move_to_input"), { buf = 0 })
    vim.keymap.set("n", "I", call_consumer_key("", "move_to_input", "<Home>"), { buf = 0 })
    vim.keymap.set("n", "a", call_consumer("move_to_input"), { buf = 0 })
    vim.keymap.set("n", "A", call_consumer_key("", "move_to_input", "<End>"), { buf = 0 })

    vim.keymap.set("n", "q", quit(), { buf = 0, nowait = true })
    vim.keymap.set("n", "M", call_consumer("increase_display_limit"), { buf = 0 })

    vim.keymap.set("n", "<CR>", action(), { buf = 0 })
    vim.keymap.set("n", "o", action("open"), { buf = 0 })
    vim.keymap.set("n", "sv", action("vsplit_open"), { buf = 0 })
    vim.keymap.set("n", "t<Space>", action("tab_open"), { buf = 0 })
    vim.keymap.set("n", "fo", action("directory_open"), { buf = 0 })
    vim.keymap.set("n", "fi", action("directory_tab_open"), { buf = 0 })
    vim.keymap.set("n", "ff", action_with_fallback({ "list_children", "list_siblings" }), { buf = 0 })
    vim.keymap.set("n", "F", action("list_parents"), { buf = 0 })
    vim.keymap.set("n", "yy", action("yank"), { buf = 0 })
    vim.keymap.set("n", "D", action("debug_print", { quit = false }), { buf = 0 })
    vim.keymap.set("n", "rn", action("rename"), { buf = 0 })
    vim.keymap.set("n", "O", action("search"), { buf = 0 })
    vim.keymap.set("n", "T", action("terminal"), { buf = 0 })

    vim.keymap.set("n", "rp", action("unionbuf"), { buf = 0 })
    vim.keymap.set("n", "<Leader>rP", function()
      action("unionbuf", {
        action_opts = {
          convert = function(item)
            local bufnr = vim.fn.bufadd(item.path)
            vim.fn.bufload(bufnr)
            local s, e =
              require("notomo.lib.treesitter").get_expanded_row_range(bufnr, item.range.s.row, item.range.s.column)
            return {
              bufnr = bufnr,
              start_row = s,
              end_row = e,
            }
          end,
        },
      })
    end, { buf = 0 })

    vim.keymap.set("n", "j", [[line('.') == line('$') ? 'gg' : 'j']], { buf = 0, expr = true, silent = true })
    vim.keymap.set("n", "k", [[line('.') == 1 ? 'G' : 'k']], { buf = 0, expr = true, silent = true })

    vim.keymap.set("n", "<Tab>", thetto_starter("thetto/action"), { buf = 0 })
    vim.keymap.set("n", "[finder]<CR>", function()
      require("thetto").resume({ offset = 1 })
    end, { buf = 0 })
    vim.keymap.set("n", "[finder]n", function()
      require("thetto").resume({ offset = 1 })
    end, { buf = 0 })
    vim.keymap.set("n", "[finder]N", function()
      require("thetto").resume({ offset = -1 })
    end, { buf = 0 })

    vim.keymap.set("n", "sm", call_consumer_key("", "toggle_selection", "<Down>"), { buf = 0 })
    vim.keymap.set("x", "sm", call_consumer_key("", "toggle_selection", "<ESC>"), { buf = 0 })
    vim.keymap.set("n", "sa", call_consumer_key("", "toggle_all_selection", ""), { buf = 0 })
  end,
})

vim.api.nvim_create_autocmd({ "FileType" }, {
  group = thetto_group,
  pattern = { "thetto-inputter" },
  callback = function()
    vim.keymap.set("n", "<CR>", action(), { buf = 0 })
    vim.keymap.set("i", "<CR>", function()
      action()()
      vim.cmd.stopinsert()
    end, { buf = 0 })
    vim.keymap.set("n", "o", action("open"), { buf = 0 })
    vim.keymap.set("n", "O", action_with_fallback({ "search", "open" }), { buf = 0 })
    vim.keymap.set("n", "sv", action("vsplit_open"), { buf = 0 })
    vim.keymap.set("n", "t<Space>", action("tab_open"), { buf = 0 })

    vim.keymap.set("i", "jq", [[<Cmd>lua require("thetto").quit()<CR><Cmd>stopinsert<CR>]], { buf = 0 })
    vim.keymap.set("n", "q", quit(), { buf = 0 })

    vim.keymap.set("n", "j", call_consumer("move_to_list"), { buf = 0 })
    vim.keymap.set("n", "J", [[line('.') == line('$') ? 'gg' : 'j']], { buf = 0, silent = true, expr = true })
    vim.keymap.set("n", "k", [[line('.') == 1 ? 'G' : 'k']], { buf = 0, expr = true })
    vim.keymap.set("n", "K", [[line('.') == 1 ? 'G' : 'k']], { buf = 0, expr = true })

    vim.keymap.set("i", "<C-p>", call_consumer("recall_history", 1), { buf = 0 })
    vim.keymap.set("i", "<C-n>", call_consumer("recall_history", -1), { buf = 0 })

    vim.keymap.set("i", "<C-u>", function()
      require("notomo.lib.edit").delete_prev()
    end, { buf = 0 })

    vim.keymap.set("n", "[finder]<CR>", function()
      require("thetto").resume({ offset = 1 })
    end, { buf = 0 })

    vim.keymap.set("i", "<Tab>", function()
      local item = require("thetto").get()[1]
      if not item then
        return
      end

      vim.api.nvim_set_current_line(item.value .. " ")

      local last_column = vim.fn.col("$")
      local row = vim.api.nvim_win_get_cursor(0)[1]
      vim.api.nvim_win_set_cursor(0, { row, last_column })
    end, { buf = 0 })
  end,
})

local source_specific = {
  ["git/log"] = function(list_bufnr)
    vim.keymap.set("n", "yr", function()
      require("notomo.lib.edit").yank(require("thetto").get()[1].commit_hash)
    end, { buf = list_bufnr })
    vim.keymap.set("n", "yf", function()
      local short_commit_hash = require("thetto").get()[1].commit_hash
      local commit_hash = vim.fn.systemlist({ "git", "rev-parse", short_commit_hash })[1]
      require("notomo.lib.edit").yank(commit_hash)
    end, { buf = list_bufnr })
    vim.keymap.set("n", "yR", function()
      require("notomo.lib.github").yank_revision_with_repo(require("thetto").get()[1].commit_hash)
    end, { buf = list_bufnr })
    vim.keymap.set("n", "ym", function()
      require("notomo.lib.git.repository").yank_commit_message(require("thetto").get()[1].commit_hash)
    end, { buf = list_bufnr })
    vim.keymap.set("n", "yu", function()
      require("notomo.lib.github").yank_commit_url(require("thetto").get()[1].commit_hash)
    end, { buf = list_bufnr })
    vim.keymap.set("n", "ch", action("checkout"), { buf = list_bufnr })
    vim.keymap.set("n", "D", action("diff"), { buf = list_bufnr })
    vim.keymap.set("n", "RS", action("reset", { quit = false }), { buf = list_bufnr })
    vim.keymap.set("n", "F", action("fixup", { quit = false }), { buf = list_bufnr })
    vim.keymap.set("n", "rw", action("reword", { quit = false }), { buf = list_bufnr })
    vim.keymap.set("n", "I", action("rebase_interactively"), { buf = list_bufnr })
    vim.keymap.set("n", "fl", action("list_change_to"), { buf = list_bufnr })
  end,
  ["git/file_log"] = function(list_bufnr)
    vim.keymap.set("n", "yr", function()
      require("notomo.lib.edit").yank(require("thetto").get()[1].commit_hash)
    end, { buf = list_bufnr })
    vim.keymap.set("n", "yR", function()
      require("notomo.lib.github").yank_revision_with_repo(require("thetto").get()[1].commit_hash)
    end, { buf = list_bufnr })
    vim.keymap.set("n", "ym", function()
      require("notomo.lib.git.repository").yank_commit_message(require("thetto").get()[1].commit_hash)
    end, { buf = list_bufnr })
    vim.keymap.set("n", "yu", function()
      require("notomo.lib.github").yank_commit_url(require("thetto").get()[1].commit_hash)
    end, { buf = list_bufnr })
    vim.keymap.set("n", "ch", action("checkout"), { buf = list_bufnr })
    vim.keymap.set("n", "D", action("diff"), { buf = list_bufnr })
    vim.keymap.set("n", "fl", action("list_change_to"), { buf = list_bufnr })
  end,
  ["git/change"] = function(list_bufnr)
    vim.keymap.set("n", "dd", action("compare", { quit = true }), { buf = list_bufnr })
  end,
  ["git/branch"] = function(list_bufnr)
    vim.keymap.set("n", "C", action("create"), { buf = list_bufnr })
    vim.keymap.set("n", "yr", function()
      require("notomo.lib.edit").yank(require("thetto").get()[1].commit_hash)
    end, { buf = list_bufnr })
  end,
  ["git/status"] = function(list_bufnr)
    local function action_without_message(action_name, execute_opts)
      return function()
        local items, metadata = require("thetto").get()
        local filtered = vim
          .iter(items)
          :filter(function(item)
            return item.kind_name ~= "git/status/message"
          end)
          :totable()
        require("thetto.util.action").execute(action_name, {}, execute_opts, function()
          return filtered, metadata
        end)
        require("misclib.visual_mode").leave()
      end
    end

    vim.keymap.set(
      { "n", "x" },
      "[git]a",
      action_without_message("toggle_stage", { quit = false }),
      { buf = list_bufnr }
    )
    vim.keymap.set({ "n", "x" }, "U", action_without_message("discard", { quit = false }), { buf = list_bufnr })
    vim.keymap.set({ "n", "x" }, "S", action("stash", { quit = false }), { buf = list_bufnr })
    vim.keymap.set("n", "cc", action("commit"), { buf = list_bufnr })
    vim.keymap.set("n", "ca", action("commit_amend"), { buf = list_bufnr })
    vim.keymap.set("n", "dd", action("compare", { quit = true }), { buf = list_bufnr })
    vim.keymap.set("n", "D", action("diff"), { buf = list_bufnr })

    local function move(flag, fallback_key)
      local _, column = unpack(vim.api.nvim_win_get_cursor(0))
      vim.cmd.normal({ args = { "0" }, bang = true })
      local result = vim.fn.search("^    ", flag)
      if result == 0 then
        vim.cmd.normal({ args = { fallback_key }, bang = true })
      end
      vim.cmd.nohlsearch()
      vim.api.nvim_win_set_cursor(0, { vim.fn.line("."), column })
    end
    vim.keymap.set("n", "j", function()
      move("w", "j")
    end, { buf = list_bufnr })
    vim.keymap.set("n", "k", function()
      move("bw", "k")
    end, { buf = list_bufnr })
  end,
  ["git/stash"] = function(list_bufnr)
    vim.keymap.set("n", "pop", action("pop"), { buf = list_bufnr })
    vim.keymap.set("n", "AP", action("apply"), { buf = list_bufnr })
  end,
  ["cmd/make/target"] = function(list_bufnr)
    vim.keymap.set("n", "P", action("dry_run"), { buf = list_bufnr })
    vim.keymap.set("n", "O", action("execute_reusable"), { buf = list_bufnr })
  end,
}
vim.api.nvim_create_autocmd({ "User" }, {
  group = thetto_group,
  pattern = { "ThettoOpened" },
  callback = function(args)
    local f = source_specific[args.data.source_name]
    if f then
      f(args.data.list_bufnr)
    end
  end,
})

vim.keymap.set("n", "[finder]R", thetto_starter("vim/runtimepath"))
vim.keymap.set("n", "<Space>usf", thetto_starter("file/recursive/all"))
vim.keymap.set(
  "n",
  "[finder]f",
  thetto_starter("file/in_dir", {
    cwd = function()
      if vim.bo.buftype == "" then
        return vim.fn.expand("%:p:h")
      end
      return "."
    end,
  })
)
vim.keymap.set("n", "[finder]h", thetto_starter("vim/help"))

vim.keymap.set("n", "[finder]l", thetto_starter("vim/line"))
vim.keymap.set("n", "[finder]L", function()
  local row_range = require("notomo.lib.treesitter").get_current_function_range()
  if type(row_range) == "string" then
    local err = row_range
    error(err)
  end
  thetto_starter("vim/line", {
    opts = {
      start_row = row_range[1],
      end_row = row_range[2] + 1,
    },
  })()
end)

vim.keymap.set("n", "[finder]a", function()
  require("thetto").start(require("thetto.util.source").merge({
    require("thetto.util.source").by_name("aliaser"),
    require("thetto.util.source").by_name("thetto/source"),
    require("thetto.util.source").by_name("vim/command"),
    require("thetto.util.source").by_name("cmdhndlr/runner"),
    require("thetto.util.source").by_name("vim/substitute"),
  }))
end)

vim.keymap.set("n", "[finder]b", thetto_starter("url/bookmark"))
vim.keymap.set("n", "[finder]p", function()
  require("thetto").start(require("thetto.util.source").merge({
    require("thetto.util.source").by_name("plugin"),
    require("thetto.util.source").by_name("file/bookmark"),
  }))
end)
vim.keymap.set("n", "[finder]e", thetto_starter("emoji"))
vim.keymap.set("n", "[finder]O", thetto_starter("vim/option"))
vim.keymap.set("n", "[finder]H", thetto_starter("vim/highlight_group"))
vim.keymap.set("n", "[finder]B", thetto_starter("vim/buffer"))
vim.keymap.set("n", "[finder]E", thetto_starter("env/variable"))
vim.keymap.set("n", "[finder]z", thetto_starter("cmd/zsh/history"))
vim.keymap.set("n", "[finder]J", thetto_starter("vim/jump"))
vim.keymap.set("n", "[finder]q", thetto_starter("cmd/jq"))
vim.keymap.set("n", "[finder]P", thetto_starter("cmd/procs"))
vim.keymap.set("n", "[finder]A", thetto_starter("vim/autocmd"))
vim.keymap.set("n", "[finder]s", thetto_starter("thetto/source"))
vim.keymap.set("n", "[finder]m", thetto_starter("listdefined/keymap"))
vim.keymap.set("n", "[finder]o", thetto_starter("cmd/ctags"))
vim.keymap.set("x", "[finder]s", thetto_starter("vim/substitute"))
vim.keymap.set("n", "[finder];", thetto_starter("vim/filetype", { actions = { default_action = "open_scratch" } }))

vim.keymap.set(
  "n",
  "[exec]gr",
  thetto_starter("vim/lsp/references", {
    consumer_opts = {
      ui = {
        insert = false,
      },
    },
  })
)

vim.keymap.set("n", "[finder]gP", thetto_starter("github/pull_request"))
vim.keymap.set("n", "[finder]gp", function()
  thetto_starter("github/pull_request", { opts = { url = vim.fn.expand("<cWORD>") } })()
end)
vim.keymap.set("n", "[finder]gi", function()
  thetto_starter("github/issue", { opts = { url = vim.fn.expand("<cWORD>") } })()
end)
vim.keymap.set("n", "[finder]gI", thetto_starter("github/issue_template"))

vim.keymap.set("n", "[file]f", function()
  require("thetto").start(require("thetto.util.source").by_name("file/alter"), {
    consumer_factory = require("thetto.util.consumer").immediate(),
  })
end)

vim.keymap.set("n", "[file]l", function()
  require("thetto").start(require("thetto.util.source").by_name("file/alter"), {
    actions = { default_action = "tab_open" },
    consumer_factory = require("thetto.util.consumer").immediate(),
  })
end)

vim.keymap.set("n", "[file]t", function()
  require("thetto").start(
    require("thetto.util.source").by_name("file/alter", {
      opts = {
        allow_new = true,
      },
    }),
    {
      consumer_factory = require("thetto.util.consumer").immediate(),
    }
  )
end)

vim.keymap.set("n", "[finder]T", function()
  require("thetto").start(require("thetto.util.source").by_name("vim/terminal", {
    cwd = require("thetto.util.cwd").project(),
  }))
end)
--- @return {cwd:string,envs:string[]}?
local parse_claude_terminal = function(bufnr)
  local name = vim.api.nvim_buf_get_name(bufnr)
  local cwd, cmd = name:match("^term://(.-)//%d+:(.*)$")
  if not cwd then
    return nil
  end
  local args = vim.split(vim.trim(cmd), "%s+")
  local envs = vim.list_slice(args, 1, #args - 1)
  local all_env = vim.iter(envs):all(function(arg)
    return arg:match("^[%a_][%w_]*=") ~= nil
  end)
  local program = args[#args]
  if not all_env or not (program == "claude" or program:match("/claude$")) then
    return nil
  end
  return {
    cwd = vim.fs.normalize(cwd),
    envs = envs,
  }
end
--- @return string?
local claude_terminal_cwd = function(bufnr)
  local parsed = parse_claude_terminal(bufnr)
  return parsed and parsed.cwd
end
vim.keymap.set("n", "[term]n", function()
  require("thetto.util.source").start_by_name("vim/terminal", {
    modify_pipeline = require("thetto.util.pipeline").append({
      require("thetto.util.sorter").field_by_name("bufnr", true),
      require("thetto.util.filter").item(function(item)
        if claude_terminal_cwd(item.bufnr) then
          return false
        end
        return vim.bo[item.bufnr].filetype ~= "cmdhndlr"
      end),
    }),
    consumer_opts = {
      ui = {
        insert = false,
      },
    },
  }, {
    consumer_factory = require("thetto.util.consumer").immediate({ action_name = "tab_drop" }),
  })
end)
vim.keymap.set("n", "[term]N", function()
  local current = vim.api.nvim_get_current_buf()
  local current_cwd = claude_terminal_cwd(current)
  local current_git_root = current_cwd and vim.fs.root(current_cwd, ".git")
  if current_git_root then
    local bufnrs = vim
      .iter(vim.api.nvim_list_bufs())
      :filter(function(bufnr)
        if not vim.api.nvim_buf_is_loaded(bufnr) then
          return false
        end
        local cwd = claude_terminal_cwd(bufnr)
        return cwd ~= nil and vim.startswith(cwd, current_git_root)
      end)
      :totable()
    local next_bufnr = vim.iter(bufnrs):find(function(bufnr)
      return bufnr > current
    end) or bufnrs[1]
    if next_bufnr == current then
      return
    end
    vim.cmd.buffer(next_bufnr)
    return
  end

  local git_root = vim.fs.root(0, ".git")
  if not git_root then
    return
  end

  local task = require("thetto.util.source").start_by_name("vim/terminal", {
    modify_pipeline = require("thetto.util.pipeline").append({
      require("thetto.util.sorter").field_by_name("bufnr", true),
      require("thetto.util.filter").item(function(item)
        local cwd = claude_terminal_cwd(item.bufnr)
        return cwd ~= nil and vim.startswith(cwd, git_root)
      end),
    }),
    consumer_opts = {
      ui = {
        insert = false,
      },
    },
  }, {
    consumer_factory = require("thetto.util.consumer").immediate({ action_name = "tab_drop" }),
  })
  --- @async
  --- @return nil
  local open_claude = function()
    local result = vim.async.await(task)
    if not result or #result > 0 then
      return
    end

    vim.cmd.tabedit()
    vim.fn.jobstart({ "claude" }, {
      cwd = git_root,
      term = true,
    })
  end
  require("notomo.lib.async").run(open_claude)
end)
vim.keymap.set("n", "[term]M", function()
  local git_root = vim.fs.root(0, ".git")
  if not git_root then
    return
  end

  vim.cmd.tabedit()
  vim.fn.jobstart({ "claude" }, {
    cwd = git_root,
    term = true,
  })
end)

vim.keymap.set("n", "[term]R", function()
  local bufnr = vim.api.nvim_get_current_buf()
  local parsed = parse_claude_terminal(bufnr)
  if not parsed then
    return
  end

  vim.cmd.enew()
  local cmd = #parsed.envs > 0 and table.concat(vim.list_extend(vim.list_slice(parsed.envs), { "claude" }), " ")
    or { "claude" }
  vim.fn.jobstart(cmd, {
    cwd = parsed.cwd,
    term = true,
  })
  vim.api.nvim_buf_delete(bufnr, { force = true })
end)

vim.keymap.set("n", "[finder]M", function()
  require("thetto.util.source").start_by_name("vim/modified_buffer", {}, {
    consumer_factory = require("thetto.util.consumer").immediate({ action_name = "tab_drop" }),
  })
end)

vim.keymap.set("n", "[exec]cv", thetto_starter("vim/execute", { opts = { cmd = "version" } }))

vim.keymap.set("n", "<Space>ur", function()
  require("thetto").start(require("thetto.util.source").by_name("file/mru", {
    cwd = require("thetto.util.cwd").project(),
  }))
end)

vim.keymap.set("n", "<Space>usd", thetto_starter("file/directory/recursive"))
vim.keymap.set("n", "[finder]r", function()
  require("thetto").start(require("thetto.util.source").by_name("file/directory/recursive", {
    cwd = require("thetto.util.cwd").project(),
  }))
end)

local ls_opts = {}
if vim.fn.has("win32") == 1 then
  ls_opts = {
    get_command = function()
      return { "git", "ls-files", "--full-name" }
    end,
    to_absolute = function(cwd, path)
      return vim.fs.joinpath(cwd, path)
    end,
  }
end
vim.keymap.set("n", "<Space>usg", function()
  require("thetto").start(require("thetto.util.source").by_name("file/recursive", {
    cwd = require("thetto.util.cwd").project(),
    opts = ls_opts,
  }))
end)
vim.keymap.set(
  "n",
  "[finder]v",
  thetto_starter("file/recursive", {
    cwd = "$DOTFILES",
    opts = ls_opts,
  })
)

vim.keymap.set("n", "[keyword]gg", function()
  thetto_starter("file/grep", {
    cwd = require("thetto.util.cwd").project(),
    get_pattern = function()
      return vim.fn.expand("<cword>")
    end,
  })()
end)
vim.keymap.set("n", "[finder]gl", thetto_starter("file/grep"), { silent = true })
vim.keymap.set("n", "[finder]G", function()
  require("thetto").start(
    require("thetto.util.source").by_name("file/grep", {
      cwd = require("thetto.util.cwd").project(),
    }),
    {
      pipeline_stages_factory = require("thetto.util.pipeline").merge({
        require("thetto.util.pipeline").apply_source(),
        require("thetto.util.pipeline").prepend({
          require("thetto.util.filter").by_name("source_input"),
        }),
      }),
    }
  )
end)
vim.keymap.set("n", "[finder]gL", function()
  require("thetto").start(require("thetto.util.source").by_name("file/grep"), {
    pipeline_stages_factory = require("thetto.util.pipeline").merge({
      require("thetto.util.pipeline").apply_source(),
      require("thetto.util.pipeline").prepend({
        require("thetto.util.filter").by_name("source_input"),
      }),
    }),
  })
end)
vim.keymap.set(
  "n",
  "[finder]go",
  thetto_starter("file/directory/recursive", { cwd = "$GOPATH/src", opts = { max_depth = 3 } })
)

vim.keymap.set("n", "[keyword]n", function()
  vim.lsp.buf.clear_references()
  vim.lsp.buf.document_highlight()

  local current_row = vim.fn.line(".")
  local path = vim.api.nvim_buf_get_name(0)
  require("thetto").start(require("thetto.util.source").by_name("vim/lsp/references", {
    item_cursor_factory = require("thetto.util.item_cursor").search(function(item)
      return item.path == path and item.row == current_row
    end),
    actions = {
      default_action = "open",
    },
    consumer_opts = {
      ui = {
        insert = false,
      },
    },
    filter = require("thetto.util.source").filter(function(item)
      return item.path == path
    end),
  }))
end)

local function get_paths(cwd)
  local regex = vim.regex([[\v(_spec.lua|_test.go)$]])
  return vim
    .iter(vim.fs.find(function(name)
      return regex:match_str(name) ~= nil
    end, {
      type = "file",
      limit = math.huge,
      path = cwd,
    }))
    :filter(function(path)
      return path:find("%.shared") == nil
    end)
    :totable()
end
vim.keymap.set(
  "n",
  "[finder]tl",
  thetto_starter("test", {
    opts = {
      get_paths = get_paths,
    },
  })
)
vim.keymap.set("n", "[finder]tL", function()
  thetto_starter("test", {
    cwd = require("thetto.util.cwd").project(),
    opts = {
      get_paths = get_paths,
    },
  })()
end)
vim.keymap.set("n", "[finder]to", thetto_starter("test"))

vim.keymap.set("n", "[exec],", function()
  if require("cmdhndlr").get("normal_runner/make/make").working_dir_marker() then
    local current_row = vim.fn.line(".")
    local path = vim.api.nvim_buf_get_name(0)
    require("thetto").start(require("thetto.util.source").by_name("cmd/make/target"), {
      item_cursor_factory = function(all_items)
        for i = 1, #all_items, 1 do
          local a = all_items[i]
          local b = all_items[i + 1] or { path = path, row = math.huge }
          if a.path == path and b.path == path and a.row <= current_row and current_row < b.row then
            return { row = i }
          end
        end
        return { row = 0 }
      end,
    })
    return
  end
  require("thetto.util.source").start_by_name("cmd/npm/script", {
    cwd = require("thetto.util.cwd").project(),
  })
end)

vim.keymap.set("n", "[finder]d", thetto_starter("vim/diagnostic"))
vim.keymap.set("n", "[finder]D", function()
  thetto_starter("vim/diagnostic", {
    cwd = require("thetto.util.cwd").project(),
    opts = { args = {} },
  })()
end)
vim.keymap.set("n", "<Space>qn", function()
  require("thetto.util.source").go_to_next("vim/diagnostic")
end)
vim.keymap.set("n", "<Space>qp", function()
  require("thetto.util.source").go_to_previous("vim/diagnostic")
end)

vim.keymap.set("n", "[git]dl", thetto_starter("git/deleted_file"))
vim.keymap.set("n", "[finder]gt", thetto_starter("git/tag"))
vim.keymap.set("n", "[finder]gT", thetto_starter("git/tag", { opts = { merged = true } }))
vim.keymap.set("n", "[git]ll", thetto_starter("git/log"))
vim.keymap.set("n", "[git]fl", thetto_starter("git/file_log"))
vim.keymap.set("n", "[finder]gd", thetto_starter("git/diff"))
vim.keymap.set("n", "[finder]gr", thetto_starter("git/diff", { opts = { expr = "%:p" } }))
vim.keymap.set("n", "[git]xl", thetto_starter("git/stash"))
vim.keymap.set("n", "[git]xs", function()
  local git_root, err = require("thetto.util.git").root()
  if err then
    return require("notomo.lib.message").warn(err)
  end
  require("thetto.util.git").create_stash(git_root)
end)

vim.keymap.set("n", "[finder]ga", function()
  require("thetto").start(require("thetto.util.source").by_name("git/branch", {
    modify_pipeline = require("thetto.util.pipeline").append({
      require("thetto.util.sorter").field_length_by_name("value"),
    }),
    consumer_opts = {
      ui = {
        insert = true,
      },
    },
  }))
end)

vim.keymap.set("n", "[finder]gA", function()
  require("thetto").start(require("thetto.util.source").by_name("git/branch", {
    actions = {
      opts = {
        checkout = { track = true },
      },
    },
    opts = { all = true },
    modify_pipeline = require("thetto.util.pipeline").append({
      require("thetto.util.sorter").field_length_by_name("value"),
    }),
    consumer_opts = {
      ui = {
        insert = true,
      },
    },
  }))
end)

vim.keymap.set("n", "[git]b", function()
  require("thetto").start(require("thetto.util.source").by_name("git/branch"), {
    item_cursor_factory = require("thetto.util.item_cursor").search(function(item)
      return item.is_current_branch
    end),
  })
end)

vim.keymap.set("n", "[git]s", function()
  local path = vim.api.nvim_buf_get_name(0)
  require("thetto").start(require("thetto.util.source").by_name("git/status"), {
    item_cursor_factory = function(all_items)
      local item_cursor = require("thetto.util.item_cursor").search(function(item)
        return item.path == path
      end)(all_items)
      if item_cursor.row then
        return item_cursor
      end

      return require("thetto.util.item_cursor").search(function(item)
        return item.path ~= nil
      end)(all_items)
    end,
  })
end)
vim.keymap.set("n", "[git]B", function()
  local row = vim.fn.line(".")
  require("thetto").start(
    require("thetto.util.source").by_name("git/blame", {
      consumer_opts = {
        ui = {
          insert = false,
          display_limit = row + 100,
        },
      },
    }),
    {
      item_cursor_factory = require("thetto.util.item_cursor").search(function(item)
        return item.row == row
      end),
    }
  )
end)

vim.keymap.set("n", "[git]D", function()
  local git_root, err = require("thetto.util.git").root()
  if err then
    return require("notomo.lib.message").warn(err)
  end
  local bufnr = require("thetto.util.git").diff_buffer()
  --- @async
  --- @return nil
  local open_diff = function()
    require("thetto.util.git").diff(git_root, bufnr)
    require("thetto.lib.buffer").open_scratch_tab()
    vim.cmd.buffer(bufnr)
  end
  require("notomo.lib.async").run(open_diff)
end)
vim.keymap.set("n", "[git]dd", function()
  local git_root, err = require("thetto.util.git").root()
  if err then
    return require("notomo.lib.message").warn(err)
  end
  local path = vim.api.nvim_buf_get_name(0)
  local original_cursor = vim.api.nvim_win_get_cursor(0)
  --- @async
  --- @return nil
  local compare = function()
    require("thetto.util.git").compare(git_root, path, "HEAD", path)
    vim.api.nvim_win_set_cursor(0, original_cursor)
  end
  require("notomo.lib.async").run(compare)
end)

vim.keymap.set("n", "[git]j", function()
  if vim.wo.diff then
    vim.api.nvim_feedkeys(vim.keycode("]c"), "m", true)
    return
  end
  require("thetto.util.source").go_to_next("git/diff", {
    fields = { opts = { expr = "%:p" } },
  })
end)

vim.keymap.set("n", "[git]k", function()
  if vim.wo.diff then
    vim.api.nvim_feedkeys(vim.keycode("[c"), "m", true)
    return
  end
  require("thetto.util.source").go_to_previous("git/diff", {
    fields = { opts = { expr = "%:p" } },
  })
end)

vim.keymap.set("i", "[main_input]o", function()
  if require("notomo.lib.snippet").can_expand() then
    vim.api.nvim_feedkeys(vim.keycode("<Cmd>lua require('notomo.lib.snippet').expand_cword()<CR>"), "n", true)
    return
  end

  if vim.fn.pumvisible() == 1 then
    if vim.fn.complete_info({ "selected" }).selected ~= -1 then
      vim.api.nvim_feedkeys(vim.keycode("<C-y>"), "m", true)
      return
    end

    vim.schedule(function()
      return vim.api.nvim_feedkeys(vim.keycode("<C-y>"), "m", true)
    end)
    vim.api.nvim_feedkeys(vim.keycode("<C-n>"), "m", true)
    return
  end

  if vim.fn.pumvisible() == 0 then
    vim.schedule(function()
      require("thetto.util.completion").trigger({
        require("thetto.util.source").by_name("vim/lsp/completion"),
      }, {
        kind_priorities = {
          Field = 100001,
          Property = 100000,
        },
      })
    end)
    return
  end
end)

vim.keymap.set({ "i", "s" }, "<Tab>", function()
  if vim.snippet.active({ direction = 1 }) then
    vim.api.nvim_feedkeys(vim.keycode("<Cmd>lua vim.snippet.jump(1)<CR>"), "n", true)
    return ""
  end
  if vim.snippet.active({ direction = -1 }) then
    vim.api.nvim_feedkeys(vim.keycode("<Cmd>lua vim.snippet.jump(-1)<CR>"), "n", true)
    return ""
  end

  if vim.fn.pumvisible() == 1 then
    return vim.api.nvim_eval([["\<C-n>"]])
  end
  return vim.api.nvim_eval([["\<Tab>"]])
end, { expr = true, remap = true })

vim.keymap.set({ "i" }, "[main_input];", function()
  require("thetto.util.completion").trigger({
    require("thetto.util.source").by_name("vim/lsp/completion"),
  }, {
    kind_priorities = {
      Field = 100001,
      Property = 100000,
    },
  })
end)

vim.keymap.set({ "n", "x" }, "gJ", function()
  require("thetto.util.source").go_to_next("vim/cursor_column")
end)
vim.keymap.set({ "n", "x" }, "gK", function()
  require("thetto.util.source").go_to_previous("vim/cursor_column")
end)
