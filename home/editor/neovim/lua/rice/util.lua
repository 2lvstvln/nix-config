local M = {}

function M.late() require("rice.late") end

function M.tb(name)
  return function(opts)
    M.late()
    require("telescope.builtin")[name](opts)
  end
end

return M
