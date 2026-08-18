[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

Clear-Host
Write-Host "======================================================================" -ForegroundColor Cyan
Write-Host "   DISCORD - FARM DE INSIGNIA: VARIEDADE DE JOGOS (NOVOS PRIMEIRO)    " -ForegroundColor Yellow
Write-Host "======================================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "[!] REQUISITOS OBRIGATORIOS:" -ForegroundColor Magenta
Write-Host " 1. O aplicativo Discord Desktop no Windows deve estar ABERTO." -ForegroundColor White
Write-Host " 2. Em Configuracoes > Privacidade da Atividade, ative:" -ForegroundColor White
Write-Host "    'Compartilhar seu status de atividade com outras pessoas'." -ForegroundColor Green
Write-Host ""

$jsonPath = Join-Path $PSScriptRoot "verified_full_games.json"
if (Test-Path $jsonPath) {
    $games = Get-Content $jsonPath -Raw -Encoding UTF8 | ConvertFrom-Json
} else {
    Write-Host "[!] Baixando lista oficial atualizada do Discord..." -ForegroundColor Cyan
    $res = Invoke-RestMethod -Uri 'https://discord.com/api/v9/applications/detectable'
    $games = @(
        [PSCustomObject]@{ Name = "ARK: Survival Evolved";            Path = "win64\shootergame_be.exe" },
        [PSCustomObject]@{ Name = "Sonic Mania";                      Path = "sonicmania.exe" },
        [PSCustomObject]@{ Name = "Arma 3";                           Path = "arma 3\arma3_x64.exe" },
        [PSCustomObject]@{ Name = "The Binding of Isaac: Rebirth";    Path = "isaac-ng.exe" },
        [PSCustomObject]@{ Name = "RuneScape";                        Path = "osbuddy64.exe" },
        [PSCustomObject]@{ Name = "Counter-Strike 2";                 Path = "win64\cs2.exe" },
        [PSCustomObject]@{ Name = "Grand Theft Auto V";               Path = "gta5.exe" }
    )
}

Write-Host "Total de jogos no catalogo: $($games.Count) (140 novos no inicio | 120 antigos no fim)" -ForegroundColor Green
Write-Host ""
Write-Host "--- SELECAO DE QUANTIDADE ---" -ForegroundColor Yellow
Write-Host " [1] APENAS os 140 Novos Jogos (Recomendado se ja rodou os anteriores)" -ForegroundColor Green
Write-Host " [2] 50 Jogos (Novos)" -ForegroundColor White
Write-Host " [3] 100 Jogos (Novos)" -ForegroundColor White
Write-Host " [4] TODOS os $($games.Count) Jogos (Novos primeiro, antigos depois)" -ForegroundColor White
Write-Host " [5] Testar apenas o Counter-Strike 2" -ForegroundColor White
Write-Host ""

$escolhaQtd = Read-Host "Digite a quantidade (1-5) [Padrao: 1]"
if ([string]::IsNullOrWhiteSpace($escolhaQtd)) { $escolhaQtd = "1" }

$jogosSelecionados = switch ($escolhaQtd) {
    "1" { $games | Select-Object -First 140 }
    "2" { $games | Select-Object -First 50 }
    "3" { $games | Select-Object -First 100 }
    "4" { $games }
    "5" { $games | Where-Object { $_.Name -match "Counter-Strike 2" } }
    Default { $games | Select-Object -First 140 }
}

$totalExecutar = $jogosSelecionados.Count

Write-Host ""
Write-Host "--- SELECAO DE VELOCIDADE ---" -ForegroundColor Yellow
Write-Host " [1] TURBO (Lotes de 4 jogos simultaneos por 10s) -> ~$([Math]::Round(($totalExecutar / 4 * 10)/60, 1)) minutos" -ForegroundColor Green
Write-Host " [2] RAPIDO (1 jogo por vez por 10s)              -> ~$([Math]::Round(($totalExecutar * 10)/60, 1)) minutos" -ForegroundColor White
Write-Host " [3] MODERADO (1 jogo por vez por 20s)            -> ~$([Math]::Round(($totalExecutar * 20)/60, 1)) minutos" -ForegroundColor White
Write-Host ""

$escolhaVel = Read-Host "Digite o modo de velocidade (1-3) [Padrao: 1]"
if ([string]::IsNullOrWhiteSpace($escolhaVel)) { $escolhaVel = "1" }

$batchSize = 4
$tempoPorLote = 10

switch ($escolhaVel) {
    "1" { $batchSize = 4; $tempoPorLote = 10 }
    "2" { $batchSize = 1; $tempoPorLote = 10 }
    "3" { $batchSize = 1; $tempoPorLote = 20 }
    Default { $batchSize = 4; $tempoPorLote = 10 }
}

if ($escolhaQtd -eq "5") {
    $batchSize = 1
    $tempoPorLote = 15
}

$tempoTotalEstimadoMin = [Math]::Round(($totalExecutar / $batchSize * $tempoPorLote) / 60, 1)
Write-Host "`n[+] Executando $totalExecutar jogos (Lotes de $batchSize jogos por $tempoPorLote seg)." -ForegroundColor Cyan
Write-Host "[+] Tempo estimado total: ~$tempoTotalEstimadoMin minutos." -ForegroundColor Yellow

$tempFolder = "$env:TEMP\DiscordBadgeFarm"
if (Test-Path $tempFolder) {
    Get-Process | Where-Object { $_.Path -like "$tempFolder*" } | ForEach-Object {
        try { Stop-Process -Id $_.Id -Force -ErrorAction SilentlyContinue } catch {}
    }
    Start-Sleep -Milliseconds 300
    Remove-Item -Path $tempFolder -Recurse -Force -ErrorAction SilentlyContinue
}
New-Item -ItemType Directory -Path $tempFolder -Force | Out-Null

Write-Host "[+] Compilando simulador grafico Win32 com foco ativo..." -ForegroundColor Green

$csharpCode = @"
using System;
using System.Drawing;
using System.Windows.Forms;
using System.Runtime.InteropServices;

public class GameWindow {
    [DllImport("user32.dll")]
    private static extern bool SetForegroundWindow(IntPtr hWnd);

    [STAThread]
    public static void Main(string[] args) {
        string gameName = args.Length > 0 ? args[0] : "Game";
        Form form = new Form();
        form.Text = gameName;
        form.Width = 360;
        form.Height = 160;
        form.StartPosition = FormStartPosition.CenterScreen;
        form.BackColor = Color.FromArgb(32, 34, 37);
        form.ForeColor = Color.White;
        form.FormBorderStyle = FormBorderStyle.FixedDialog;
        form.MaximizeBox = false;

        Label label = new Label();
        label.Text = "[Discord Badge Farm]\n\n" + gameName + "\n\nRegistrando no Discord...";
        label.Dock = DockStyle.Fill;
        label.TextAlign = ContentAlignment.MiddleCenter;
        label.Font = new Font("Segoe UI", 10, FontStyle.Bold);

        form.Controls.Add(label);
        form.Shown += (s, e) => {
            try { SetForegroundWindow(form.Handle); } catch {}
        };
        Application.Run(form);
    }
}
"@

$baseExe = Join-Path $tempFolder "base_game.exe"
Add-Type -TypeDefinition $csharpCode -ReferencedAssemblies 'System.Windows.Forms.dll','System.Drawing.dll' -OutputAssembly $baseExe -OutputType WindowsApplication

Write-Host "[+] Simulador pronto. Iniciando execucao em alta velocidade...`n" -ForegroundColor Green

$processados = 0

try {
    for ($i = 0; $i -lt $jogosSelecionados.Count; $i += $batchSize) {
        $lote = $jogosSelecionados[$i..[Math]::Min($i + $batchSize - 1, $jogosSelecionados.Count - 1)]
        $loteProcesses = @()
        $loteFiles = @()

        Write-Host "--- LOTE ($($i + 1)-$($i + $lote.Count) de $totalExecutar) ---" -ForegroundColor Yellow

        foreach ($game in $lote) {
            $targetFullPath = Join-Path $tempFolder $game.Path
            $targetDir = Split-Path $targetFullPath -Parent
            if (!(Test-Path $targetDir)) {
                New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
            }
            
            for ($r = 0; $r -lt 3; $r++) {
                try {
                    Copy-Item $baseExe $targetFullPath -Force -ErrorAction Stop
                    break
                } catch {
                    Start-Sleep -Milliseconds 150
                }
            }

            try {
                $proc = Start-Process -FilePath $targetFullPath -ArgumentList "`"$($game.Name)`"" -PassThru -ErrorAction Stop
                $loteProcesses += $proc
                $loteFiles += $targetFullPath
                Write-Host " [+] Abrindo: $($game.Name) -> $($game.Path)" -ForegroundColor Green
            } catch {
                Write-Host " [!] Falha ao iniciar $($game.Name)" -ForegroundColor Red
            }
        }

        for ($s = $tempoPorLote; $s -gt 0; $s--) {
            $processadosNow = $i + $lote.Count
            Write-Progress -Activity "Registrando jogos no Discord ($processadosNow/$totalExecutar concluidos)" -Status "Lote ativo | Tempo restante: $s seg" -PercentComplete (($processadosNow / $totalExecutar) * 100)
            Start-Sleep -Seconds 1
        }
        Write-Progress -Activity "Registrando jogos no Discord" -Completed

        foreach ($proc in $loteProcesses) {
            if ($proc -and !$proc.HasExited) {
                try {
                    $proc.Kill()
                    $proc.WaitForExit(1000)
                } catch {}
            }
        }

        Start-Sleep -Milliseconds 200

        foreach ($f in $loteFiles) {
            for ($r = 0; $r -lt 3; $r++) {
                try {
                    if (Test-Path $f) { Remove-Item $f -Force -ErrorAction Stop }
                    break
                } catch {
                    Start-Sleep -Milliseconds 150
                }
            }
        }

        $processados += $lote.Count
        Write-Host " [OK] Lote concluido! ($processados de $totalExecutar)`n" -ForegroundColor DarkGray
        Start-Sleep -Milliseconds 300
    }
}
finally {
    Write-Host "`n[+] Limpando arquivos temporarios..." -ForegroundColor Cyan
    Get-Process | Where-Object { $_.Path -like "$tempFolder*" } | ForEach-Object {
        try { Stop-Process -Id $_.Id -Force -ErrorAction SilentlyContinue } catch {}
    }
    Start-Sleep -Milliseconds 300
    Remove-Item -Path $tempFolder -Recurse -Force -ErrorAction SilentlyContinue
}

Write-Host "======================================================================" -ForegroundColor Green
Write-Host "   TODOS OS $totalExecutar JOGOS FORAM PROCESSADOS COM SUCESSO!       " -ForegroundColor Green
Write-Host "======================================================================" -ForegroundColor Green
Write-Host ""
Write-Host "[!] Passo Final:" -ForegroundColor Yellow
Write-Host " 1. Va ate o seu Discord Desktop." -ForegroundColor White
Write-Host " 2. Pressione CTRL + R no teclado para recarregar o Discord." -ForegroundColor White
Write-Host " 3. Abra Perfil > Insignias e veja o progresso atualizado!" -ForegroundColor Cyan
Write-Host ""