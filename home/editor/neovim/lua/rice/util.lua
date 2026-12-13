local M = {}

-- loads the heavy plugins once, repeat calls are cheap because require() is cached
function M.late() require("rice.late") end

-- lazy picker: telescope loads only when the key is pressed
function M.tb(name)
  return function(opts)
    M.late()
    require("telescope.builtin")[name](opts)
  end
end

return M
