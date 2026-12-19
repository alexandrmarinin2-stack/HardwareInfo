Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

Add-Type -ReferencedAssemblies System.Windows.Forms, System.Drawing -TypeDefinition @"
using System;
using System.Windows.Forms;

public class FlatNavButton : Button {
    public FlatNavButton() {
        this.SetStyle(ControlStyles.Selectable, false);
        this.TabStop = false;
    }
    public bool IsFlatNav { get { return true; } }
    protected override bool ShowFocusCues { get { return false; } }
}
"@

try { [System.Windows.Forms.Application]::EnableVisualStyles() } catch { }
try { [System.Windows.Forms.Application]::SetCompatibleTextRenderingDefault($false) } catch { }

# ---------- Палитра ----------
$bgDark      = [System.Drawing.Color]::FromArgb(32, 32, 32)
$bgPanel     = [System.Drawing.Color]::FromArgb(43, 43, 43)
$bgGrid      = [System.Drawing.Color]::FromArgb(28, 28, 28)
$bgHeader    = [System.Drawing.Color]::FromArgb(52, 52, 56)
$fg          = [System.Drawing.Color]::FromArgb(235, 235, 235)
$fgDim       = [System.Drawing.Color]::FromArgb(160, 160, 160)
$accent      = [System.Drawing.Color]::FromArgb(0, 120, 212)
$accentHover = [System.Drawing.Color]::FromArgb(0, 140, 240)
$border      = [System.Drawing.Color]::FromArgb(70, 70, 70)
$colSecBg    = [System.Drawing.Color]::FromArgb(38, 38, 42)
$headerFg    = [System.Drawing.Color]::FromArgb(255, 213, 79)

$colOS    = [System.Drawing.Color]::FromArgb(0, 191, 255)
$colBoard = [System.Drawing.Color]::FromArgb(76, 175, 80)
$colBIOS  = [System.Drawing.Color]::FromArgb(255, 152, 0)
$colCPU   = [System.Drawing.Color]::FromArgb(179, 136, 255)
$colRAM   = [System.Drawing.Color]::FromArgb(0, 188, 212)
$colDisk  = [System.Drawing.Color]::FromArgb(255, 193, 7)
$colGPU   = [System.Drawing.Color]::FromArgb(233, 30, 99)
$colTemp  = [System.Drawing.Color]::FromArgb(255, 87, 34)
$colNet   = [System.Drawing.Color]::FromArgb(64, 196, 255)
$colNet2  = [System.Drawing.Color]::FromArgb(129, 199, 132)
$colNet9  = [System.Drawing.Color]::FromArgb(174, 213, 129)
$colSec   = [System.Drawing.Color]::FromArgb(255, 82, 82)
$colSec2  = [System.Drawing.Color]::FromArgb(255, 167, 38)
$colSec3  = [System.Drawing.Color]::FromArgb(102, 187, 106)
$colUpd   = [System.Drawing.Color]::FromArgb(38, 166, 154)
$colUpd2  = [System.Drawing.Color]::FromArgb(255, 202, 40)
$colBat   = [System.Drawing.Color]::FromArgb(139, 195, 74)

# ---------- Форма ----------
$form = New-Object System.Windows.Forms.Form
$form.Text = "Hardware Info — Windows 11"
$form.Size = New-Object System.Drawing.Size(1400, 850)
$form.MinimumSize = New-Object System.Drawing.Size(1100, 700)
$form.StartPosition = "CenterScreen"
$form.BackColor = $bgDark
$form.ForeColor = $fg
$form.Font = New-Object System.Drawing.Font("Segoe UI", 8.5)

# ---------- Левая панель ----------
$left = New-Object System.Windows.Forms.Panel
$left.Dock = "Left"
$left.Width = 240
$left.BackColor = $bgPanel
$left.Padding = New-Object System.Windows.Forms.Padding(8)

# ---------- Правая панель ----------
$right = New-Object System.Windows.Forms.Panel
$right.Dock = "Fill"
$right.BackColor = $bgDark
$right.Padding = New-Object System.Windows.Forms.Padding(12, 0, 12, 0)

$form.Controls.Add($right)
$form.Controls.Add($left)

# ---------- Верхняя полоса: заголовок слева + поиск справа ----------
$topBar = New-Object System.Windows.Forms.Panel
$topBar.Dock = "Top"
$topBar.Height = 42
$topBar.BackColor = $bgDark

$lblTitle = New-Object System.Windows.Forms.Label
$lblTitle.Dock = "Fill"
$lblTitle.Text = "Сведения о системе"
$lblTitle.Font = New-Object System.Drawing.Font("Segoe UI Semibold", 12)
$lblTitle.ForeColor = $fg
$lblTitle.TextAlign = "MiddleLeft"

$searchPanel = New-Object System.Windows.Forms.Panel
$searchPanel.Dock = "Right"
$searchPanel.Width = 300
$searchPanel.BackColor = $bgDark

$lblFilter = New-Object System.Windows.Forms.Label
$lblFilter.Text = "Поиск:"
$lblFilter.Width = 52
$lblFilter.Height = 24
$lblFilter.Location = New-Object System.Drawing.Point(0, 9)
$lblFilter.TextAlign = "MiddleLeft"
$lblFilter.ForeColor = $fgDim
$lblFilter.Font = New-Object System.Drawing.Font("Segoe UI", 9)

$txtFilter = New-Object System.Windows.Forms.TextBox
$txtFilter.Width = 240
$txtFilter.Location = New-Object System.Drawing.Point(56, 8)
$txtFilter.BackColor = [System.Drawing.Color]::FromArgb(45, 45, 45)
$txtFilter.ForeColor = $fg
$txtFilter.BorderStyle = "FixedSingle"
$txtFilter.Font = New-Object System.Drawing.Font("Segoe UI", 9)

$searchPanel.Controls.Add($lblFilter)
$searchPanel.Controls.Add($txtFilter)

$topBar.Controls.Add($lblTitle)
$topBar.Controls.Add($searchPanel)

# ---------- Нижняя панель ----------
$bottom = New-Object System.Windows.Forms.Panel
$bottom.Dock = "Bottom"
$bottom.Height = 48
$bottom.BackColor = $bgDark
$bottom.Padding = New-Object System.Windows.Forms.Padding(0, 8, 0, 8)

function New-FlatButton {
    param([string]$Text, [int]$Width = 120, [bool]$Primary = $false)
    $b = New-Object System.Windows.Forms.Button
    $b.Text = $Text
    $b.Width = $Width
    $b.Height = 32
    $b.FlatStyle = "Flat"
    $b.FlatAppearance.BorderSize = 0
    $b.TabStop = $false
    $b.BackColor = $(if ($Primary) { $accent } else { [System.Drawing.Color]::FromArgb(60,60,60) })
    $b.ForeColor = [System.Drawing.Color]::White
    $b.Font = New-Object System.Drawing.Font("Segoe UI", 8.5)
    $b.Cursor = [System.Windows.Forms.Cursors]::Hand
    if ($Primary) { $b.Tag = 'primary' }
    $b.Add_MouseEnter({ param($s,$e) $s.BackColor = $(if ($s.Tag -eq 'primary') { $accentHover } else { [System.Drawing.Color]::FromArgb(75,75,75) }) })
    $b.Add_MouseLeave({ param($s,$e) $s.BackColor = $(if ($s.Tag -eq 'primary') { $accent } else { [System.Drawing.Color]::FromArgb(60,60,60) }) })
    return $b
}

$btnRefresh = New-FlatButton -Text "Обновить" -Width 105 -Primary $true
$btnRefresh.Location = New-Object System.Drawing.Point(0, 8)

$btnCopy = New-FlatButton -Text "Копировать всё" -Width 130
$btnCopy.Location = New-Object System.Drawing.Point(115, 8)

$btnSave = New-FlatButton -Text "Экспорт (TXT/CSV/HTML)" -Width 180
$btnSave.Location = New-Object System.Drawing.Point(255, 8)

