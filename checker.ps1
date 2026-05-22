# --- Configuration ---
$InputFile = "list.txt"
$OutputFile = "disponibles.txt"
$DelaySeconds = 3 

if (-not (Test-Path $InputFile)) {
    Write-Host "Erreur : Le fichier $InputFile est introuvable." -ForegroundColor Red
    exit
}

Write-Host "--- Verification RDAP en cours ---" -ForegroundColor Cyan
Write-Host "Patientez, verification de la liste..." -ForegroundColor Gray

$domains = Get-Content $InputFile

foreach ($entry in $domains) {
    $domain = $entry.Trim().ToLower()
    
    if ([string]::IsNullOrWhiteSpace($domain)) { continue }

    if (-not $domain.EndsWith(".com")) {
        $domain = $domain + ".com"
    }

    Write-Host "Verification de [$domain]... " -NoNewline

    $url = "https://rdap.verisign.com/com/v1/domain/$domain"

    try {
        $response = Invoke-WebRequest -Uri $url -Method Get -ErrorAction Stop -UseBasicParsing
        Write-Host "PRIS" -ForegroundColor Yellow
    }
    catch {
        # 404 signifie que le domaine n'existe pas dans la base
        if ($_.Exception.Response.StatusCode -eq "NotFound") {
            Write-Host "LIBRE !" -ForegroundColor Green
            $domain | Out-File -FilePath $OutputFile -Append
        }
        elseif ($_.Exception.Response.StatusCode -eq "TooManyRequests") {
            Write-Host "STOP : Trop de requetes. Augmentez le delai." -ForegroundColor Red
        }
        else {
            Write-Host "ERREUR ($($_.Exception.Response.StatusCode))" -ForegroundColor Gray
        }
    }

    Start-Sleep -Seconds $DelaySeconds
}

Write-Host "`n--- Termine ! Resultats dans $OutputFile ---" -ForegroundColor Cyan