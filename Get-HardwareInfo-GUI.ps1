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
$colNet4  = [System.Drawing.Color]::FromArgb(206, 147, 216)
$colNet6  = [System.Drawing.Color]::FromArgb(128, 203, 196)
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
$form.Size = New-Object System.Drawing.Size(1400, 820)
$form.MinimumSize = New-Object System.Drawing.Size(1100, 680)
$form.StartPosition = "CenterScreen"
$form.BackColor = $bgDark
$form.ForeColor = $fg
$form.Font = New-Object System.Drawing.Font("Segoe UI", 8.5)

# ---------- Левая панель ----------
$left = New-Object System.Windows.Forms.Panel
$left.Dock = "Left"
$left.Width = 220
$left.BackColor = $bgPanel
$left.Padding = New-Object System.Windows.Forms.Padding(8)

# ---------- Правая панель ----------
$right = New-Object System.Windows.Forms.Panel
$right.Dock = "Fill"
$right.BackColor = $bgDark
$right.Padding = New-Object System.Windows.Forms.Padding(12, 0, 12, 0)

$form.Controls.Add($right)
$form.Controls.Add($left)

# ---------- Верхняя полоса с заголовком раздела ----------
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
$topBar.Controls.Add($lblTitle)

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

$btnRefresh = New-FlatButton -Text "Обновить" -Width 110 -Primary $true
$btnRefresh.Location = New-Object System.Drawing.Point(0, 8)

$btnSave = New-FlatButton -Text "Сохранить в TXT" -Width 140
$btnSave.Location = New-Object System.Drawing.Point(120, 8)

$lblStatus = New-Object System.Windows.Forms.Label
$lblStatus.Dock = "Right"
$lblStatus.Width = 280
$lblStatus.TextAlign = "MiddleRight"
$lblStatus.ForeColor = $fgDim
$lblStatus.Font = New-Object System.Drawing.Font("Segoe UI", 8)

$bottom.Controls.Add($btnRefresh)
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
$grid.RowHeadersVisible = $false
$grid.AutoSizeColumnsMode = "None"
$grid.AutoSizeRowsMode = [System.Windows.Forms.DataGridViewAutoSizeRowsMode]::None
$grid.ReadOnly = $true
$grid.AllowUserToAddRows = $false
$grid.AllowUserToDeleteRows = $false
$grid.AllowUserToResizeRows = $false
$grid.SelectionMode = "FullRowSelect"
$grid.MultiSelect = $false
$grid.DefaultCellStyle.BackColor = $bgGrid
$grid.DefaultCellStyle.ForeColor = $fg
$grid.DefaultCellStyle.SelectionBackColor = $accent
$grid.DefaultCellStyle.SelectionForeColor = [System.Drawing.Color]::White
$grid.DefaultCellStyle.Padding = New-Object System.Windows.Forms.Padding(8, 0, 8, 0)
$grid.DefaultCellStyle.WrapMode = [System.Windows.Forms.DataGridViewTriState]::False
$grid.RowTemplate.Height = 28

$right.Controls.Add($grid)
$right.Controls.Add($bottom)
$right.Controls.Add($topBar)
$grid.BringToFront()

# ---------- Вывод ----------
function Clear-Grid {
    $grid.Rows.Clear()
    $grid.Columns.Clear()
    $grid.ColumnHeadersVisible = $true
    $grid.ColumnHeadersHeightSizeMode = [System.Windows.Forms.DataGridViewColumnHeadersHeightSizeMode]::DisableResizing
    $grid.ColumnHeadersHeight = 36
    $grid.EnableHeadersVisualStyles = $false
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
}

function Add-SectionHeader {
    param([string]$Text, [System.Drawing.Color]$Color)
    $row = New-Object System.Windows.Forms.DataGridViewRow
    $row.CreateCells($grid)
    for ($i = 0; $i -lt $grid.Columns.Count; $i++) { $row.Cells[$i].Value = "" }
    $row.Cells[0].Value = "  " + $Text
    $row.Height = 28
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
        if ($Widths -and $i -lt $Widths.Count -and $Widths[$i] -gt 0) {
            $col.Width = $Widths[$i]
        } else {
            $col.AutoSizeMode = "Fill"
        }
        $grid.Columns.Add($col) | Out-Null
    }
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