$lblStatus = New-Object System.Windows.Forms.Label
$lblStatus.Dock = "Right"
$lblStatus.Width = 420
$lblStatus.TextAlign = "MiddleRight"
$lblStatus.ForeColor = $fgDim
$lblStatus.Font = New-Object System.Drawing.Font("Segoe UI", 8)

$bottom.Controls.Add($btnRefresh)
$bottom.Controls.Add($btnCopy)
$bottom.Controls.Add($btnSave)
$bottom.Controls.Add($lblStatus)

# ---------- DataGridView ----------
$grid = New-Object System.Windows.Forms.DataGridView
$grid.Dock = "Fill"
$grid.BackgroundColor = $bgGrid
$grid.ForeColor = $fg
$grid.GridColor = $border
$grid.BorderStyle = "None"
$grid.CellBorderStyle = "SingleHorizontal"
$grid.EnableHeadersVisualStyles = $false
$grid.ColumnHeadersVisible = $true
$grid.ColumnHeadersHeightSizeMode = [System.Windows.Forms.DataGridViewColumnHeadersHeightSizeMode]::DisableResizing
$grid.ColumnHeadersHeight = 36
$grid.ColumnHeadersBorderStyle = [System.Windows.Forms.DataGridViewHeaderBorderStyle]::Single
$grid.ColumnHeadersDefaultCellStyle.BackColor = $bgHeader
$grid.ColumnHeadersDefaultCellStyle.ForeColor = $headerFg
$grid.ColumnHeadersDefaultCellStyle.Font = New-Object System.Drawing.Font("Segoe UI Semibold", 9.5)
$grid.ColumnHeadersDefaultCellStyle.SelectionBackColor = $bgHeader
$grid.ColumnHeadersDefaultCellStyle.SelectionForeColor = $headerFg
$grid.ColumnHeadersDefaultCellStyle.Alignment = [System.Windows.Forms.DataGridViewContentAlignment]::MiddleLeft
$grid.ColumnHeadersDefaultCellStyle.WrapMode = [System.Windows.Forms.DataGridViewTriState]::False
$grid.RowHeadersVisible = $false
$grid.AutoSizeColumnsMode = "None"
$grid.AutoSizeRowsMode = [System.Windows.Forms.DataGridViewAutoSizeRowsMode]::None
$grid.ReadOnly = $true
$grid.AllowUserToAddRows = $false
$grid.AllowUserToDeleteRows = $false
$grid.AllowUserToResizeRows = $false
$grid.SelectionMode = "FullRowSelect"
$grid.MultiSelect = $true
$grid.ClipboardCopyMode = [System.Windows.Forms.DataGridViewClipboardCopyMode]::EnableAlwaysIncludeHeaderText
$grid.DefaultCellStyle.BackColor = $bgGrid
$grid.DefaultCellStyle.ForeColor = $fg
$grid.DefaultCellStyle.SelectionBackColor = $accent
$grid.DefaultCellStyle.SelectionForeColor = [System.Drawing.Color]::White
$grid.DefaultCellStyle.Padding = New-Object System.Windows.Forms.Padding(8, 0, 8, 0)
$grid.DefaultCellStyle.WrapMode = [System.Windows.Forms.DataGridViewTriState]::False
$grid.RowTemplate.Height = 28

# Контекстное меню копирования
$ctxMenu = New-Object System.Windows.Forms.ContextMenuStrip
$miCopyCell = New-Object System.Windows.Forms.ToolStripMenuItem("Копировать значение ячейки")
$miCopyRow  = New-Object System.Windows.Forms.ToolStripMenuItem("Копировать строку")
$miCopyAll  = New-Object System.Windows.Forms.ToolStripMenuItem("Копировать весь раздел")
$ctxMenu.Items.Add($miCopyCell) | Out-Null
$ctxMenu.Items.Add($miCopyRow)  | Out-Null
$ctxMenu.Items.Add($miCopyAll)  | Out-Null
$grid.ContextMenuStrip = $ctxMenu

$right.Controls.Add($grid)
$right.Controls.Add($bottom)
$right.Controls.Add($topBar)
$grid.BringToFront()

# ---------- Вспомогательные функции ----------
function Clear-Grid {
    $grid.Rows.Clear()
    $grid.Columns.Clear()
    $grid.ColumnHeadersVisible = $true
    $grid.ColumnHeadersHeightSizeMode = [System.Windows.Forms.DataGridViewColumnHeadersHeightSizeMode]::DisableResizing
    $grid.ColumnHeadersHeight = 36
    $grid.EnableHeadersVisualStyles = $false
    $script:sortCol = -1
    $script:sortDir = 'ASC'
}

function Add-GridRow {
    param([string[]]$Cells)
    $row = New-Object System.Windows.Forms.DataGridViewRow
    $row.CreateCells($grid)
    $row.Height = 28
    for ($i = 0; $i -lt $Cells.Count -and $i -lt $grid.Columns.Count; $i++) {
        $row.Cells[$i].Value = $Cells[$i]
    }
    $grid.Rows.Add($row) | Out-Null
    return $row
}

function Add-SectionHeader {
    param([string]$Text, [System.Drawing.Color]$Color)
    $row = New-Object System.Windows.Forms.DataGridViewRow
    $row.CreateCells($grid)
    for ($i = 0; $i -lt $grid.Columns.Count; $i++) { $row.Cells[$i].Value = "" }
    $row.Cells[0].Value = "  " + $Text
    $row.Height = 28
    $row.Tag = 'section'
    $row.DefaultCellStyle.BackColor = $colSecBg
    $row.DefaultCellStyle.ForeColor = $Color
    $row.DefaultCellStyle.Font = New-Object System.Drawing.Font("Segoe UI Semibold", 9.5)
    $row.DefaultCellStyle.SelectionBackColor = $colSecBg
    $row.DefaultCellStyle.SelectionForeColor = $Color
    $row.Cells[0].Style.Alignment = [System.Windows.Forms.DataGridViewContentAlignment]::MiddleLeft
    $grid.Rows.Add($row) | Out-Null
}

function Add-Columns {
    param([string[]]$Headers, [int[]]$Widths = $null)
    Clear-Grid
    for ($i = 0; $i -lt $Headers.Count; $i++) {
        $col = New-Object System.Windows.Forms.DataGridViewTextBoxColumn
        $col.HeaderText = $Headers[$i]
        $col.Name = $Headers[$i]
        $col.SortMode = [System.Windows.Forms.DataGridViewColumnSortMode]::Programmatic
        if ($Widths -and $i -lt $Widths.Count -and $Widths[$i] -gt 0) {
            $col.Width = $Widths[$i]
        } else {
            $col.AutoSizeMode = "Fill"
        }
        $grid.Columns.Add($col) | Out-Null
    }
    $grid.ClearSelection()
    $grid.Refresh()
}

function Get-WindowsFriendlyName {
    $reg = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
    $curBuild = [int]$reg.CurrentBuild
    $isWin11 = $curBuild -ge 22000
    $name = [string]$reg.ProductName
    if ($isWin11 -and $name -like "Windows 10*") {
        $name = $name -replace '^Windows 10', 'Windows 11'
    }
    return $name
}

function Get-SubnetMask {
    param([int]$PrefixLength)
    if ($PrefixLength -lt 0 -or $PrefixLength -gt 32) { return "-" }
    $mask = [uint32]0
    for ($i = 0; $i -lt $PrefixLength; $i++) {
        $mask = $mask -bor ([uint32]1 -shl (31 - $i))
    }
    $bytes = [System.BitConverter]::GetBytes($mask)
    [array]::Reverse($bytes)
    return (New-Object System.Net.IPAddress(,$bytes)).IPAddressToString
}

function Format-Bytes {
    param([double]$Bytes)
    if ($Bytes -ge 1GB) { return ("{0:N2} GB" -f ($Bytes / 1GB)) }
    elseif ($Bytes -ge 1MB) { return ("{0:N2} MB" -f ($Bytes / 1MB)) }
    elseif ($Bytes -ge 1KB) { return ("{0:N2} KB" -f ($Bytes / 1KB)) }
    else { return ("{0:N0} B" -f $Bytes) }
}

