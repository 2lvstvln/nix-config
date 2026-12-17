local M = {}

local window = 30
local stamps, head, tail = {}, 1, 0
local timer

local function now() return vim.uv.hrtime() / 1e9 end

-- rate over the last 30s, the 5s floor stops a short burst from spiking
function M.value()
  local t = now()
  while head <= tail and stamps[head] < t - window do
    stamps[head] = nil
    head = head + 1
  end
  local count = tail - head + 1
  if count < 2 then return 0 end
  local span = math.max(t - stamps[head], 5)
  return math.floor(count / 5 / (span / 60))
end

local function refresh()
  local ok, lualine = pcall(require, "lualine")
  if ok then lualine.refresh({ place = { "statusline" } }) end
end

-- the timer only runs while there is something to decay, then it stops itself
local function start_timer()
  if timer then return end
  timer = vim.uv.new_timer()
  timer:start(1000, 1000, vim.schedule_wrap(function()
    refresh()
    if M.value() == 0 and timer then
      timer:stop()
      timer:close()
      timer = nil
    end
  end))
end

function M.setup()
  vim.api.nvim_create_autocmd("InsertCharPre", {
    group = vim.api.nvim_create_augroup("rice_wpm", { clear = true }),
    callback = function()
      tail = tail + 1
      stamps[tail] = now()
      start_timer()
    end,
  })
end

return M
