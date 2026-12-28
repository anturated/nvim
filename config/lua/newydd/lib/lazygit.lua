-- glue for lazygit's "edit file" so it opens in the current tab instead of a new one.
-- fixes :q closing the new tab instead of... nvim, which visually does nothing the way this config is set up.
local M = {}

local function is_float(win)
  return vim.api.nvim_win_get_config(win).relative ~= ""
end

-- called by lazygit via --remote-expr right before it asks us to :drop a file
-- quits lazygit and moves focus out of its float into a regular window
function M.leave()
  local win = vim.api.nvim_get_current_win()
  local buf = vim.api.nvim_win_get_buf(win)

  -- lazygit is busy running the edit command, so this q gets handled once it returns
  if vim.bo[buf].buftype == "terminal" then
    pcall(vim.fn.chansend, vim.bo[buf].channel, "q")
  end

  if is_float(win) then
    vim.cmd("stopinsert")
    vim.cmd("wincmd p")
    -- previous window could be another float (or the same one), pick any normal window
    if is_float(vim.api.nvim_get_current_win()) then
      for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
        if not is_float(w) then
          vim.api.nvim_set_current_win(w)
          break
        end
      end
    end
  end

  return ""
end

-- note: it runs these through $SHELL which may be bash or fish or god knows
-- so keep it simple with the &&
local leave = [[nvim --server "$NVIM" --remote-expr "v:lua.require'newydd.lib.lazygit'.leave()"]]
local remote = [[nvim --server "$NVIM" --remote ]]

M.os = {
  edit = leave .. " && " .. remote .. "{{filename}}",
  editAtLine = leave
    .. " && "
    .. remote
    .. "{{filename}}"
    .. [[ && nvim --server "$NVIM" --remote-expr "execute('{{line}}')"]],
  openDirInEditor = leave .. " && " .. remote .. "{{dir}}",
}

return M