function Html-Encode {
    param([string]$s)
    if ($null -eq $s) { return "" }
    return $s.Replace('&','&amp;').Replace('<','&lt;').Replace('>','&gt;').Replace('"','&quot;')
}

# ---------- Фильтр ----------
$script:suppressFilter = $false

function Apply-Filter {
    if ($script:suppressFilter) { return }
    $filter = $txtFilter.Text.Trim().ToLower()
    if ([string]::IsNullOrEmpty($filter)) {
        foreach ($row in $grid.Rows) { $row.Visible = $true }
        return
    }

    $sections = @()
    $currentSec = $null
    foreach ($row in $grid.Rows) {
        if ($row.Tag -eq 'section') {
            $currentSec = @{ Header = $row; Data = @() }
            $sections += $currentSec
        } elseif ($currentSec -ne $null) {
            $currentSec.Data += $row
        }
    }

    $anySectionVisible = $false
    foreach ($sec in $sections) {
        $secMatch = $false
        foreach ($row in $sec.Data) {
            $rowMatch = $false
            foreach ($c in $row.Cells) {
                if ($c.Value -and ([string]$c.Value).ToLower().Contains($filter)) {
                    $rowMatch = $true; break
                }
            }
            $row.Visible = $rowMatch
            if ($rowMatch) { $secMatch = $true }
        }
        $sec.Header.Visible = $secMatch
        if ($secMatch) { $anySectionVisible = $true }
    }

    if (-not $anySectionVisible) {
        foreach ($row in $grid.Rows) { $row.Visible = $true }
        $lblStatus.Text = "Ничего не найдено по запросу '$filter'"
    }
}

$txtFilter.Add_TextChanged({ Apply-Filter })

# ---------- Сортировка ----------
$script:sortCol = -1
$script:sortDir = 'ASC'

$grid.Add_ColumnHeaderMouseClick({
    param($s, $e)
    if ($e.ColumnIndex -lt 0) { return }

    $col = $e.ColumnIndex
    if ($script:sortCol -eq $col) {
        $script:sortDir = if ($script:sortDir -eq 'ASC') { 'DESC' } else { 'ASC' }
    } else {
        $script:sortCol = $col
        $script:sortDir = 'ASC'
    }

    $allRows = @()
    while ($grid.Rows.Count -gt 0) {
        $row = $grid.Rows[0]
        $grid.Rows.RemoveAt(0)
        $allRows += $row
    }

    $sections = @()
    $currentSec = $null
    foreach ($row in $allRows) {
        if ($row.Tag -eq 'section') {
            $currentSec = @{ Header = $row; Data = New-Object System.Collections.ArrayList }
            $sections += $currentSec
        } elseif ($currentSec -ne $null) {
            [void]$currentSec.Data.Add($row)
        }
    }

    foreach ($sec in $sections) {
        if ($sec.Data.Count -gt 1) {
            $sorted = $sec.Data | Sort-Object -Property @{
                Expression = {
                    if ($col -lt $_.Cells.Count) {
                        $val = [string]$_.Cells[$col].Value
                        $num = 0.0
                        if ([double]::TryParse($val, [ref]$num)) {
                            "0|" + $num.ToString("000000000000.0000")
                        } else {
                            "1|" + $val
                        }
                    } else { "1|" }
                }
            } -Descending:($script:sortDir -eq 'DESC')
            $sec.Data = @($sorted)
        }
    }

    foreach ($sec in $sections) {
        $grid.Rows.Add($sec.Header) | Out-Null
        foreach ($row in $sec.Data) {
            $grid.Rows.Add($row) | Out-Null
        }
    }

    $grid.ClearSelection()
    if ($txtFilter.Text.Trim() -ne "") { Apply-Filter }
})

# ---------- Копирование ----------
function Copy-GridToClipboard {
    $sb = New-Object System.Text.StringBuilder
    $headers = ($grid.Columns | ForEach-Object { $_.HeaderText }) -join "`t"
    [void]$sb.AppendLine($headers)
    foreach ($row in $grid.Rows) {
        if (-not $row.Visible) { continue }
        $cells = @()
        foreach ($c in $row.Cells) { $cells += [string]$c.Value }
        [void]$sb.AppendLine(($cells -join "`t"))
    }
    [System.Windows.Forms.Clipboard]::SetText($sb.ToString())
    $lblStatus.Text = "Раздел скопирован в буфер ($(Get-Date -Format 'HH:mm:ss'))"
}

$grid.Add_CellMouseDown({
    param($s, $e)
    if ($e.Button -eq [System.Windows.Forms.MouseButtons]::Right -and $e.RowIndex -ge 0 -and $e.ColumnIndex -ge 0) {
        try { $s.CurrentCell = $s.Rows[$e.RowIndex].Cells[$e.ColumnIndex] } catch { }
    }
})

$miCopyCell.Add_Click({
    if ($grid.CurrentCell -and $grid.CurrentCell.Value -ne $null) {
        $val = [string]$grid.CurrentCell.Value
        [System.Windows.Forms.Clipboard]::SetText($val)
        $lblStatus.Text = "Скопировано значение: $val"
    }
})

$miCopyRow.Add_Click({
    if ($grid.CurrentRow) {
        $vals = @()
        foreach ($c in $grid.CurrentRow.Cells) { $vals += [string]$c.Value }
        $txt = ($vals -join "`t").TrimEnd("`t")
        [System.Windows.Forms.Clipboard]::SetText($txt)
        $lblStatus.Text = "Строка скопирована в буфер ($(Get-Date -Format 'HH:mm:ss'))"
    }
})

$miCopyAll.Add_Click({ Copy-GridToClipboard })

# ---------- Температуры (LHM) ----------
function Get-TemperatureSensors {
    $result = @{
        CPU   = @()
        Board = @()
        Disk  = @()
        GPU   = @()
        Other = @()
        Error = @()
    }

    $scriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }
    $candidates = @(
        (Join-Path $scriptDir "LibreHardwareMonitorLib.dll"),
        (Join-Path ([System.AppDomain]::CurrentDomain.BaseDirectory) "LibreHardwareMonitorLib.dll")
    )
    try {
        $exeDir = Split-Path -Parent ([System.Diagnostics.Process]::GetCurrentProcess().MainModule.FileName)
        $candidates += (Join-Path $exeDir "LibreHardwareMonitorLib.dll")
    } catch { }

    $dllPath = $null
    foreach ($c in $candidates) {
        if ($c -and (Test-Path $c)) { $dllPath = $c; break }
    }

    if ($dllPath) {
        try {
            Add-Type -Path $dllPath
            $monitor = [LibreHardwareMonitor.Hardware.Computer]::new()
            $monitor.IsCPUEnabled = $true
            $monitor.IsMotherboardEnabled = $true
            $monitor.IsStorageEnabled = $true
            $monitor.IsGPUEnabled = $true
            $monitor.Open()
            Start-Sleep -Milliseconds 500

            foreach ($hw in $monitor.Hardware) {
                $hw.Update()
                $hwType = $hw.HardwareType.ToString()
                $hwName = $hw.Name
                foreach ($sensor in $hw.Sensors) {
                    if ($sensor.SensorType -eq [LibreHardwareMonitor.Hardware.SensorType]::Temperature -and $sensor.Value -ne $null) {
                        $val = [double]$sensor.Value
                        $str = "{0:N1} °C" -f $val
                        switch ($hwType) {
                            "Cpu"         { $result.CPU   += ,@($hwName, $sensor.Name, $str) }
                            "Motherboard" { $result.Board += ,@($hwName, $sensor.Name, $str) }
                            "Storage"     { $result.Disk  += ,@($hwName, $sensor.Name, $str) }
                            "GpuNvidia"   { $result.GPU   += ,@($hwName, $sensor.Name, $str) }
                            "GpuAmd"      { $result.GPU   += ,@($hwName, $sensor.Name, $str) }
                            "GpuIntel"    { $result.GPU   += ,@($hwName, $sensor.Name, $str) }
                            default       { $result.Other += ,@($hwName, $sensor.Name, $str) }
                        }
                    }
                }
            }
            $monitor.Close()
        } catch {
            $result.Error += ,@("LHM", "Ошибка загрузки DLL: $($_.Exception.Message)", "-")
        }
    } else {
        $result.Error += ,@("LHM", "LibreHardwareMonitorLib.dll не найден рядом со скриптом/EXE", "-")
    }

    if ($result.CPU.Count -eq 0 -and $result.Board.Count -eq 0) {
        try {
            $zones = Get-CimInstance -Namespace root\wmi -ClassName MSAcpi_ThermalZoneTemperature -ErrorAction Stop
            foreach ($z in $zones) {
                $c = ($z.CurrentTemperature / 10) - 273.15
                $result.Board += ,@("ACPI", $z.InstanceName, ("{0:N1} °C" -f $c))
            }
        } catch { }
    }

    if ($result.Disk.Count -eq 0) {
        try {
            foreach ($d in Get-PhysicalDisk -ErrorAction Stop) {
                try {
                    $rel = Get-StorageReliabilityCounter -PhysicalDisk $d -ErrorAction Stop
                    if ($null -ne $rel.Temperature -and $rel.Temperature -gt 0) {
                        $result.Disk += ,@($d.FriendlyName, "Temperature", "$($rel.Temperature) °C")
                    }
                } catch { }
            }
        } catch { }
    }

    return $result
}

