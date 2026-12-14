#Requires -Version 7
# Windows counterpart of create_symlinks.sh; so far it only links the Herdr app.
# File symlinks need Developer Mode or admin: without them the files are
# copied, so rerun this after pulling. The mod folder is a junction (no admin).

$src = "$PSScriptRoot\config\.config\herdr-app"
$dst = "$HOME\.config\herdr-app"

function Link($from, $to) {
    Remove-Item $to -Force -ErrorAction SilentlyContinue
    try { New-Item -ItemType SymbolicLink -Path $to -Target $from -ErrorAction Stop | Out-Null }
    catch { Copy-Item $from $to }
}

New-Item -ItemType Directory -Force "$dst\layouts", "$dst\mods", "$dst\themes" | Out-Null
Link "$src\layouts\main-folders.json" "$dst\layouts\main-folders.json"
Link "$src\themes\catppuccin.json"    "$dst\themes\catppuccin.json"
Link "$src\keys.windows.json"         "$dst\keys.json"

# A real folder there (a copied install) is moved aside, not deleted.
$mod = "$dst\mods\space-folders"
$item = Get-Item $mod -Force -ErrorAction SilentlyContinue
if ($item -and -not $item.LinkType) {
    Rename-Item $mod "space-folders.bak-$(Get-Date -Format yyyyMMddHHmmss)"
} elseif ($item) {
    $item.Delete()  # removes only the junction
}
New-Item -ItemType Junction -Path $mod -Target "$src\mods\space-folders" | Out-Null

$settings = "$dst\settings.json"
$merged = (Test-Path $settings) ? (Get-Content $settings -Raw | ConvertFrom-Json -AsHashtable) : @{}
(Get-Content "$src\settings.shared.json" -Raw | ConvertFrom-Json -AsHashtable).GetEnumerator() |
    ForEach-Object { $merged[$_.Key] = $_.Value }
$merged | ConvertTo-Json -Depth 10 | Set-Content $settings
