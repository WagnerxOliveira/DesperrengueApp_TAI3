# Renderiza o deck para PDF (LibreOffice headless) e PNG por slide (PyMuPDF) para inspeção visual.
param([string]$Soffice = "C:\Users\Wagner Oliveira\.gemini\antigravity\brain\237fe813-e828-4fcd-a6da-8bc29b8f1f41\scratch\tools\lo\program\soffice.exe")
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$pptx = Join-Path $root 'Desperrengue_Pitch_10min.pptx'
$render = Join-Path $root 'render'
New-Item -ItemType Directory -Force $render | Out-Null
$profile = "file:///" + ((Join-Path $env:TEMP 'lo_profile_pitch') -replace '\\','/')
& $Soffice "-env:UserInstallation=$profile" --headless --convert-to pdf --outdir $render $pptx | Out-Null
$pdf = Join-Path $render 'Desperrengue_Pitch_10min.pdf'
& (Join-Path $PSScriptRoot '.venv\Scripts\python.exe') -c @"
import pymupdf, sys, os
d = pymupdf.open(r'$pdf')
out = r'$render'
for i, p in enumerate(d):
    p.get_pixmap(dpi=110).save(os.path.join(out, f'slide_{i+1:02d}.png'))
print('pages', len(d))
"@