# ---------- Температуры ----------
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
    $dllPath = Join-Path $scriptDir "LibreHardwareMonitorLib.dll"
    if (-not (Test-Path $dllPath)) {
        try {
            $exeDir = Split-Path -Parent ([System.Diagnostics.Process]::GetCurrentProcess().MainModule.FileName)
            $alt = Join-Path $exeDir "LibreHardwareMonitorLib.dll"
            if (Test-Path $alt) { $dllPath = $alt }
        } catch { }
    }

    if (Test-Path $dllPath) {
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
        $result.Error += ,@("LHM", "LibreHardwareMonitorLib.dll не найден рядом со скриптом", "-")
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
                    $rel = $d | Get-StorageReliabilityCounter -ErrorAction Stop
                    if ($rel.Temperature) {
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
        Add-SectionHeader "ПРЕДУПРЕЖДЕНИЕ / LHM" $colSec
        foreach ($e in $t.Error) { Add-GridRow @($e[0] + ": " + $e[1], $e[2], "-") }
    }

    Add-SectionHeader "ПРОЦЕССОР" $colCPU
    if ($t.CPU.Count -gt 0) {
        foreach ($x in $t.CPU) { Add-GridRow @($x[0], $x[1], $x[2]) }
    } else {
        Add-GridRow @("Процессор", "Датчики не найдены", "-")
    }

    Add-SectionHeader "МАТЕРИНСКАЯ ПЛАТА" $colBoard
    if ($t.Board.Count -gt 0) {
        foreach ($x in $t.Board) { Add-GridRow @($x[0], $x[1], $x[2]) }
    } else {
        Add-GridRow @("Материнская плата", "Датчики не найдены", "-")
    }

    Add-SectionHeader "ДИСКИ" $colDisk
    if ($t.Disk.Count -gt 0) {
        foreach ($x in $t.Disk) { Add-GridRow @($x[0], $x[1], $x[2]) }
    } else {
        Add-GridRow @("Диски", "Датчики не найдены", "-")
    }

    Add-SectionHeader "ВИДЕОКАРТА" $colGPU
    if ($t.GPU.Count -gt 0) {
        foreach ($x in $t.GPU) { Add-GridRow @($x[0], $x[1], $x[2]) }
    } else {
        Add-GridRow @("Видеокарта", "Датчики не найдены", "-")
    }

    if ($t.Other.Count -gt 0) {
        Add-SectionHeader "ПРОЧЕЕ" $colTemp
        foreach ($x in $t.Other) { Add-GridRow @($x[0], $x[1], $x[2]) }
    }
    $grid.ClearSelection()
}

# ---------- Сведения о системе ----------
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
    Add-GridRow @("Выпуск", $edition)
    Add-GridRow @("Версия", $reg.DisplayVersion)
    Add-GridRow @("Дата установки", $installDate)
    Add-GridRow @("Сборка ОС", $build)
    Add-GridRow @("Функциональность", $fep)
    Add-GridRow @("Имя ПК", $env:COMPUTERNAME)
    Add-GridRow @("Архитектура", $env:PROCESSOR_ARCHITECTURE)

    Add-SectionHeader "МАТЕРИНСКАЯ ПЛАТА" $colBoard
    Add-GridRow @("Производитель", $bb.Manufacturer)
    Add-GridRow @("Модель", $bb.Product)
    Add-GridRow @("Версия", $bb.Version)

    Add-SectionHeader "BIOS" $colBIOS
    Add-GridRow @("Производитель", $bios.Manufacturer)
    Add-GridRow @("Версия BIOS", $bios.SMBIOSBIOSVersion)
    Add-GridRow @("Дата выпуска", $(if ($bios.ReleaseDate) { $bios.ReleaseDate.ToString("dd.MM.yyyy") } else { "-" }))

    Add-SectionHeader "ПРОЦЕССОР" $colCPU
    Add-GridRow @("Модель", $cpu.Name)
    Add-GridRow @("Ядра", $cpu.NumberOfCores)
    Add-GridRow @("Потоки", $cpu.NumberOfLogicalProcessors)
    Add-GridRow @("Макс. частота, MHz", $cpu.MaxClockSpeed)
    $grid.ClearSelection()
}

