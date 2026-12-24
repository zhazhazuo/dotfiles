local M = {}

M._last = nil

function M.extract_fences(lines)
  local fences = {}
  local current = nil

  for i, line in ipairs(lines) do
    if current == nil and line:lower():match("^%s*```mermaid%s*$") then
      current = { body = {}, start_line = i }
    elseif current ~= nil and line:match("^%s*```%s*$") then
      current.source = table.concat(current.body, "\n") .. (#current.body > 0 and "\n" or "")
      current.body = nil
      current.end_line = i
      table.insert(fences, current)
      current = nil
    elseif current ~= nil then
      table.insert(current.body, line)
    end
  end

  return fences
end

function M.pick_index(fences, cursor_line)
  for i, fence in ipairs(fences) do
    if cursor_line >= fence.start_line and cursor_line <= fence.end_line then
      return i
    end
  end

  local best = 1
  local best_start = -1
  for i, fence in ipairs(fences) do
    if fence.start_line <= cursor_line and fence.start_line > best_start then
      best = i
      best_start = fence.start_line
    end
  end

  return best
end

function M.build_payload(opts)
  opts = opts or {}
  local lines = opts.lines or vim.api.nvim_buf_get_lines(0, 0, -1, false)
  local ext = opts.ext or vim.fn.expand("%:e") or ""
  local fences
  local index

  if ext:lower() == "mmd" then
    fences = {
      {
        source = table.concat(lines, "\n") .. (#lines > 0 and "\n" or ""),
        start_line = 1,
        end_line = math.max(1, #lines),
      },
    }
    index = 1
  else
    fences = M.extract_fences(lines)
    if #fences == 0 then
      return nil, "No closed mermaid fence in current buffer"
    end
    local cursor_line = opts.cursor_line or vim.api.nvim_win_get_cursor(0)[1]
    index = opts.index or M.pick_index(fences, cursor_line)
    index = math.max(1, math.min(index, #fences))
  end

  local title = opts.title or vim.fn.expand("%:t")
  if title == "" then
    title = "[scratch]"
  end

  local file_path
  if opts.file_path ~= nil then
    file_path = opts.file_path
  elseif opts.name ~= nil and opts.name ~= "" then
    file_path = vim.fn.fnamemodify(opts.name, ":p")
  else
    local bufname = vim.api.nvim_buf_get_name(0)
    if bufname ~= "" then
      file_path = vim.fn.fnamemodify(bufname, ":p")
    end
  end

  local modified
  if opts.modified ~= nil then
    modified = (opts.modified == true)
  else
    modified = (vim.bo.modified == true)
  end

  return {
    title = title,
    file_path = file_path,
    theme = opts.theme or "dark",
    index = index,
    modified = modified,
    fences = fences,
  }
end

local function resolve_launcher(opts)
  if opts.launcher and opts.launcher ~= "" then
    return opts.launcher
  end
  if vim.env.REX_MERMAID_PREVIEW_BIN and vim.env.REX_MERMAID_PREVIEW_BIN ~= "" then
    return vim.env.REX_MERMAID_PREVIEW_BIN
  end
  return vim.fn.expand("~") .. "/.local/bin/rex-mermaid-preview"
end

function M.open(opts)
  opts = opts or {}
  local payload, err = M.build_payload(opts)
  if not payload then
    vim.notify(err, vim.log.levels.INFO, { title = "Pele preview" })
    return nil
  end

  local launcher = resolve_launcher(opts)
  if vim.fn.executable(launcher) ~= 1 then
    vim.notify("Pele launcher is not executable: " .. launcher, vim.log.levels.WARN, { title = "Pele preview" })
    return nil
  end

  local tmpfile = vim.fn.tempname() .. ".json"
  vim.fn.writefile({ vim.json.encode(payload) }, tmpfile)

  vim.system({ launcher, "--json", tmpfile }, { text = true }, function(obj)
    vim.schedule(function()
      vim.fn.delete(tmpfile)
      if obj.code == 0 then
        local ok, decoded = pcall(vim.json.decode, obj.stdout or "")
        if ok and type(decoded) == "table" and type(decoded.session_id) == "string" and type(decoded.layer_id) == "string" then
          M._last = { session_id = decoded.session_id, layer_id = decoded.layer_id }
          return
        end
        M._last = nil
        return
      end
      M._last = nil
      vim.notify("Pele float failed: " .. tostring(obj.stderr or obj.code), vim.log.levels.WARN, { title = "Pele preview" })
    end)
  end)

  return payload
end

local function resolve_rex_bin()
  if vim.env.REX_CLOSE_REX_BIN and vim.env.REX_CLOSE_REX_BIN ~= "" then
    return vim.env.REX_CLOSE_REX_BIN
  end
  if vim.env.REX_BIN_DIR and vim.env.REX_BIN_DIR ~= "" then
    return vim.env.REX_BIN_DIR .. "/rex"
  end
  return vim.fn.exepath("rex")
end

function M.toggle()
  if M._last and type(M._last.session_id) == "string" and type(M._last.layer_id) == "string" then
    local rex_bin = resolve_rex_bin()
    local body_tmp = vim.fn.tempname() .. ".json"
    local body = vim.json.encode({ session_id = M._last.session_id, layer_id = M._last.layer_id })
    vim.fn.writefile({ body }, body_tmp)

    local args = { rex_bin }
    if vim.env.REX_SERVER and vim.env.REX_SERVER ~= "" then
      table.insert(args, "-S")
      table.insert(args, vim.env.REX_SERVER)
    end
    table.insert(args, "api")
    table.insert(args, "call")
    table.insert(args, "session.close_layer")
    table.insert(args, "@" .. body_tmp)

    vim.system(args, { text = true }, function()
      vim.schedule(function()
        vim.fn.delete(body_tmp)
        M._last = nil
      end)
    end)

    return true
  end

  return M.open()
end

return M
