param([switch]$TestOnly,[switch]$HWiNFO)
# SideStage. Reads published monitoring data only. No elevation, network or installation.
$ErrorActionPreference = 'Stop'
function Read-SensorTable($reader) {
    if ($reader.ReadUInt32(0) -ne 0x4D41484D) {throw 'Unknown format'}
    $start=$reader.ReadUInt32(8)
    $count=$reader.ReadUInt32(12)
    $size=$reader.ReadUInt32(16)
    if ($start -lt 20 -or $count -gt 4096 -or $size -lt 1304 -or $size -gt 8192 -or ($start+$count*$size) -gt $reader.Capacity) {throw 'Invalid sensor table'}
    $values=@{}
    $bytes=New-Object byte[] 260
    for ($i=0;$i -lt $count;$i++) {
        $pos=$start+$i*$size
        $null=$reader.ReadArray([long]$pos,$bytes,0,260)
        $key=[Text.Encoding]::ASCII.GetString($bytes).Split([char]0)[0].Trim()
        if ($key -match '^(CPU|GPU[0-9]*) (temperature|usage)$') {
            $val=$reader.ReadSingle($pos+1300)
            if ($val -ge 0 -and $val -le 150 -and !$values.ContainsKey($key)) { $values[$key]=[math]::Round($val) }
        }
    }
    return $values
}
function Read-Afterburner {
    $map=[IO.MemoryMappedFiles.MemoryMappedFile]::OpenExisting('MAHMSharedMemory',[IO.MemoryMappedFiles.MemoryMappedFileRights]::Read)
    try {
        $view=$map.CreateViewAccessor(0,0,[IO.MemoryMappedFiles.MemoryMappedFileAccess]::Read)
        try { Read-SensorTable $view } finally { $view.Dispose() }
    } finally { $map.Dispose() }
}
function Read-Gadget {
    $values=@{}
    $g=Get-ItemProperty -LiteralPath 'HKCU:\SOFTWARE\HWiNFO64\VSB'
    foreach ($prop in $g.PSObject.Properties) {
        if ($prop.Name -notmatch '^Label([0-9]+)$') {continue}
        $id=$Matches[1]
        $name=([string]$prop.Value).Trim()
        $n=([string]$g.("ValueRaw"+$id)).Replace(',','.')
        if ($n -notmatch '^[0-9]+(\.[0-9]+)?$') {continue}
        $val=[math]::Round([double]$n)
        if ($val -gt 150) {continue}
        switch -Regex ($name) {
            '^Total CPU Usage$' {$values['CPU usage']=$val}
            '^(CPU Package|CPU \(Tctl/Tdie\)|CPU Die \(average\))$' {$values['CPU temperature']=$val}
            '^GPU Core Load$' {$values['GPU usage']=$val}
            '^GPU Temperature$' {$values['GPU temperature']=$val}
        }
    }
    return $values
}
function Format-Row($values) {
    foreach ($key in 'CPU usage','CPU temperature','GPU usage','GPU temperature') {
        $alt=$key.Replace('GPU ','GPU1 ')
        if ($values.ContainsKey($key)) {[string]$values[$key]}
        elseif ($values.ContainsKey($alt)) {[string]$values[$alt]}
        else {'-'}
    }
}
if ($TestOnly) {
    $map=[IO.MemoryMappedFiles.MemoryMappedFile]::CreateNew([guid]::NewGuid().ToString(),8192)
    $reader=$map.CreateViewAccessor()
    try {
        $reader.Write(0,[uint32]0x4D41484D)
        $reader.Write(8,[uint32]32)
        $reader.Write(12,[uint32]5)
        $reader.Write(16,[uint32]1324)
        $i=0
        foreach($key in 'CPU usage','CPU temperature','GPU1 usage','GPU1 temperature','CPU1 usage'){
            $pos=32+$i*1324
            $b=[Text.Encoding]::ASCII.GetBytes($key)
            $reader.WriteArray([long]$pos,$b,0,$b.Length)
            $reader.Write($pos+1300,[single](40+$i))
            $i++
        }
        $row=(Format-Row (Read-SensorTable $reader)) -join ' '
        if ($row -ne '40 41 42 43') {throw $row}
        Write-Output 'Mock Afterburner table passed'
    } finally {$reader.Dispose();$map.Dispose()}
    return
}
$file=Join-Path $PSScriptRoot 'OrchidReadings.txt'
$previous=''
Write-Host 'SideStage: CPU % / CPU C / GPU % / GPU C. Keep this window minimized. Ctrl+C stops.'
while ($true) {
    $source='AB'
    $values=@{}
    if (!$HWiNFO) {try {$values=Read-Afterburner} catch {}}
    if ($values.Count -eq 0) {
        $source='HWiNFO'
        try {$values=Read-Gadget} catch {}
    }
    if ($values.Count -eq 0) {$source='OFF'}
    $row=(Format-Row $values) -join ' '
    $state=$source+' '+($row -replace '[0-9]+','Y')
    if ($state -ne $previous) {
        Write-Host "$source  $row"
        if ($source -eq 'OFF') {Write-Host 'No shared sensors. Check Afterburner Monitoring or HWiNFO Gadget.'}
        $previous=$state
    }
    $now=[DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
    try {[IO.File]::WriteAllText($file,"$now $source $row",[Text.Encoding]::ASCII)} catch {Write-Warning 'Unable to update OrchidReadings.txt'}
    Start-Sleep -Seconds 1
}

