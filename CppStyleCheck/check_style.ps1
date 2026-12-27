param([string]$ProjectDir)

$indentSize = 2
$editorConfig = Join-Path $ProjectDir ".editorconfig"

if (Test-Path $editorConfig) {
    $match = Select-String -Path $editorConfig -Pattern "indent_size\s*=\s*(\d+)"
    if ($match) {
        $indentSize = [int]$match.Matches.Groups[1].Value
    }
}

$errors = @()
$files = Get-ChildItem -Path $ProjectDir -Recurse -Include *.cpp, *.h

foreach ($file in $files) {
    $lines = Get-Content $file.FullName -Encoding UTF8
    $inBlockComment = $false

    for ($i = 0; $i -lt $lines.Count; $i++) {
        $lineNum = $i + 1
        $line = $lines[$i]

        if ([string]::IsNullOrWhiteSpace($line)) { continue }

        # Проверка отступа (табуляция или некратное число пробелов)
        if ($line -match "^(\s+)") {
            $ws = $matches[1]
            if ($ws.Contains("`t")) {
                $errors += "$($file.FullName)($lineNum): error STYLE001: Используется табуляция вместо $indentSize пробелов"
            } elseif ($ws.Length % $indentSize -ne 0) {
                $errors += "$($file.FullName)($lineNum): error STYLE002: Отступ должен быть кратен $indentSize пробелам"
            }
        }

        # Исключаем комментарии и строки из проверки while
        $clean = $line
        if ($inBlockComment) {
            if ($clean -match "\*/") {
                $clean = $clean -replace "^.*?\*/", ""
                $inBlockComment = $false
            } else {
                continue
            }
        }
        if ($clean -match "/\*") {
            $clean = $clean -replace "/\*.*", ""
            $inBlockComment = $true
        }
        $clean = $clean -replace "//.*", ""
        $clean = $clean -replace '"(?:\\.|[^"\\])*"', '""'

        # Проверка пробела после while
        if ($clean -match "\bwhile\(") {
            $errors += "$($file.FullName)($lineNum): error STYLE003: Отсутствует пробел между while и '('"
        }
    }
}

if ($errors.Count -gt 0) {
    $errors | ForEach-Object { Write-Host $_ }
    exit 1
}

exit 0
