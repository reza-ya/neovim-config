-- Uses temporary fixtures; requires the configured Mason tools and .NET 10 SDK.
-- On Windows run with a TTY: headless ConPTY output bypasses terminal buffers.
-- nvim -i NONE -c "lua dofile('scripts/check-languages.lua')"
vim.opt.more = false
local messages = {}
local function report(message)
    table.insert(messages, message)
    if vim.env.NVIM_CHECK_LOG then vim.fn.writefile(messages, vim.env.NVIM_CHECK_LOG) else print(message) end
end
local root = vim.fn.tempname() .. "-nvim-validation"
local function write(path, lines)
    vim.fn.mkdir(vim.fs.dirname(path), "p")
    vim.fn.writefile(type(lines) == "table" and lines or { lines }, path)
end
local function open(path)
    vim.cmd.stopinsert()
    vim.cmd("edit " .. vim.fn.fnameescape(path))
    return vim.api.nvim_get_current_buf()
end
local function attached(buf, name)
    assert(vim.wait(45000, function()
        for _, client in ipairs(vim.lsp.get_clients({ bufnr = buf, name = name })) do
            if client.initialized then return true end
        end
        return false
    end, 100), name .. " did not attach to " .. vim.api.nvim_buf_get_name(buf))
    report("PASS: " .. name .. " attached to " .. vim.bo[buf].filetype)
end
local function task_ok()
    local buf = require("standalone.terminal").current
    assert(buf, "Task did not create a terminal")
    assert(vim.wait(60000, function() return vim.b[buf].task_exit_code ~= nil end, 100), "Task timed out")
    -- ConPTY can deliver its final screen update after the process-exit callback.
    vim.wait(300)
    local output = table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, false), "\n")
    assert(vim.b[buf].task_exit_code == 0, "Task failed:\n" .. output)
    return output
end

local function check()
    report("Validation fixtures: " .. root)
    local frontend = root .. "/frontend 'quoted path"
    write(frontend .. "/package.json", vim.json.encode({
        name = "nvim-config-check", private = true,
        scripts = { build = [[node -e "console.log('NVIM_TASK_OK')"]] },
    }))
    write(frontend .. "/tsconfig.json", '{"compilerOptions":{"strict":true,"jsx":"preserve","noEmit":true},"include":["*.ts","*.tsx"]}')
    write(frontend .. "/.prettierrc.json", '{"singleQuote":true,"semi":false,"tabWidth":2}')
    write(frontend .. "/index.ts", 'const answer: number = "wrong";')
    local ts = open(frontend .. "/index.ts")
    attached(ts, "ts_ls")
    assert(vim.wait(20000, function() return #vim.diagnostic.get(ts, { severity = vim.diagnostic.severity.ERROR }) > 0 end, 100),
        "TypeScript did not report the intentional type error")

    vim.api.nvim_buf_set_lines(ts, 0, -1, false, { 'const message="hello";' })
    local err
    require("conform").format({ async = false, timeout_ms = 10000, lsp_format = "fallback" }, function(e) err = e end)
    assert(not err, vim.inspect(err))
    assert(vim.api.nvim_buf_get_lines(ts, 0, 1, false)[1] == "const message = 'hello'", "Prettier ignored project rules")
    vim.cmd.write()
    report("PASS: TypeScript diagnostics and project-specific manual Prettier formatting")
    require("standalone.tasks").execute("build")
    local output = task_ok()
    assert(output:find("NVIM_TASK_OK", 1, true), "Frontend task output missing: " .. vim.inspect(output))
    report("PASS: frontend build script in a path containing spaces and an apostrophe")

    write(frontend .. "/App.tsx", "export const App = () => <main>Hello</main>;")
    attached(open(frontend .. "/App.tsx"), "ts_ls")
    for _, fixture in ipairs({
        { "index.html", "<!doctype html><html><body>Hello</body></html>", "html" },
        { "style.css", "body { color: red; }", "cssls" },
        { "data.json", '{"ok":true}', "jsonls" },
    }) do
        write(frontend .. "/" .. fixture[1], fixture[2])
        attached(open(frontend .. "/" .. fixture[1]), fixture[3])
    end

    local csroot = root .. "/csharp"
    write(csroot .. "/Check.csproj", '<Project Sdk="Microsoft.NET.Sdk"><PropertyGroup><OutputType>Exe</OutputType><TargetFramework>net10.0</TargetFramework><ImplicitUsings>enable</ImplicitUsings></PropertyGroup></Project>')
    write(csroot .. "/NuGet.Config", '<configuration><packageSources><clear /></packageSources></configuration>')
    write(csroot .. "/Program.cs", 'Console.WriteLine("NVIM_CSHARP_OK");')
    local cs = open(csroot .. "/Program.cs")
    attached(cs, "roslyn")
    assert(vim.fn.executable(require("roslyn.utils").get_roslyn_lsp_path()) == 1, "Roslyn executable is missing")
    require("standalone.tasks").execute("build")
    task_ok()
    report("PASS: C# project build")

    local mdpath = root .. "/notes.md"
    write(mdpath, { "# Markdown", "", "- [x] Ready", "", "| Name | State |", "| --- | --- |", "| Editor | Ready |" })
    local md = open(mdpath)
    require("render-markdown").enable()
    assert(vim.treesitter.get_parser(md, "markdown"):parse()[1], "Markdown parser did not parse")
    assert(require("lazy.core.config").plugins["render-markdown.nvim"]._.loaded, "Markdown renderer did not load")
    report("PASS: Markdown parser and renderer startup")
    if vim.fn.executable("go") ~= 1 then
        report("SKIP: Go LSP/build/format integration needs the Go SDK (parser verified separately)")
    else
        local goroot = root .. "/go"
        write(goroot .. "/go.mod", "module example.com/nvimcheck\n\ngo 1.23")
        write(goroot .. "/main.go", { "package main", 'import "fmt"', 'func main(){fmt.Println("NVIM_GO_OK")}' })
        local go = open(goroot .. "/main.go")
        attached(go, "gopls")
        local format_error
        require("conform").format({ async = false, timeout_ms = 10000 }, function(e) format_error = e end)
        assert(not format_error, vim.inspect(format_error))
        vim.cmd.write()
        require("standalone.tasks").execute("build")
        task_ok()
        report("PASS: Go server, formatting, and module build")
    end
end

local ok, err = xpcall(check, debug.traceback)
for _, client in ipairs(vim.lsp.get_clients()) do client:stop(true) end
if not ok then
    report(err)
    vim.cmd("cquit 1")
else
    report("PASS: language integration checks")
    vim.cmd("qa!")
end
