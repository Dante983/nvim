-- ESP-IDF helpers for Neovim.
-- Run Neovim from an ESP-IDF-enabled terminal so `idf.py` is on PATH.

local M = {}

local function project_root()
	local dir = vim.fn.expand("%:p:h")
	if dir == "" or dir == "." then
		dir = vim.fn.getcwd()
	end

	while dir and dir ~= "" do
		local cmake = dir .. "/CMakeLists.txt"
		if vim.fn.filereadable(cmake) == 1 then
			local text = table.concat(vim.fn.readfile(cmake), "\n")
			if text:match("project%.cmake") then
				return dir
			end
		end

		local parent = vim.fs.dirname(dir)
		if parent == dir then
			break
		end
		dir = parent
	end

	vim.notify(
		"Couldn't find an ESP-IDF project CMakeLists.txt. Open a project file or run Neovim from the project directory.",
		vim.log.levels.ERROR
	)
end

local function run_idf(args)
	if vim.fn.executable("idf.py") ~= 1 then
		vim.notify(
			"`idf.py` isn't on PATH. Start Neovim from an ESP-IDF-enabled terminal.",
			vim.log.levels.ERROR
		)
		return
	end

	local cwd = project_root()
	if not cwd then
		return
	end

	vim.cmd("botright 15split")
	local buf = vim.api.nvim_get_current_buf()
	vim.fn.termopen(vim.list_extend({ "idf.py" }, args), { cwd = cwd })
	vim.b[buf].esp32_terminal = true
	vim.cmd("startinsert")
end

function M.setup()
	vim.api.nvim_create_user_command("ESP32Build", function()
		run_idf({ "build" })
	end, { desc = "Build ESP-IDF project" })

	vim.api.nvim_create_user_command("ESP32Flash", function()
		run_idf({ "flash" })
	end, { desc = "Build and flash ESP32" })

	vim.api.nvim_create_user_command("ESP32Monitor", function()
		run_idf({ "monitor" })
	end, { desc = "Open ESP32 serial monitor" })

	vim.api.nvim_create_user_command("ESP32Menuconfig", function()
		run_idf({ "menuconfig" })
	end, { desc = "Configure ESP-IDF project" })
end

return M