# ---------- ОЗУ ----------
function Show-RAM {
    Add-Columns @("Производитель","PartNumber","Объём GB","Частота MHz","Слот") @(150,210,90,110,140)
    Add-SectionHeader "МОДУЛИ ПАМЯТИ" $colRAM
    foreach ($m in Get-CimInstance Win32_PhysicalMemory) {
        Add-GridRow @($m.Manufacturer, $m.PartNumber, [math]::Round($m.Capacity/1GB,2), $m.ConfiguredClockSpeed, $m.DeviceLocator)
    }
    $grid.ClearSelection()
}

# ---------- Диски ----------
function Show-Disks {
    Add-Columns @("Модель","Тип","Объём GB","Интерфейс","Статус") @(300,90,100,110,100)
    Add-SectionHeader "ФИЗИЧЕСКИЕ ДИСКИ" $colDisk
    foreach ($d in Get-PhysicalDisk) {
        Add-GridRow @($d.FriendlyName, $d.MediaType, [math]::Round($d.Size/1GB,2), $d.BusType, $d.HealthStatus)
    }
    $grid.ClearSelection()
}

# ---------- Видео ----------
function Show-GPU {
    Add-Columns @("Видеокарта","Драйвер","VRAM GB") @(300,160,110)
    Add-SectionHeader "ВИДЕОКАРТЫ" $colGPU
    foreach ($g in Get-CimInstance Win32_VideoController) {
        Add-GridRow @($g.Name, $g.DriverVersion, [math]::Round($g.AdapterRAM/1GB,2))
    }
    $grid.ClearSelection()
}

# ---------- Батарея ----------
function Show-Battery {
    $b = Get-CimInstance Win32_Battery
    Add-Columns @("Свойство", "Значение") @(340, 0)
    Add-SectionHeader "БАТАРЕЯ" $colBat
    if ($b) {
        foreach ($p in $b.PSObject.Properties) {
            $val = $p.Value
            if ($val -is [datetime]) { $val = $val.ToString("dd.MM.yyyy HH:mm") }
            Add-GridRow @($p.Name, "$val")
        }
    } else {
        Add-GridRow @("Статус", "Батарея не найдена")
    }
    $grid.ClearSelection()
}

