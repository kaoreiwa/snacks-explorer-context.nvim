local M = {}

---@class snacks_explorer_context.Config
---@field max_lines? integer
---@field cursor_overlap? "scroll" | "shrink"
---@field highlight? string

local function attach_on_show(opts, on_show)
  local max_lines = opts.max_lines or 6
  local cursor_overlap = opts.cursor_overlap or "scroll"
  local highlight = opts.highlight or "NormalFloat"

  return function(picker)
    if on_show then
      on_show(picker)
    end
    if max_lines == 0 or picker.closed then
      return
    end

    local context_ns = vim.api.nvim_create_namespace("SnacksExplorerContext")
    local context_win
    local function close_context()
      if context_win and vim.api.nvim_win_is_valid(context_win) then
        vim.api.nvim_win_close(context_win, true)
      end
      context_win = nil
    end
    picker.list.win:on("WinClosed", close_context, { win = true })

    local function update_context(list)
      local first = list.visible[1]
      if list.reverse or not first or not first.parent then
        close_context()
        return
      end

      -- Show the ancestors of the first uncovered row without hiding the cursor.
      local cursor, top = list.cursor, list.top
      local visible = list.visible
      local can_scroll = cursor_overlap == "scroll" and not list.target
      local limit = math.min(max_lines, #visible - 1)
      if not can_scroll then
        limit = math.min(limit, list:idx2row(cursor) - 1)
      end
      local parents = {}
      for height = limit, 1, -1 do
        local context_top = can_scroll and math.min(top, cursor - height) or top
        local item = visible[height + 1]
        if context_top < top then
          local first_at_top = list:get(context_top)
          item = first_at_top and first_at_top.parent and list:get(context_top + height)
        end
        local parent = item and item.parent
        parents = {}
        while parent and #parents < height do
          table.insert(parents, 1, parent)
          parent = parent.parent
        end
        -- Use fewer rows where the tree becomes shallower.
        if #parents == height then
          if context_top < top then
            -- Adjust the viewport after rendering, keeping the selected item.
            vim.schedule(function()
              if
                not picker.closed
                and list.win:win_valid()
                and not list.target
                and list.visible == visible
                and list.cursor == cursor
                and list.top == top
              then
                list:view(cursor, context_top)
              end
            end)
            return
          end
          break
        end
      end
      if #parents == 0 then
        close_context()
        return
      end

      local lines = {}
      local highlights = {}
      for i, parent in ipairs(parents) do
        local text, extmarks = list:format(parent)
        lines[i] = text:gsub("\n", " ")
        highlights[i] = extmarks
      end
      local win = list.win.win
      local width = vim.api.nvim_win_get_width(win)
      if not context_win or not vim.api.nvim_win_is_valid(context_win) then
        local buf = vim.api.nvim_create_buf(false, true)
        vim.bo[buf].bufhidden = "wipe"
        context_win = vim.api.nvim_open_win(buf, false, {
          relative = "win",
          win = win,
          row = 0,
          col = 0,
          width = width,
          height = #lines,
          style = "minimal",
          border = "none",
          focusable = false,
          mouse = false,
          noautocmd = true,
        })
        vim.wo[context_win].wrap = false
        vim.wo[context_win].winhighlight = "NormalFloat:" .. highlight
      elseif vim.api.nvim_win_get_width(context_win) ~= width or vim.api.nvim_win_get_height(context_win) ~= #lines then
        vim.api.nvim_win_set_config(context_win, { width = width, height = #lines })
      end
      local buf = vim.api.nvim_win_get_buf(context_win)
      if not vim.deep_equal(vim.api.nvim_buf_get_lines(buf, 0, -1, false), lines) then
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
      end
      vim.api.nvim_buf_clear_namespace(buf, context_ns, 0, -1)
      for i, extmarks in ipairs(highlights) do
        for _, extmark in ipairs(extmarks) do
          local col = extmark.col
          extmark.col = nil
          extmark.row = nil
          extmark.field = nil
          vim.api.nvim_buf_set_extmark(buf, context_ns, i - 1, col, extmark)
        end
      end
    end

    local update_cursorline = picker.list.update_cursorline
    picker.list.update_cursorline = function(list)
      update_cursorline(list)
      if list.win:win_valid() then
        update_context(list)
      end
    end
    picker.list:update_cursorline()
  end
end

---Add context to the configured Snacks explorer source.
---@param explorer snacks.picker.explorer.Config
---@param opts? snacks_explorer_context.Config
function M.configure(explorer, opts)
  opts = opts or {}
  local config = explorer.config or require("snacks.picker.config.sources").explorer.config
  explorer.config = function(resolved)
    resolved = config(resolved) or resolved
    resolved.on_show = attach_on_show(opts, resolved.on_show)
    return resolved
  end
end

---@param opts? snacks_explorer_context.Config
function M.setup(opts)
  local picker = require("snacks").config.picker
  picker.sources = picker.sources or {}
  picker.sources.explorer = picker.sources.explorer or {}
  M.configure(picker.sources.explorer, opts)
end

return M
