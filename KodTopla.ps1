# com.karaosman.geometri_olcer | mkmusti@gmail.com
# �zellik: Proje dosyalar�n� 50 KB'l�k par�alar halinde UTF-8 olarak kodlar.txt'ye toplar.

# Konsol ��kt� kodlamas�n� UTF-8 yap
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8

# Ayarlar
$dosyaAdiBaslangic = "kodlar"
$limitByte = 50 * 1024  # 50 KB
$partIndex = 1
$uzantilar = @("*.dart", "*.yaml", "*.xml", "*.gradle", "*.kts")

# Eski ��kt� dosyalar�n� temizle (kodlar.txt veya kodlar_part*.txt)
Get-ChildItem -Filter "$dosyaAdiBaslangic*.txt" | Remove-Item

Write-Host "Proje dosyalar� taran�yor ve par�al� dosyalar olu�turuluyor..." -ForegroundColor Cyan

# Dosyalar� tara
$dosyalar = Get-ChildItem -Recurse -Include $uzantilar | Where-Object { 
    $_.FullName -notmatch "node_modules|\.git|\.idea|build|android\.gradle|\.dart_tool" 
}

# Mevcut part dosyas�n�n tam yolunu d�nd�ren yard�mc� fonksiyon
function Get-CurrentPartPath {
    param($index)
    return Join-Path -Path $PSScriptRoot -ChildPath "$dosyaAdiBaslangic`_part$index.txt"
}

$suAnkiCikti = Get-CurrentPartPath $partIndex

foreach ($dosya in $dosyalar) {
    # Dosya yolunu g�rece yap
    $goreceliYol = Resolve-Path -Path $dosya.FullName -Relative
    
    # ��eri�i oku
    try {
        $dosyaIcerigi = Get-Content -Path $dosya.FullName -Encoding utf8 -Raw
        
        # Ba�l�k ve i�eri�i birle�tir
        $baslik = "`r`n" + ("=" * 80) + "`r`n"
        $baslik += "DOSYA YOLU: $goreceliYol`r`n"
        $baslik += ("=" * 80) + "`r`n"
        $tamMetin = $baslik + $dosyaIcerigi
        
        # Metnin byte boyutunu hesapla (UTF-8)
        $metinByteSize = [System.Text.Encoding]::UTF8.GetByteCount($tamMetin)
        
        # Mevcut dosya boyutunu kontrol et
        $mevcutBoyut = 0
        if (Test-Path $suAnkiCikti) {
            $mevcutBoyut = (Get-Item $suAnkiCikti).Length
        }
        
        # E�er ekleme yap�ld���nda limit a��l�yorsa yeni part'a ge�
        # (Not: E�er tek bir dosya 50KB'dan b�y�kse, o dosya mecburen kendi part'�nda limiti a�acakt�r)
        if (($mevcutBoyut + $metinByteSize) -gt $limitByte -and $mevcutBoyut -gt 0) {
            $partIndex++
            $suAnkiCikti = Get-CurrentPartPath $partIndex
            Write-Host "--- Limit a��ld�, yeni dosyaya ge�iliyor: Part $partIndex ---" -ForegroundColor Yellow
        }
        
        # ��eri�i yaz
        $tamMetin | Out-File -FilePath $suAnkiCikti -Append -Encoding utf8
        Write-Host "Eklendi ($($goreceliYol)): Part $partIndex" -ForegroundColor Green
        
    } catch {
        Write-Host "Hata: $($dosya.FullName) i�lenirken bir sorun olu�tu!" -ForegroundColor Red
    }
}

Write-Host "`r`n��lem ba�ar�yla tamamland�! Toplam $partIndex dosya olu�turuldu." -ForegroundColor Yellow