function Show-Temperatures {
    Add-Columns @("Компонент", "Датчик", "Значение") @(380, 380, 120)

    $t = Get-TemperatureSensors

    if ($t.Error.Count -gt 0) {
        Add-SectionHeader "ПРЕДУПРЕЖДЕНИЕ LHM" $colSec
        foreach ($e in $t.Error) { Add-GridRow @($e[0] + ": " + $e[1], $e[2], "-") | Out-Null }
    }

    Add-SectionHeader "ПРОЦЕССОР" $colCPU
    if ($t.CPU.Count -gt 0) {
        foreach ($x in $t.CPU) { Add-GridRow @($x[0], $x[1], $x[2]) | Out-Null }
    } else {
        Add-GridRow @("Процессор", "Датчики не найдены", "-") | Out-Null
    }

    Add-SectionHeader "МАТЕРИНСКАЯ ПЛАТА" $colBoard
    if ($t.Board.Count -gt 0) {
        foreach ($x in $t.Board) { Add-GridRow @($x[0], $x[1], $x[2]) | Out-Null }
    } else {
        Add-GridRow @("Материнская плата", "Датчики не найдены", "-") | Out-Null
    }

    Add-SectionHeader "ДИСКИ" $colDisk
    if ($t.Disk.Count -gt 0) {
        foreach ($x in $t.Disk) { Add-GridRow @($x[0], $x[1], $x[2]) | Out-Null }
    } else {
        Add-GridRow @("Диски", "Датчики не найдены", "-") | Out-Null
    }

    Add-SectionHeader "ВИДЕОКАРТА" $colGPU
    if ($t.GPU.Count -gt 0) {
        foreach ($x in $t.GPU) { Add-GridRow @($x[0], $x[1], $x[2]) | Out-Null }
    } else {
        Add-GridRow @("Видеокарта", "Датчики не найдены", "-") | Out-Null
    }

    if ($t.Other.Count -gt 0) {
        Add-SectionHeader "ПРОЧЕЕ" $colTemp
        foreach ($x in $t.Other) { Add-GridRow @($x[0], $x[1], $x[2]) | Out-Null }
    }
    $grid.ClearSelection()
}

# ---------- Сведения о системе (вкл. ОЗУ, Видео, Батарею) ----------
function Show-SystemInfo {
    $reg  = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
    $curBuild = [int]$reg.CurrentBuild
    $ubr = [int]$reg.UBR
    $build = "$curBuild.$ubr"

    $bb   = Get-CimInstance Win32_BaseBoard
    $bios = Get-CimInstance Win32_BIOS
    $cpu  = Get-CimInstance Win32_Processor | Select-Object -First 1

    $installDate = "-"
    if ($reg.InstallDate -and $reg.InstallDate -gt 0) {
        try { $installDate = [DateTimeOffset]::FromUnixTimeSeconds([int64]$reg.InstallDate).LocalDateTime.ToString("dd.MM.yyyy") } catch { }
    }

    $edition = Get-WindowsFriendlyName

    $fep = "-"
    try {
        $fepKey = Get-ChildItem 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\Packages' -ErrorAction Stop |
                  Where-Object { $_.PSChildName -match 'FeatureExperiencePack' } |
                  Select-Object -First 1
        if ($fepKey) { $fep = "Пакет интерфейса компонентов $((Get-ItemProperty $fepKey.PSPath).Version)" }
    } catch { }

    Add-Columns @("Параметр", "Значение") @(340, 0)

    Add-SectionHeader "ОПЕРАЦИОННАЯ СИСТЕМА" $colOS
    Add-GridRow @("Выпуск", $edition) | Out-Null
    Add-GridRow @("Версия", $reg.DisplayVersion) | Out-Null
    Add-GridRow @("Дата установки", $installDate) | Out-Null
    Add-GridRow @("Сборка ОС", $build) | Out-Null
    Add-GridRow @("Функциональность", $fep) | Out-Null
    Add-GridRow @("Имя ПК", $env:COMPUTERNAME) | Out-Null
    Add-GridRow @("Архитектура", $env:PROCESSOR_ARCHITECTURE) | Out-Null

    Add-SectionHeader "МАТЕРИНСКАЯ ПЛАТА" $colBoard
    Add-GridRow @("Производитель", $bb.Manufacturer) | Out-Null
    Add-GridRow @("Модель", $bb.Product) | Out-Null
    Add-GridRow @("Версия", $bb.Version) | Out-Null

    Add-SectionHeader "BIOS" $colBIOS
    Add-GridRow @("Производитель", $bios.Manufacturer) | Out-Null
    Add-GridRow @("Версия BIOS", $bios.SMBIOSBIOSVersion) | Out-Null
    Add-GridRow @("Дата выпуска", $(if ($bios.ReleaseDate) { $bios.ReleaseDate.ToString("dd.MM.yyyy") } else { "-" })) | Out-Null

    Add-SectionHeader "ПРОЦЕССОР" $colCPU
    Add-GridRow @("Модель", $cpu.Name) | Out-Null
    Add-GridRow @("Ядра", $cpu.NumberOfCores) | Out-Null
    Add-GridRow @("Потоки", $cpu.NumberOfLogicalProcessors) | Out-Null
    Add-GridRow @("Макс. частота, MHz", $cpu.MaxClockSpeed) | Out-Null

    Add-SectionHeader "ОПЕРАТИВНАЯ ПАМЯТЬ" $colRAM
    $ramTotal = 0.0
    $idx = 1
    foreach ($m in Get-CimInstance Win32_PhysicalMemory) {
        $cap = [math]::Round($m.Capacity/1GB, 2)
        $ramTotal += $cap
        $desc = "$($m.Manufacturer) $($m.PartNumber) | $cap GB | $($m.ConfiguredClockSpeed) MHz | $($m.DeviceLocator)"
        Add-GridRow @("Модуль $idx", $desc) | Out-Null
        $idx++
    }
    Add-GridRow @("Всего ОЗУ", ("{0:N2} GB" -f $ramTotal)) | Out-Null

    Add-SectionHeader "ВИДЕОКАРТЫ" $colGPU
    foreach ($g in Get-CimInstance Win32_VideoController) {
        $vram = if ($g.AdapterRAM) { "{0:N2} GB" -f ($g.AdapterRAM / 1GB) } else { "н/д" }
        Add-GridRow @("Адаптер", "$($g.Name) | Драйвер: $($g.DriverVersion) | VRAM: $vram") | Out-Null
    }

    $bat = Get-CimInstance Win32_Battery -ErrorAction SilentlyContinue
    if ($bat) {
        Add-SectionHeader "БАТАРЕЯ" $colBat
        Add-GridRow @("Название", $bat.Name) | Out-Null
        Add-GridRow @("Заряд", "$($bat.EstimatedChargeRemaining)%") | Out-Null
        Add-GridRow @("Статус", $bat.BatteryStatus) | Out-Null
    }

    $grid.ClearSelection()
}