# ---------- Сеть ----------
function Show-Net {
    Add-Columns @("Тип", "Параметр", "Значение", "Детали") @(150, 220, 170, 0)

    Add-SectionHeader "АДАПТЕРЫ" $colNet
    try {
        foreach ($a in Get-NetAdapter -Physical -ErrorAction Stop) {
            Add-GridRow @("Адаптер", $a.Name, $a.Status, "$($a.LinkSpeed)")
        }
    } catch { Add-GridRow @("Адаптер", "-", "Нет данных", "-") }

    Add-SectionHeader "IP-АДРЕСА, МАСКА, ШЛЮЗ, DHCP" $colNet2
    try {
        $cfgs = Get-NetIPConfiguration -ErrorAction Stop | Where-Object { $_.InterfaceAlias -notmatch 'Loopback|vEthernet' }
        foreach ($cfg in $cfgs) {
            $alias = $cfg.InterfaceAlias
            $ip4   = $cfg.IPv4Address | Select-Object -First 1
            $gw    = $cfg.IPv4DefaultGateway | Select-Object -First 1
            $iface = Get-NetIPInterface -InterfaceAlias $alias -AddressFamily IPv4 -ErrorAction SilentlyContinue

            $ipStr   = if ($ip4) { $ip4.IPAddress } else { "-" }
            $maskStr = if ($ip4) { "/$($ip4.PrefixLength)" } else { "-" }
            $gwStr   = if ($gw)  { $gw.NextHop } else { "-" }
            $dhcpStr = if ($iface) {
                if ($iface.Dhcp -eq 'Enabled') { "Включён" } else { "Выключен" }
            } else { "-" }

            Add-GridRow @("IP",    $alias, $ipStr,   "Маска: $maskStr")
            Add-GridRow @("Шлюз",  $alias, $gwStr,   "-")
            Add-GridRow @("DHCP",  $alias, $dhcpStr, $(if ($iface) { "Метрика: $($iface.InterfaceMetric)" } else { "-" }))
        }
    } catch { Add-GridRow @("IP", "-", "Нет данных", "-") }

    Add-SectionHeader "DNS" $colNet4
    try {
        $dns = Get-DnsClientServerAddress -AddressFamily IPv4 -ErrorAction Stop | Where-Object { $_.ServerAddresses.Count -gt 0 }
        foreach ($d in $dns) { Add-GridRow @("DNS", $d.InterfaceAlias, ($d.ServerAddresses -join ", "), "") }
    } catch { }

    Add-SectionHeader "WI-FI" $colNet6
    try {
        $wifi = netsh wlan show interfaces 2>$null
        if ($wifi) {
            $ssid   = ($wifi | Select-String '^\s*SSID\s*:').Line -replace '.*:\s*', ''
            $signal = ($wifi | Select-String '^\s*Сигнал\s*:|^\s*Signal\s*:').Line -replace '.*:\s*', ''
            $state  = ($wifi | Select-String '^\s*Состояние\s*:|^\s*State\s*:').Line -replace '.*:\s*', ''
            if ($ssid) { Add-GridRow @("Wi-Fi", ($ssid -join ", "), "Сигнал: $signal", $state) }
        }
    } catch { }

    Add-SectionHeader "ИНТЕРНЕТ" $colNet9
    try {
        $pub = (Invoke-RestMethod -Uri "https://api.ipify.org" -TimeoutSec 3 -ErrorAction Stop)
        Add-GridRow @("Интернет", "Публичный IP", $pub, "")
    } catch { Add-GridRow @("Интернет", "Публичный IP", "Не определён", "Нет доступа") }
    $grid.ClearSelection()
}

