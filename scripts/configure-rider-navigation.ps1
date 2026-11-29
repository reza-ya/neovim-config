$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$installation = 'C:\Program Files\JetBrains\JetBrains Rider 2026.2.3.1'
$configuration = 'C:\Users\rezaa\AppData\Roaming\JetBrains\Rider2026.2'
function Read-JarXml($jar, $entry) {
    $zip = [IO.Compression.ZipFile]::OpenRead($jar)
    try {
        $reader = [IO.StreamReader]::new($zip.GetEntry($entry).Open())
        try { return [xml]$reader.ReadToEnd() } finally { $reader.Dispose() }
    } finally { $zip.Dispose() }
}
$base = Read-JarXml (Join-Path $installation 'lib\intellij.platform.ide.impl.jar') 'keymaps/$default.xml'
$vscodeJar = Get-ChildItem (Join-Path $installation 'plugins\keymap-vscode\lib') -Filter '*.jar' | Select-Object -First 1
$vscode = Read-JarXml $vscodeJar.FullName 'keymaps/VSCode.xml'
$effective = @{}
foreach ($scheme in @($base, $vscode)) {
    foreach ($action in $scheme.keymap.action) { $effective[$action.id] = $action }
}
$result = [xml]'<keymap version="1" name="Neovim Navigation" parent="VSCode" />'
$reserved = @('ctrl h', 'ctrl j', 'ctrl k', 'ctrl l')
$targets = @{ ActivateProjectToolWindow = @('ctrl h'); ActivateTerminalToolWindow = @('ctrl j'); FocusEditor = @('ctrl k', 'ctrl l') }
$ids = @($effective.Keys) + @($targets.Keys) | Sort-Object -Unique
foreach ($id in $ids) {
    $original = $effective[$id]
    $conflicts = @($original.'keyboard-shortcut' | Where-Object { $_ -and $_.'first-keystroke'.ToLower() -in $reserved })
    if ($conflicts.Count -eq 0 -and -not $targets.ContainsKey($id)) { continue }
    $action = $result.CreateElement('action')
    $action.SetAttribute('id', $id)
    if ($original) {
        foreach ($shortcut in $original.ChildNodes) {
            if ($shortcut.NodeType -ne 'Element') { continue }
            if ($shortcut.Name -eq 'keyboard-shortcut' -and $shortcut.'first-keystroke'.ToLower() -in $reserved) { continue }
            $null = $action.AppendChild($result.ImportNode($shortcut, $true))
        }
    }
    foreach ($key in $targets[$id]) {
        $shortcut = $result.CreateElement('keyboard-shortcut')
        $shortcut.SetAttribute('first-keystroke', $key)
        $null = $action.AppendChild($shortcut)
    }
    $null = $result.keymap.AppendChild($action)
}
$keymaps = Join-Path $configuration 'keymaps'
New-Item -ItemType Directory -Path $keymaps -Force | Out-Null
$keymapPath = Join-Path $keymaps 'Neovim Navigation.xml'
if (Test-Path -LiteralPath $keymapPath) { Copy-Item -LiteralPath $keymapPath -Destination ($keymapPath + '.bak') -Force }
$result.Save($keymapPath)
$optionsPath = Join-Path $configuration 'options\keymap.xml'
if (Test-Path -LiteralPath $optionsPath) {
    Copy-Item -LiteralPath $optionsPath -Destination ($optionsPath + '.before-neovim.bak') -Force
    $options = [xml][IO.File]::ReadAllText($optionsPath)
} else { $options = [xml]'<application />' }
$component = $options.SelectSingleNode('/application/component[@name="KeymapManager"]')
if (-not $component) {
    $component = $options.CreateElement('component')
    $component.SetAttribute('name', 'KeymapManager')
    $null = $options.DocumentElement.AppendChild($component)
}
$active = $component.SelectSingleNode('active_keymap')
if (-not $active) { $active = $options.CreateElement('active_keymap'); $null = $component.AppendChild($active) }
$active.SetAttribute('name', 'Neovim Navigation')
$options.Save($optionsPath)
foreach ($path in @('C:\Users\rezaa\.ideavimrc', 'C:\Users\rezaa\AppData\Local\nvim\jetbrain\.ideavimrc')) {
    Copy-Item -LiteralPath $path -Destination ($path + '.before-native-keymap.bak') -Force
    $text = [IO.File]::ReadAllText($path)
    $text = [regex]::Replace($text, '(?m)^sethandler (<C-[hjkl]>) a:vim', 'sethandler $1 a:ide')
    [IO.File]::WriteAllText($path, $text, [Text.UTF8Encoding]::new($false))
}
Write-Output "Created native keymap: $keymapPath"
Write-Output 'Reserved Ctrl-h/j/k/l for IDE navigation; preserved other VSCode bindings and IdeaVim Shift-h/l.'