# ---------- Диски ----------
function Show-Disks {
    Add-Columns @("Диск / Том","Тип / ФС","Всего GB","Занято GB","Свободно GB","Дополнительно") @(280,100,90,90,100,0)

    $logicalMap = @{}
    $logicalList = @()
    try {
        $logicalList = Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" -ErrorAction Stop
        foreach ($ld in $logicalList) {
            $logicalMap[$ld.DeviceID] = $ld
        }
    } catch { }

    Add-SectionHeader "ФИЗИЧЕСКИЕ ДИСКИ" $colDisk
    foreach ($d in Get-PhysicalDisk) {
        $totalGB = [math]::Round($d.Size / 1GB, 2)
        $usedGB = $null; $freeGB = $null

        try {
            $parts = Get-Partition -DiskNumber $d.DeviceId -ErrorAction SilentlyContinue
            $u = 0.0; $f = 0.0; $hasVol = $false
            foreach ($p in $parts) {
                if ($p.DriveLetter) {
                    $key = "$($p.DriveLetter):"
                    if ($logicalMap.ContainsKey($key)) {
                        $ld = $logicalMap[$key]
                        $sz = [double]$ld.Size / 1GB
                        $fr = [double]$ld.FreeSpace / 1GB
                        $u += ($sz - $fr)
                        $f += $fr
                        $hasVol = $true
                    }
                }
            }
            if ($hasVol) {
                $usedGB = [math]::Round($u, 2)
                $freeGB = [math]::Round($f, 2)
            }
        } catch { }

        $tempStr = ""
        try {
            $rel = Get-StorageReliabilityCounter -PhysicalDisk $d -ErrorAction SilentlyContinue
            if ($rel -and $null -ne $rel.Temperature -and $rel.Temperature -gt 0) {
                $tempStr = " | $($rel.Temperature) °C"
            }
        } catch { }

        $usedStr = if ($usedGB -ne $null) { "{0:N2}" -f $usedGB } else { "н/д" }
        $freeStr = if ($freeGB -ne $null) { "{0:N2}" -f $freeGB } else { "н/д" }
        $extra = "Health: $($d.HealthStatus) | $($d.BusType)$tempStr"
        Add-GridRow @($d.FriendlyName, $d.MediaType, ("{0:N2}" -f $totalGB), $usedStr, $freeStr, $extra) | Out-Null
    }

    Add-SectionHeader "ЛОГИЧЕСКИЕ ТОМА" $colNet2
    $totalAll = 0.0; $usedAll = 0.0; $freeAll = 0.0
    if ($logicalList.Count -eq 0) {
        Add-GridRow @("Нет логических дисков", "-", "-", "-", "-", "-") | Out-Null
    } else {
        foreach ($ld in $logicalList) {
            if (-not $ld.Size -or $ld.Size -le 0) { continue }
            $total = [double]$ld.Size / 1GB
            $free  = [double]$ld.FreeSpace / 1GB
            $used  = $total - $free
            $totalAll += $total; $usedAll += $used; $freeAll += $free

            $pctFree = if ($total -gt 0) { ($free / $total) * 100 } else { 0 }
            $label = "$($ld.DeviceID)"
            if ($ld.VolumeName) { $label += " ($($ld.VolumeName))" }
            $extra = "{0:N1}% свободно" -f $pctFree

            $row = Add-GridRow @(
                $label,
                $(if ($ld.FileSystem) { $ld.FileSystem } else { "-" }),
                ("{0:N2}" -f $total),
                ("{0:N2}" -f $used),
                ("{0:N2}" -f $free),
                $extra
            )

            if ($pctFree -lt 10) {
                $row.Cells[4].Style.BackColor = [System.Drawing.Color]::FromArgb(150, 40, 40)
                $row.Cells[4].Style.ForeColor = [System.Drawing.Color]::White
            } elseif ($pctFree -lt 20) {
                $row.Cells[4].Style.BackColor = [System.Drawing.Color]::FromArgb(150, 120, 40)
                $row.Cells[4].Style.ForeColor = [System.Drawing.Color]::White
            } else {
                $row.Cells[4].Style.BackColor = [System.Drawing.Color]::FromArgb(40, 120, 40)
                $row.Cells[4].Style.ForeColor = [System.Drawing.Color]::White
            }
        }
    }

    Add-SectionHeader "ИТОГО ПО ТОМАМ" $colUpd
    $pctAll = if ($totalAll -gt 0) { ($freeAll / $totalAll) * 100 } else { 0 }
    $sumRow = Add-GridRow @(
        "Все тома",
        "",
        ("{0:N2}" -f $totalAll),
        ("{0:N2}" -f $usedAll),
        ("{0:N2}" -f $freeAll),
        ("{0:N1}% свободно" -f $pctAll)
    )
    $sumRow.DefaultCellStyle.Font = New-Object System.Drawing.Font("Segoe UI Semibold", 8.5)

    $grid.ClearSelection()
}

# ---------- Сеть ----------
function Show-Net {
    Add-Columns @("Параметр", "Значение", "Детали") @(230, 340, 0)

    $activeAdapters = @()
    try {
        $activeAdapters = Get-NetAdapter -Physical -ErrorAction Stop | Where-Object { $_.Status -eq 'Up' }
    } catch { }

    if ($activeAdapters.Count -eq 0) {
        Add-SectionHeader "АКТИВНЫЕ ИНТЕРФЕЙСЫ" $colNet
        Add-GridRow @("Нет активных интерфейсов", "-", "Все адаптеры отключены или не найдены") | Out-Null
    } else {
        foreach ($a in $activeAdapters) {
            Add-SectionHeader "ИНТЕРФЕЙС: $($a.Name)" $colNet
            Add-GridRow @("Описание / статус", $a.InterfaceDescription, "$($a.Status) | $($a.LinkSpeed) | MAC: $($a.MacAddress)") | Out-Null

            $cfg = $null
            try { $cfg = Get-NetIPConfiguration -InterfaceAlias $a.Name -ErrorAction SilentlyContinue } catch { }

            $ip4 = if ($cfg) { $cfg.IPv4Address | Select-Object -First 1 } else { $null }
            if ($ip4) {
                $mask = Get-SubnetMask -PrefixLength ([int]$ip4.PrefixLength)
                Add-GridRow @("IPv4", "$($ip4.IPAddress) /$($ip4.PrefixLength)", "Маска: $mask") | Out-Null
            } else {
                Add-GridRow @("IPv4", "-", "Нет IPv4-адреса") | Out-Null
            }

            $gw = if ($cfg) { $cfg.IPv4DefaultGateway | Select-Object -First 1 } else { $null }
            if ($gw) {
                Add-GridRow @("Шлюз", $gw.NextHop, "Метрика: $($gw.RouteMetric)") | Out-Null
            } else {
                Add-GridRow @("Шлюз", "-", "-") | Out-Null
            }

            $iface = $null
            try { $iface = Get-NetIPInterface -InterfaceAlias $a.Name -AddressFamily IPv4 -ErrorAction SilentlyContinue } catch { }
            if ($iface) {
                $dhcp = if ($iface.Dhcp -eq 'Enabled') { "Включён" } else { "Выключен" }
                Add-GridRow @("DHCP", $dhcp, "Метрика интерфейса: $($iface.InterfaceMetric)") | Out-Null
            } else {
                Add-GridRow @("DHCP", "-", "-") | Out-Null
            }

            $dns = $null
            try { $dns = Get-DnsClientServerAddress -InterfaceAlias $a.Name -AddressFamily IPv4 -ErrorAction SilentlyContinue } catch { }
            if ($dns -and $dns.ServerAddresses.Count -gt 0) {
                Add-GridRow @("DNS", ($dns.ServerAddresses -join ", "), "") | Out-Null
            } else {
                Add-GridRow @("DNS", "-", "") | Out-Null
            }

            if ($a.Name -match 'Wi-Fi|Беспровод|Wireless' -or $a.InterfaceDescription -match 'Wi-Fi|Wireless|802\.11') {
                try {
                    $wifi = netsh wlan show interfaces 2>$null
                    if ($wifi) {
                        $ssid   = ($wifi | Select-String '^\s*SSID\s*:').Line -replace '.*:\s*', ''
                        $signal = ($wifi | Select-String '^\s*Сигнал\s*:|^\s*Signal\s*:').Line -replace '.*:\s*', ''
                        $state  = ($wifi | Select-String '^\s*Состояние\s*:|^\s*State\s*:').Line -replace '.*:\s*', ''
                        if ($ssid) {
                            Add-GridRow @("Wi-Fi", ($ssid -join ", "), "Сигнал: $signal | Состояние: $state") | Out-Null
                        }
                    }
                } catch { }
            }

            try {
                $st = Get-NetAdapterStatistics -Name $a.Name -ErrorAction Stop
                if ($st) {
                    Add-GridRow @("Трафик", "RX: $(Format-Bytes $st.ReceivedBytes)", "TX: $(Format-Bytes $st.SentBytes)") | Out-Null
                }
            } catch { }
        }
    }

    Add-SectionHeader "ИНТЕРНЕТ" $colNet9
    try {
        $pub = (Invoke-RestMethod -Uri "https://api.ipify.org" -TimeoutSec 3 -ErrorAction Stop)
        Add-GridRow @("Публичный IP", $pub, "api.ipify.org") | Out-Null
    } catch {
        Add-GridRow @("Публичный IP", "Не определён", "Нет доступа/таймаут") | Out-Null
    }

    try {
        $ping = Test-Connection -ComputerName 8.8.8.8 -Count 1 -Quiet -ErrorAction Stop
        Add-GridRow @("Проверка 8.8.8.8", $(if ($ping) { "Доступен" } else { "Недоступен" }), "ICMP") | Out-Null
    } catch {
        Add-GridRow @("Проверка 8.8.8.8", "Недоступен", "ICMP") | Out-Null
    }
    $grid.ClearSelection()
}