# ---------- Безопасность ----------
function Show-Security {
    Add-Columns @("Компонент","Статус","Детали","Метод","Защитники") @(220,160,160,140,0)

    Add-SectionHeader "ШИФРОВАНИЕ И ЗАГРУЗКА" $colSec
    try {
        $bl = Get-BitLockerVolume -ErrorAction Stop
        foreach ($v in $bl) {
            $prot = ($v.KeyProtector | ForEach-Object { $_.KeyProtectorType }) -join ", "
            Add-GridRow @("BitLocker $($v.MountPoint)", $v.VolumeStatus, $v.ProtectionStatus, "$($v.EncryptionMethod)", $prot)
        }
    } catch { Add-GridRow @("BitLocker", "Недоступно", "-", "-", "-") }

    try {
        $sb = Confirm-SecureBootUEFI -ErrorAction Stop
        Add-GridRow @("Secure Boot", "UEFI", $(if ($sb) { "Включён" } else { "Выключен" }), "-", "-")
    } catch { Add-GridRow @("Secure Boot", "Недоступно", "-", "-", "-") }

    try {
        $tpm = Get-Tpm -ErrorAction Stop
        Add-GridRow @("TPM", "Present=$($tpm.TpmPresent), Ready=$($tpm.TpmReady)", "Enabled=$($tpm.TpmEnabled)", "Spec=$($tpm.SpecVersion)", "-")
    } catch { Add-GridRow @("TPM", "Недоступно", "-", "-", "-") }

    try {
        $bios = Get-CimInstance Win32_BIOS -ErrorAction Stop
        $map = @{ 1="Не установлен"; 2="Установлен (не запрашивается)"; 3="Установлен (запрашивается)" }
        $st = $map[[int]$bios.PasswordStatus]
        if (-not $st) { $st = "Неизвестно (не поддерживается)" }
        Add-GridRow @("BIOS Password", $st, "-", "-", "-")
    } catch { Add-GridRow @("BIOS Password", "Недоступно", "-", "-", "-") }

    Add-SectionHeader "АНТИВИРУСЫ" $colSec2
    try {
        $avs = Get-CimInstance -Namespace root\SecurityCenter2 -ClassName AntiVirusProduct -ErrorAction Stop
        foreach ($av in $avs) {
            $state = [int]$av.productState
            $enabled  = if (($state -band 0x1000) -ne 0) { "Включён" } else { "Выключен" }
            $upToDate = if (($state -band 0x10)   -ne 0) { "Обновлён" } else { "Устарел" }
            Add-GridRow @("Антивирус: $($av.displayName)", $enabled, $upToDate, $av.pathToSignedProductExe, $av.productState)
        }
        if (-not $avs) { Add-GridRow @("Антивирус", "Не найден", "-", "-", "-") }
    } catch { Add-GridRow @("Антивирус", "Недоступно", "-", "-", "-") }

    try {
        $mp = Get-MpComputerStatus -ErrorAction Stop
        Add-GridRow @("Defender: Real-Time", $(if ($mp.RealTimeProtectionEnabled) { "Включён" } else { "Выключен" }), "Антивирус: $(if ($mp.AntivirusEnabled) { 'Вкл' } else { 'Выкл' })", "Сигнатуры: $($mp.AntivirusSignatureVersion)", "Обновлено: $($mp.AntivirusSignatureLastUpdated)")
        Add-GridRow @("Defender: Scan", "QuickScan: $($mp.QuickScanEndTime)", "FullScan: $($mp.FullScanEndTime)", "Tamper: $(if ($mp.IsTamperProtected) { 'Вкл' } else { 'Выкл' })", "Age: $($mp.AntivirusSignatureAge) дн.")
    } catch { Add-GridRow @("Defender", "Недоступно", "-", "-", "-") }

    Add-SectionHeader "БРАНДМАУЭР" $colSec3
    try {
        foreach ($p in Get-NetFirewallProfile -ErrorAction Stop) {
            Add-GridRow @("Firewall: $($p.Name)", $(if ($p.Enabled) { "Включён" } else { "Выключен" }), "DefaultInbound=$($p.DefaultInboundAction)", "DefaultOutbound=$($p.DefaultOutboundAction)", "-")
        }
    } catch { Add-GridRow @("Firewall", "Недоступно", "-", "-", "-") }
    $grid.ClearSelection()
}

# ---------- Обновления ----------
function Show-Updates {
    Add-Columns @("Тип", "Параметр", "Значение", "Детали") @(120, 220, 190, 0)

    Add-SectionHeader "ВЕРСИЯ ОС" $colUpd
    try {
        $reg = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
        $curBuild = [int]$reg.CurrentBuild
        $ubr = [int]$reg.UBR
        $build = "$curBuild.$ubr"
        $friendlyName = Get-WindowsFriendlyName
        Add-GridRow @("ОС", "Версия", "$friendlyName $($reg.DisplayVersion)", "$build")
    } catch { Add-GridRow @("ОС", "Версия", "Недоступно", "-") }

    Add-SectionHeader "УСТАНОВЛЕННЫЕ ОБНОВЛЕНИЯ" $colUpd2
    try {
        $hotfixes = Get-HotFix | Sort-Object InstalledOn -Descending
        $last = $hotfixes | Select-Object -First 1
        foreach ($h in ($hotfixes | Select-Object -First 15)) {
            $date = if ($h.InstalledOn) { $h.InstalledOn.ToString("dd.MM.yyyy") } else { "-" }
            Add-GridRow @("HotFix", $h.HotFixID, $h.Description, "$date | $($h.InstalledBy)")
        }
        if ($last -and $last.InstalledOn) {
            $days = [math]::Round(((Get-Date) - $last.InstalledOn).TotalDays, 1)
            $status = if ($days -le 35) { "Свежее" } elseif ($days -le 70) { "Отстаёт" } else { "Сильно отстаёт" }
            Add-GridRow @("Сводка", "Последнее обновление", "$($last.HotFixID) ($($last.InstalledOn.ToString('dd.MM.yyyy')))", "Прошло дней: $days | $status")
        }
    } catch { Add-GridRow @("HotFix", "Список", "Недоступно", "-") }

    Add-SectionHeader "BASELINE KB" $colUpd
    $baselineKBs = @("KB5132061", "KB5143578", "KB5141820")
    try {
        $installed = Get-HotFix | Select-Object -ExpandProperty HotFixID
        foreach ($kb in $baselineKBs) {
            $ok = $installed -contains $kb
            Add-GridRow @("Baseline", $kb, $(if ($ok) { "Установлен" } else { "НЕ установлен" }), $(if ($ok) { "-" } else { "Требуется проверить актуальность" }))
        }
    } catch { Add-GridRow @("Baseline", "Сравнение", "Недоступно", "-") }

    Add-SectionHeader "СЛУЖБА WINDOWS UPDATE" $colUpd2
    try {
        $wu = Get-Service wuauserv -ErrorAction Stop
        Add-GridRow @("WU", "Служба Windows Update", $wu.Status, "StartType: $($wu.StartType)")
    } catch { Add-GridRow @("WU", "Служба", "Недоступно", "-") }
    $grid.ClearSelection()
}

