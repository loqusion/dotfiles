-- Compute the job count in Lua so 'makeprg' contains no shell-specific
-- substitution syntax (e.g. `$(nproc)` in POSIX shells vs `(nproc)` in fish).
local jobs = vim.uv.available_parallelism()
local make = vim.fn.has("mac") == 1 and "gmake" or "make"

vim.opt_local.makeprg = ("%s -j%d"):format(make, jobs)