# ---------- Службы (диагностика) ----------
function Show-Services {
    Add-Columns @("Служба","Состояние","Запуск","PID","Идентификатор / Назначение") @(340, 100, 155, 70, 0)

    $allSvc = @{}
    try {
        Get-CimInstance Win32_Service -ErrorAction Stop | ForEach-Object { $allSvc[$_.Name] = $_ }
    } catch { }

    $groups = @(
        @{
            Title = "ЯДРО, ЖУРНАЛЫ И WMI"
            Color = $colOS
            Items = @(
                @{ N='RpcSs';        Desc='RPC — удалённые вызовы процедур' },
                @{ N='DcomLaunch';   Desc='Запуск процессов DCOM' },
                @{ N='EventLog';     Desc='Журнал событий Windows' },
                @{ N='Winmgmt';      Desc='WMI (инструментарий управления Windows)' },
                @{ N='Schedule';     Desc='Планировщик заданий' },
                @{ N='ProfSvc';      Desc='Служба профилей пользователей' },
                @{ N='PlugPlay';     Desc='Диспетчер Plug and Play' },
                @{ N='Themes';       Desc='Службы тем' }
            )
        },
        @{
            Title = "СЕТЬ И DNS"
            Color = $colNet
            Items = @(
                @{ N='Dhcp';         Desc='Клиент DHCP' },
                @{ N='Dnscache';     Desc='Клиент DNS' },
                @{ N='NlaSvc';       Desc='Сетевые расположения' },
                @{ N='netprofm';     Desc='Служба списка сетей' },
                @{ N='Netman';       Desc='Подключения к сети' },
                @{ N='WlanSvc';      Desc='Автонастройка WLAN (Wi-Fi)' },
                @{ N='Wcmsvc';       Desc='Диспетчер подключений Windows' },
                @{ N='nsi';          Desc='Хранилище сетевых интерфейсов' }
            )
        },
        @{
            Title = "БЕЗОПАСНОСТЬ И ОБНОВЛЕНИЯ"
            Color = $colSec
            Items = @(
                @{ N='WinDefend';              Desc='Антивирус Защитника Windows' },
                @{ N='SecurityHealthService';  Desc='Служба безопасности Windows' },
                @{ N='wscsvc';                 Desc='Центр обеспечения безопасности' },
                @{ N='MpsSvc';                 Desc='Брандмауэр Защитника Windows' },
                @{ N='BFE';                    Desc='Базовый модуль фильтрации (Firewall)' },
                @{ N='cryptsvc';               Desc='Служба шифрования (Crypto)' },
                @{ N='wuauserv';               Desc='Служба Windows Update' },
                @{ N='bits';                   Desc='Фоновая передача BITS' },
                @{ N='UsoSvc';                 Desc='Диспетчер оркестрации обновлений' },
                @{ N='TrustedInstaller';       Desc='Установщик модулей Windows' },
                @{ N='msiserver';              Desc='Установщик Windows (MSI)' }
            )
        },
        @{
            Title = "ПИТАНИЕ, ЗВУК, ПЕРИФЕРИЯ И ВХОД"
            Color = $colBoard
            Items = @(
                @{ N='Power';                  Desc='Служба питания' },
                @{ N='AudioSrv';               Desc='Аудиосистема Windows' },
                @{ N='AudioEndpointBuilder';   Desc='Построитель аудио-конечных точек' },
                @{ N='Spooler';                Desc='Диспетчер печати' },
                @{ N='bthserv';                Desc='Поддержка Bluetooth' },
                @{ N='W32Time';                Desc='Служба времени Windows' },
                @{ N='WbioSrvc';               Desc='Биометрическая служба (Windows Hello)' },
                @{ N='NgcSvc';                 Desc='Контейнер NGC (PIN / Windows Hello)' },
                @{ N='NgcCtnrSvc';             Desc='Служба контейнера NGC' }
            )
        }
    )

    foreach ($grp in $groups) {
        Add-SectionHeader $grp.Title $grp.Color
        foreach ($item in $grp.Items) {
            $svc = $allSvc[$item.N]
            if ($svc) {
                $state = [string]$svc.State
                $startMode = [string]$svc.StartMode
                if ($startMode -eq 'Auto' -and $svc.DelayedAutoStart) { $startStr = "Авто (отложенный)" }
                elseif ($startMode -eq 'Auto') { $startStr = "Авто" }
                elseif ($startMode -eq 'Manual') { $startStr = "Вручную" }
                elseif ($startMode -eq 'Disabled') { $startStr = "Отключена" }
                else { $startStr = $startMode }

                $pidStr = if ($svc.ProcessId -and [int]$svc.ProcessId -gt 0) { "$($svc.ProcessId)" } else { "-" }

                $row = Add-GridRow @($svc.DisplayName, $state, $startStr, $pidStr, "$($item.N) — $($item.Desc)")

                if ($state -eq 'Running') {
                    $row.Cells[1].Style.BackColor = [System.Drawing.Color]::FromArgb(40, 120, 40)
                    $row.Cells[1].Style.ForeColor = [System.Drawing.Color]::White
                } elseif ($state -eq 'Stopped' -and $startMode -eq 'Auto') {
                    $row.Cells[1].Style.BackColor = [System.Drawing.Color]::FromArgb(160, 40, 40)
                    $row.Cells[1].Style.ForeColor = [System.Drawing.Color]::White
                } elseif ($state -eq 'Stopped') {
                    $row.Cells[1].Style.BackColor = [System.Drawing.Color]::FromArgb(130, 95, 30)
                    $row.Cells[1].Style.ForeColor = [System.Drawing.Color]::White
                } else {
                    $row.Cells[1].Style.BackColor = [System.Drawing.Color]::FromArgb(130, 95, 30)
                    $row.Cells[1].Style.ForeColor = [System.Drawing.Color]::White
                }

                if ($startMode -eq 'Disabled') {
                    $row.Cells[2].Style.ForeColor = [System.Drawing.Color]::FromArgb(255, 138, 128)
                }
            } else {
                $row = Add-GridRow @($item.N, "Не найдена", "-", "-", $item.Desc)
                $row.Cells[1].Style.ForeColor = $fgDim
            }
        }
    }
    $grid.ClearSelection()
}

