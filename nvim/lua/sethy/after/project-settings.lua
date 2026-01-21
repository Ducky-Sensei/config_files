local project_root = vim.fn.getcwd()

if project_root:match("Phoenix") then
	vim.opt.tabstop = 2
	vim.opt.shiftwidth = 2
end
