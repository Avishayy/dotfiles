-- Edit the ```mermaid block under the cursor in its own buffer (filetype=mermaid),
-- so mermaid.nvim's commands (:MermaidPreview, :MermaidFormat, ...) work on it.
-- :w in that buffer writes the block back into the markdown file.

local ns = vim.api.nvim_create_namespace("mermaid_block")

local function find_block(buf)
  local row = vim.api.nvim_win_get_cursor(0)[1] - 1
  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  local start
  for i = row, 0, -1 do
    local l = lines[i + 1]
    if l:match("^%s*```%s*mermaid") then
      start = i
      break
    elseif l:match("^%s*```") and i ~= row then
      return nil
    end
  end
  if not start then
    return nil
  end
  for i = start + 1, #lines - 1 do
    if lines[i + 1]:match("^%s*```%s*$") then
      return start, i
    end
  end
end

local function edit_block()
  local md_buf = vim.api.nvim_get_current_buf()
  local s, e = find_block(md_buf)
  if not s then
    vim.notify("No ```mermaid block under cursor", vim.log.levels.WARN)
    return
  end

  -- extmarks on the fences track the block if the markdown buffer changes meanwhile
  local open_mark = vim.api.nvim_buf_set_extmark(md_buf, ns, s, 0, {})
  local close_mark = vim.api.nvim_buf_set_extmark(md_buf, ns, e, 0, {})

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_name(buf, ("mermaid://%s:%d"):format(vim.api.nvim_buf_get_name(md_buf), s + 1))
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, vim.api.nvim_buf_get_lines(md_buf, s + 1, e, false))
  vim.bo[buf].buftype = "acwrite"
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].modified = false

  vim.api.nvim_create_autocmd("BufWriteCmd", {
    buffer = buf,
    callback = function()
      if not vim.api.nvim_buf_is_valid(md_buf) then
        vim.notify("Source markdown buffer is gone", vim.log.levels.ERROR)
        return
      end
      local os_ = vim.api.nvim_buf_get_extmark_by_id(md_buf, ns, open_mark, {})[1]
      local cs = vim.api.nvim_buf_get_extmark_by_id(md_buf, ns, close_mark, {})[1]
      vim.api.nvim_buf_set_lines(md_buf, os_ + 1, cs, false, vim.api.nvim_buf_get_lines(buf, 0, -1, false))
      vim.bo[buf].modified = false
      vim.notify("Mermaid block written back (markdown buffer not saved)")
    end,
  })
  vim.api.nvim_create_autocmd("BufWipeout", {
    buffer = buf,
    callback = function()
      if vim.api.nvim_buf_is_valid(md_buf) then
        vim.api.nvim_buf_del_extmark(md_buf, ns, open_mark)
        vim.api.nvim_buf_del_extmark(md_buf, ns, close_mark)
      end
    end,
  })

  vim.cmd("split")
  vim.api.nvim_win_set_buf(0, buf)
  vim.bo[buf].filetype = "mermaid"
end

vim.api.nvim_buf_create_user_command(0, "MermaidEditBlock", edit_block, { desc = "Edit mermaid block in a split" })
vim.keymap.set("n", "<leader>M", edit_block, { buffer = true, desc = "Edit mermaid block under cursor" })
