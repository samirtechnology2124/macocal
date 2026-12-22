Add-Type -AssemblyName System.Drawing
function Export-MacoMark($file,$size,$banner=$false){
 $w=if($banner){1024}else{$size}
 $b=[Drawing.Bitmap]::new($w,$size)
 $g=[Drawing.Graphics]::FromImage($b)
 $g.SmoothingMode="AntiAlias"
 $g.Clear([Drawing.ColorTranslator]::FromHtml('#101828'))
 $brush=[Drawing.SolidBrush]::new([Drawing.ColorTranslator]::FromHtml('#36D6C3'))
 $s=$size/108
 if($banner){$g.TranslateTransform(0,50);$s=3.7}
 $g.ScaleTransform($s,$s)
 $g.FillPolygon($brush,[Drawing.Point[]]@([Drawing.Point]::new(24,78),[Drawing.Point]::new(24,30),[Drawing.Point]::new(34,30),[Drawing.Point]::new(54,52),[Drawing.Point]::new(74,30),[Drawing.Point]::new(84,30),[Drawing.Point]::new(84,78),[Drawing.Point]::new(73,78),[Drawing.Point]::new(73,47),[Drawing.Point]::new(54,68),[Drawing.Point]::new(35,47),[Drawing.Point]::new(35,78)))
 foreach($y in 28,37){$g.FillRectangle([Drawing.Brushes]::White,46,$y,16,5)}
 if($banner){
 $g.ResetTransform()
 $g.DrawString("MACOCALC",[Drawing.Font]::new("Segoe UI",[single]61,[Drawing.FontStyle]::Bold),[Drawing.Brushes]::White,380,154)
 $g.DrawString("Offline scientific calculator",[Drawing.Font]::new("Segoe UI",26),$brush,390,274)
 }
 $g.Dispose()
 $b.Save("$pwd/$file",[Drawing.Imaging.ImageFormat]::Png)
 $b.Dispose()
}
Export-MacoMark brand/play.png 512
Export-MacoMark brand/feature.png 500 $true
$i=0
foreach($density in 'mdpi','hdpi','xhdpi','xxhdpi','xxxhdpi'){ Export-MacoMark "android/app/src/main/res/mipmap-$density/ic_launcher.png" @(48,72,96,144,192)[$i];$i++ }
