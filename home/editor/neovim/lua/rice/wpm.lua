local M = {}

local window = 30
local stamps, head, tail = {}, 1, 0

local function now() return vim.uv.hrtime() / 1e9 end

function M.setup()
  vim.api.nvim_create_autocmd("InsertCharPre", {
    group = vim.api.nvim_create_augroup("rice_wpm", { clear = true }),
    callback = function()
      tail = tail + 1
      stamps[tail] = now()
    end,
  })
end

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

return M
