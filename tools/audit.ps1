$ErrorActionPreference='Stop'
$root='android/app/src/main'
foreach($file in 'backup','extraction'){
 [xml]$rules=Get-Content "$root/res/xml/$file.xml" -Raw
 $groups=if($file -eq 'backup'){$rules.DocumentElement}else{$rules.SelectNodes('/data-extraction-rules/*')}
 foreach($group in $groups){
 foreach($domain in 'root','file','database','sharedpref','external','device_root','device_file','device_database','device_sharedpref'){
 if(!$group.SelectSingleNode("exclude[@domain='$domain' and @path='.']")){throw "Missing $domain"}
 }
 }
}
if(Select-String -Path lib/*.dart,"$root/kotlin/com/macoprimeventures/macocalc/*.kt" -Pattern 'dart:io|HttpClient|java.net|WebView|Firebase|analytics\.|debugPrint\(|Log\.[diwe]\('){throw 'Review sensitive API'}
Write-Output 'Source pattern and exclusion checks passed'
$manifest=Get-ChildItem build/app/intermediates/merged_manifests/release -Filter AndroidManifest.xml -Recurse | Select-Object -First 1
if(!$manifest){throw 'Merged release manifest unavailable'}
[xml]$xml=Get-Content $manifest.FullName -Raw
if($xml.SelectNodes('//*[starts-with(name(),"uses-permission")]').Count){throw 'Review permissions'}
$a=$xml.manifest.application
if($a.allowBackup -ne 'false' -or $a.fullBackupContent -ne '@xml/backup' -or $a.dataExtractionRules -ne '@xml/extraction'){throw 'Backup protection missing'}
Write-Output "Merged release manifest has no requested permissions and references backup exclusions. $manifest"