local M = {}

local function ancestor_file(predicate, dir)
    return vim.fs.find(predicate, { path = dir, upward = true, type = "file" })[1]
end

local function run(argv, cwd)
    if vim.fn.executable(argv[1]) ~= 1 then
        vim.notify(argv[1] .. " is not on PATH. See README.md prerequisites.", vim.log.levels.WARN)
        return
    end
    if vim.bo.modified then vim.cmd.write() end
    require("standalone.terminal").run(argv, cwd)
end

local function node_task(package_file, action)
    local ok, package = pcall(vim.json.decode, table.concat(vim.fn.readfile(package_file), "\n"))
    if not ok or type(package) ~= "table" then
        vim.notify("Cannot read " .. package_file, vim.log.levels.ERROR)
        return
    end
    local scripts = package.scripts or {}
    local root = vim.fs.dirname(package_file)
    local manager = (package.packageManager or ""):match("^(%w+)@")
    if not manager then
        local lock = ancestor_file({ "pnpm-lock.yaml", "yarn.lock", "bun.lock", "bun.lockb", "package-lock.json" }, root)
        local name = lock and vim.fs.basename(lock) or ""
        manager = ({ ["pnpm-lock.yaml"] = "pnpm", ["yarn.lock"] = "yarn", ["bun.lock"] = "bun", ["bun.lockb"] = "bun" })[name] or "npm"
    end
    if not vim.tbl_contains({ "npm", "pnpm", "yarn", "bun" }, manager) then manager = "npm" end
    if vim.fn.has("win32") == 1 and manager ~= "bun" then manager = manager .. ".cmd" end
    local names = vim.tbl_keys(scripts)
    table.sort(names)
    if #names == 0 then
        vim.notify("No scripts in " .. package_file, vim.log.levels.WARN)
        return
    end
    local default = action == "build" and "build" or (scripts.dev and "dev" or "start")
    local function choose(name)
        if name then run({ manager, "run", name }, root) end
    end
    if scripts[default] then choose(default) else vim.ui.select(names, { prompt = "Run project script:" }, choose) end
end

function M.execute(action)
    local file = vim.api.nvim_buf_get_name(0)
    local dir = file ~= "" and vim.fs.dirname(file) or vim.fn.getcwd()
    local ft = vim.bo.filetype
    if ft == "cs" then
        local project = ancestor_file(function(name) return name:match("%.csproj$") ~= nil end, dir)
        local root = project and vim.fs.dirname(project) or vim.fn.getcwd()
        local argv = { "dotnet", action }
        if project then
            if action == "run" then table.insert(argv, "--project") end
            table.insert(argv, project)
        end
        run(argv, root)
    elseif ft == "go" or ft == "gomod" or ft == "gowork" then
        local module = ancestor_file("go.mod", dir)
        if not module then
            vim.notify("Open a file inside a Go module (go.mod) before building/running.", vim.log.levels.WARN)
            return
        end
        run({ "go", action, action == "build" and "./..." or "." }, action == "build" and vim.fs.dirname(module) or dir)
    else
        local package = ancestor_file("package.json", dir)
        if package then
            node_task(package, action)
        else
            vim.notify("Build/run supports C# projects, Go modules, and package.json scripts.", vim.log.levels.INFO)
        end
    end
end

function M.setup()
    vim.api.nvim_create_user_command("ProjectBuild", function() M.execute("build") end, { desc = "Build current project" })
    vim.api.nvim_create_user_command("ProjectRun", function() M.execute("run") end, { desc = "Run current project" })
    vim.keymap.set("n", "<leader>pb", "<cmd>ProjectBuild<CR>", { desc = "Build project" })
    vim.keymap.set("n", "<leader>pr", "<cmd>ProjectRun<CR>", { desc = "Run project" })
end

return M