# ---------- Безопасность и Обновления ----------
function Show-SecurityAndUpdates {
    Add-Columns @("Компонент","Статус","Детали","Метод","Защитники") @(220,180,200,140,0)

    Add-SectionHeader "ШИФРОВАНИЕ И ЗАГРУЗКА" $colSec
    try {
        $bl = Get-BitLockerVolume -ErrorAction Stop
        foreach ($v in $bl) {
            $prot = ($v.KeyProtector | ForEach-Object { $_.KeyProtectorType }) -join ", "
            Add-GridRow @("BitLocker $($v.MountPoint)", $v.VolumeStatus, $v.ProtectionStatus, "$($v.EncryptionMethod)", $prot) | Out-Null
        }
    } catch { Add-GridRow @("BitLocker", "Недоступно", "-", "-", "-") | Out-Null }

    try {
        $sb = Confirm-SecureBootUEFI -ErrorAction Stop
        Add-GridRow @("Secure Boot", "UEFI", $(if ($sb) { "Включён" } else { "Выключен" }), "-", "-") | Out-Null
    } catch { Add-GridRow @("Secure Boot", "Недоступно", "-", "-", "-") | Out-Null }

    try {
        $tpm = Get-Tpm -ErrorAction Stop
        Add-GridRow @("TPM", "Present=$($tpm.TpmPresent), Ready=$($tpm.TpmReady)", "Enabled=$($tpm.TpmEnabled)", "Spec=$($tpm.SpecVersion)", "-") | Out-Null
    } catch { Add-GridRow @("TPM", "Недоступно", "-", "-", "-") | Out-Null }

    try {
        $bios = Get-CimInstance Win32_BIOS -ErrorAction Stop
        $map = @{ 1="Не установлен"; 2="Установлен (не запрашивается)"; 3="Установлен (запрашивается)" }
        $st = $map[[int]$bios.PasswordStatus]
        if (-not $st) { $st = "Неизвестно (не поддерживается)" }
        Add-GridRow @("BIOS Password", $st, "-", "-", "-") | Out-Null
    } catch { Add-GridRow @("BIOS Password", "Недоступно", "-", "-", "-") | Out-Null }

    Add-SectionHeader "АНТИВИРУСЫ И БРАНДМАУЭР" $colSec2
    try {
        $avs = Get-CimInstance -Namespace root\SecurityCenter2 -ClassName AntiVirusProduct -ErrorAction Stop
        foreach ($av in $avs) {
            $state = [int]$av.productState
            $enabled  = if (($state -band 0x1000) -ne 0) { "Включён" } else { "Выключен" }
            $upToDate = if (($state -band 0x10)   -ne 0) { "Обновлён" } else { "Устарел" }
            Add-GridRow @("Антивирус: $($av.displayName)", $enabled, $upToDate, $av.pathToSignedProductExe, $av.productState) | Out-Null
        }
        if (-not $avs) { Add-GridRow @("Антивирус", "Не найден", "-", "-", "-") | Out-Null }
    } catch { Add-GridRow @("Антивирус", "Недоступно", "-", "-", "-") | Out-Null }

    try {
        $mp = Get-MpComputerStatus -ErrorAction Stop
        Add-GridRow @("Defender: Real-Time", $(if ($mp.RealTimeProtectionEnabled) { "Включён" } else { "Выключен" }), "Антивирус: $(if ($mp.AntivirusEnabled) { 'Вкл' } else { 'Выкл' })", "Сигнатуры: $($mp.AntivirusSignatureVersion)", "Обновлено: $($mp.AntivirusSignatureLastUpdated)") | Out-Null
        Add-GridRow @("Defender: Scan", "QuickScan: $($mp.QuickScanEndTime)", "FullScan: $($mp.FullScanEndTime)", "Tamper: $(if ($mp.IsTamperProtected) { 'Вкл' } else { 'Выкл' })", "Age: $($mp.AntivirusSignatureAge) дн.") | Out-Null
    } catch { Add-GridRow @("Defender", "Недоступно", "-", "-", "-") | Out-Null }

    try {
        foreach ($p in Get-NetFirewallProfile -ErrorAction Stop) {
            Add-GridRow @("Firewall: $($p.Name)", $(if ($p.Enabled) { "Включён" } else { "Выключен" }), "DefaultInbound=$($p.DefaultInboundAction)", "DefaultOutbound=$($p.DefaultOutboundAction)", "-") | Out-Null
        }
    } catch { Add-GridRow @("Firewall", "Недоступно", "-", "-", "-") | Out-Null }

    Add-SectionHeader "ОБНОВЛЕНИЯ WINDOWS" $colUpd
    try {
        $reg = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
        $curBuild = [int]$reg.CurrentBuild
        $ubr = [int]$reg.UBR
        $build = "$curBuild.$ubr"
        $friendlyName = Get-WindowsFriendlyName
        Add-GridRow @("ОС", "$friendlyName $($reg.DisplayVersion)", "$build", "-", "-") | Out-Null
    } catch { Add-GridRow @("ОС", "Недоступно", "-", "-", "-") | Out-Null }

    try {
        $wu = Get-Service wuauserv -ErrorAction Stop
        Add-GridRow @("Windows Update", $wu.Status, "StartType: $($wu.StartType)", "-", "-") | Out-Null
    } catch { Add-GridRow @("Windows Update", "Недоступно", "-", "-", "-") | Out-Null }

    $pendingReboot = $false
    foreach ($k in @(
        'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending',
        'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired'
    )) {
        if (Test-Path $k) { $pendingReboot = $true }
    }
    Add-GridRow @(
        "Перезагрузка",
        $(if ($pendingReboot) { "Требуется" } else { "Не требуется" }),
        $(if ($pendingReboot) { "Есть установленные обновления, ожидающие перезагрузки" } else { "Ожидающих перезагрузку обновлений нет" }),
        "-",
        "-"
    ) | Out-Null

    try {
        $hotfixes = Get-HotFix | Sort-Object InstalledOn -Descending
        $last = $hotfixes | Select-Object -First 1
        if ($last -and $last.InstalledOn) {
            $days = [math]::Round(((Get-Date) - $last.InstalledOn).TotalDays, 1)
            $status = if ($days -le 35) { "Свежее" } elseif ($days -le 70) { "Отстаёт" } else { "Сильно отстаёт" }
            Add-GridRow @("Последнее обновление", $last.HotFixID, "Прошло дней: $days | $status", $last.InstalledOn.ToString("dd.MM.yyyy"), "-") | Out-Null
        }

        foreach ($h in ($hotfixes | Select-Object -First 15)) {
            $date = if ($h.InstalledOn) { $h.InstalledOn.ToString("dd.MM.yyyy") } else { "-" }
            Add-GridRow @("HotFix", $h.HotFixID, $h.Description, $date, $h.InstalledBy) | Out-Null
        }
    } catch { Add-GridRow @("HotFix", "Недоступно", "-", "-", "-") | Out-Null }

    $grid.ClearSelection()
}

# ---------- Кнопки навигации (6 разделов) ----------
$sections = @(
    @{ Name = "Сведения о системе";        Action = { Show-SystemInfo } },
    @{ Name = "Диски";                     Action = { Show-Disks } },
    @{ Name = "Температура";               Action = { Show-Temperatures } },
    @{ Name = "Сеть";                      Action = { Show-Net } },
    @{ Name = "Службы";                    Action = { Show-Services } },
    @{ Name = "Безопасность и обновления"; Action = { Show-SecurityAndUpdates } }
)