# ---------- Кнопки навигации ----------
$sections = @(
    @{ Name = "Сведения о системе"; Action = { Show-SystemInfo } },
    @{ Name = "ОЗУ";                Action = { Show-RAM } },
    @{ Name = "Диски";              Action = { Show-Disks } },
    @{ Name = "Видео";              Action = { Show-GPU } },
    @{ Name = "Температура";        Action = { Show-Temperatures } },
    @{ Name = "Сеть";               Action = { Show-Net } },
    @{ Name = "Батарея";            Action = { Show-Battery } },
    @{ Name = "Безопасность";       Action = { Show-Security } },
    @{ Name = "Обновления";         Action = { Show-Updates } }
)

$navButtons = @()
$y = 8
foreach ($s in $sections) {
    $btn = New-Object FlatNavButton
    $btn.Text = $s.Name
    $btn.Width = 204
    $btn.Height = 34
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
        Invoke-Command -ScriptBlock $sender.Tag
        $lblStatus.Text = "Обновлено: $(Get-Date -Format 'HH:mm:ss')"
    })
    $left.Controls.Add($btn)
    $navButtons += $btn
    $y += 38
}

# ---------- Обновить ----------
$script:currentSection = "Сведения о системе"
$btnRefresh.Add_Click({
    switch ($script:currentSection) {
        "Сведения о системе" { Show-SystemInfo }
        "ОЗУ"                { Show-RAM }
        "Диски"              { Show-Disks }
        "Видео"              { Show-GPU }
        "Температура"        { Show-Temperatures }
        "Сеть"               { Show-Net }
        "Батарея"            { Show-Battery }
        "Безопасность"       { Show-Security }
        "Обновления"         { Show-Updates }
    }
    $lblStatus.Text = "Обновлено: $(Get-Date -Format 'HH:mm:ss')"
})

# ---------- Сохранить в TXT ----------
$btnSave.Add_Click({
    $dlg = New-Object System.Windows.Forms.SaveFileDialog
    $dlg.Filter = "Text files (*.txt)|*.txt"
    $dlg.FileName = "HardwareInfo_$($script:currentSection).txt"
    if ($dlg.ShowDialog() -eq "OK") {
        $sb = New-Object System.Text.StringBuilder
        [void]$sb.AppendLine("Раздел: $($script:currentSection)")
        [void]$sb.AppendLine(("=" * 70))
        $headers = ($grid.Columns | ForEach-Object { $_.HeaderText }) -join "`t"
        [void]$sb.AppendLine($headers)
        foreach ($row in $grid.Rows) {
            $cells = @()
            foreach ($c in $row.Cells) { $cells += $c.Value }
            [void]$sb.AppendLine(($cells -join "`t"))
        }
        $sb.ToString() | Out-File $dlg.FileName -Encoding UTF8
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