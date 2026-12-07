# Met a jour FB_PAGE_ACCESS_TOKEN dans .env.facebook a partir du jeton de l'utilisateur
# systeme "Newsletterbot" copie dans le presse-papiers. Le jeton n'est jamais affiche.
#
# Usage :
#   1. Meta Business Suite > Parametres > Utilisateurs systeme > Newsletterbot > Generate token
#      (app ImmoBF Africa Publisher, expiration Never,
#       pages_show_list + pages_read_engagement + pages_manage_posts), puis cliquer sur Copy.
#   2. Sans rien copier d'autre, TAPER dans PowerShell (ne pas coller cette commande) :
#        cd C:\Code\immobf-africa
#        .\scripts\set-fb-token.ps1
#
# Le fichier .env.facebook n'est modifie que si Facebook confirme que le jeton de page fonctionne.
# Fichier volontairement en ASCII (lu par Windows PowerShell 5.1).

$ErrorActionPreference = "Stop"
$root   = "C:\Code\immobf-africa"
$envFile = Join-Path $root ".env.facebook"
$pageId = "1231000666764203"

$su = (Get-Clipboard -Raw)
if ($su) { $su = $su.Trim() }
Set-Clipboard -Value " "
if (-not $su -or $su.Length -lt 50) {
    Write-Host "Presse-papiers vide ou trop court ($($su.Length) caracteres) : rien n'a ete modifie."
    Write-Host "Recopiez le jeton (bouton Copy) puis TAPEZ la commande sans la coller."
    exit 1
}

try {
    $page = (Invoke-RestMethod "https://graph.facebook.com/v20.0/me/accounts?access_token=$su").data |
            Where-Object id -eq $pageId
} catch {
    Write-Host "Facebook refuse le jeton :" $_.ErrorDetails.Message
    exit 1
}
if (-not $page) {
    Write-Host "Jeton accepte, mais la page n'est pas attribuee a l'utilisateur systeme : rien n'a ete modifie."
    exit 1
}

try {
    $check = Invoke-RestMethod "https://graph.facebook.com/v20.0/$($pageId)?fields=name&access_token=$($page.access_token)"
} catch {
    Write-Host "Le jeton de page ne fonctionne pas :" $_.ErrorDetails.Message
    exit 1
}

$lines = Get-Content $envFile
if (-not ($lines -match '^FB_PAGE_ACCESS_TOKEN=')) { $lines += "FB_PAGE_ACCESS_TOKEN=" }
$lines = $lines -replace '^FB_PAGE_ACCESS_TOKEN=.*', "FB_PAGE_ACCESS_TOKEN=$($page.access_token)"
[IO.File]::WriteAllLines($envFile, $lines, (New-Object Text.UTF8Encoding $false))

Write-Host "Jeton valide pour :" $check.name "- .env.facebook mis a jour"