$navButtons = @()
$y = 8
foreach ($s in $sections) {
    $btn = New-Object FlatNavButton
    $btn.Text = $s.Name
    $btn.Width = 224
    $btn.Height = 36
    $btn.Location = New-Object System.Drawing.Point(8, $y)
    $btn.FlatStyle = "Flat"
    $btn.FlatAppearance.BorderSize = 0
    $btn.BackColor = $bgPanel
    $btn.ForeColor = $fg
    $btn.Font = New-Object System.Drawing.Font("Segoe UI", 9)
    $btn.TextAlign = "MiddleLeft"
    $btn.Padding = New-Object System.Windows.Forms.Padding(10, 0, 0, 0)
    $btn.Cursor = [System.Windows.Forms.Cursors]::Hand
    $btn.Tag = $s.Action
    $btn.Add_MouseEnter({ param($s,$e) if ($s.BackColor -ne [System.Drawing.Color]::FromArgb(60,60,60)) { $s.BackColor = [System.Drawing.Color]::FromArgb(52,52,52) } })
    $btn.Add_MouseLeave({ param($s,$e) if ($s.BackColor -ne [System.Drawing.Color]::FromArgb(60,60,60)) { $s.BackColor = $bgPanel } })
    $btn.Add_Click({
        param($sender, $e)
        $script:currentSection = $sender.Text
        $lblTitle.Text = $script:currentSection
        foreach ($nb in $navButtons) { $nb.BackColor = $bgPanel }
        $sender.BackColor = [System.Drawing.Color]::FromArgb(60, 60, 60)

        $script:suppressFilter = $true
        $txtFilter.Text = ""
        $script:suppressFilter = $false

        Invoke-Command -ScriptBlock $sender.Tag
        $lblStatus.Text = "Обновлено: $(Get-Date -Format 'HH:mm:ss')"
    })
    $left.Controls.Add($btn)
    $navButtons += $btn
    $y += 40
}

# ---------- Обновить ----------
$script:currentSection = "Сведения о системе"
$btnRefresh.Add_Click({
    switch ($script:currentSection) {
        "Сведения о системе"        { Show-SystemInfo }
        "Диски"                     { Show-Disks }
        "Температура"               { Show-Temperatures }
        "Сеть"                      { Show-Net }
        "Службы"                    { Show-Services }
        "Безопасность и обновления" { Show-SecurityAndUpdates }
    }
    if ($txtFilter.Text.Trim() -ne "") { Apply-Filter }
    $lblStatus.Text = "Обновлено: $(Get-Date -Format 'HH:mm:ss')"
})

# ---------- Копировать всё ----------
$btnCopy.Add_Click({ Copy-GridToClipboard })

# ---------- Экспорт ----------
function Export-Txt {
    param([string]$Path)
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine("Раздел: $($script:currentSection)")
    [void]$sb.AppendLine(("=" * 70))
    $headers = ($grid.Columns | ForEach-Object { $_.HeaderText }) -join "`t"
    [void]$sb.AppendLine($headers)
    foreach ($row in $grid.Rows) {
        if (-not $row.Visible) { continue }
        $cells = @()
        foreach ($c in $row.Cells) { $cells += [string]$c.Value }
        [void]$sb.AppendLine(($cells -join "`t"))
    }
    $sb.ToString() | Out-File $Path -Encoding UTF8
}

function Export-Csv {
    param([string]$Path)
    $sb = New-Object System.Text.StringBuilder
    $headers = $grid.Columns | ForEach-Object { '"' + $_.HeaderText.Replace('"', '""') + '"' }
    [void]$sb.AppendLine(($headers -join ';'))
    foreach ($row in $grid.Rows) {
        if (-not $row.Visible) { continue }
        $cells = @()
        foreach ($c in $row.Cells) {
            $v = [string]$c.Value
            $cells += '"' + $v.Replace('"', '""') + '"'
        }
        [void]$sb.AppendLine(($cells -join ';'))
    }
    $sb.ToString() | Out-File $Path -Encoding UTF8
}

function Export-Html {
    param([string]$Path)
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine("<!DOCTYPE html>")
    [void]$sb.AppendLine("<html><head><meta charset='utf-8'><title>Hardware Info - $(Html-Encode $script:currentSection)</title>")
    [void]$sb.AppendLine("<style>")
    [void]$sb.AppendLine("body { background: #202020; color: #ebebeb; font-family: 'Segoe UI', Arial, sans-serif; padding: 20px; }")
    [void]$sb.AppendLine("h1 { color: #00bfff; }")
    [void]$sb.AppendLine("table { border-collapse: collapse; width: 100%; margin-top: 10px; }")
    [void]$sb.AppendLine("th { background: #343438; color: #ffd54f; text-align: left; padding: 8px 10px; border: 1px solid #444; }")
    [void]$sb.AppendLine("td { padding: 6px 10px; border: 1px solid #333; }")
    [void]$sb.AppendLine("tr.section td { background: #26262a; font-weight: bold; }")
    [void]$sb.AppendLine("</style></head><body>")
    [void]$sb.AppendLine("<h1>$(Html-Encode $script:currentSection)</h1>")
    [void]$sb.AppendLine("<table>")
    [void]$sb.AppendLine("<thead><tr>")
    foreach ($col in $grid.Columns) {
        [void]$sb.AppendLine("<th>$(Html-Encode $col.HeaderText)</th>")
    }
    [void]$sb.AppendLine("</tr></thead><tbody>")
    foreach ($row in $grid.Rows) {
        if (-not $row.Visible) { continue }
        $isSection = ($row.Tag -eq 'section')
        $class = if ($isSection) { " class='section'" } else { "" }
        [void]$sb.AppendLine("<tr$class>")
        foreach ($c in $row.Cells) {
            $v = Html-Encode ([string]$c.Value)
            $colorStyle = ""
            $bg = $c.Style.BackColor
            $fgc = $c.Style.ForeColor
            if ($bg -ne [System.Drawing.Color]::Empty -or ($isSection -and $row.DefaultCellStyle.ForeColor -ne [System.Drawing.Color]::Empty)) {
                $styleParts = @()
                if ($bg -ne [System.Drawing.Color]::Empty) {
                    $styleParts += "background: rgb($($bg.R),$($bg.G),$($bg.B))"
                }
                if ($isSection) {
                    $fc = $row.DefaultCellStyle.ForeColor
                    $styleParts += "color: rgb($($fc.R),$($fc.G),$($fc.B))"
                } elseif ($fgc -ne [System.Drawing.Color]::Empty -and $bg -ne [System.Drawing.Color]::Empty) {
                    $styleParts += "color: rgb($($fgc.R),$($fgc.G),$($fgc.B))"
                }
                if ($styleParts.Count -gt 0) { $colorStyle = " style='" + ($styleParts -join "; ") + "'" }
            }
            [void]$sb.AppendLine("<td$colorStyle>$v</td>")
        }
        [void]$sb.AppendLine("</tr>")
    }
    [void]$sb.AppendLine("</tbody></table></body></html>")
    $sb.ToString() | Out-File $Path -Encoding UTF8
}

$btnSave.Add_Click({
    $dlg = New-Object System.Windows.Forms.SaveFileDialog
    $dlg.Filter = "Text files (*.txt)|*.txt|CSV files (*.csv)|*.csv|HTML files (*.html)|*.html"
    $dlg.FileName = "HardwareInfo_$($script:currentSection)"
    if ($dlg.ShowDialog() -eq "OK") {
        $ext = [System.IO.Path]::GetExtension($dlg.FileName).ToLower()
        if ($ext -eq '.csv') { Export-Csv $dlg.FileName }
        elseif ($ext -eq '.html' -or $ext -eq '.htm') { Export-Html $dlg.FileName }
        else { Export-Txt $dlg.FileName }
        [System.Windows.Forms.MessageBox]::Show("Сохранено: $($dlg.FileName)", "Готово")
    }
})

# ---------- Старт ----------
$form.Add_Shown({
    $navButtons[0].BackColor = [System.Drawing.Color]::FromArgb(60, 60, 60)
    Show-SystemInfo
    $lblStatus.Text = "Обновлено: $(Get-Date -Format 'HH:mm:ss')"
})

[void]$form.ShowDialog()