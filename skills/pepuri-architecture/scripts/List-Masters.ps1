param([string]$Pattern='Exchange|Router|Firewall|Domain Controller|Laptop',[string]$Folder="$env:ProgramFiles/Microsoft Office/root/Office16/Visio Content/1033")
$ErrorActionPreference='Stop'
foreach($f in Get-ChildItem -LiteralPath $Folder -Recurse -File -Filter *.vssx){
 if(!$f.Length){continue}
 $archive=$null
 try{
  $archive=[IO.Compression.ZipFile]::OpenRead($f.FullName)
  $entry=$archive.GetEntry('visio/masters/masters.xml')
  if(!$entry){continue}
  $reader=[IO.StreamReader]::new($entry.Open())
  try{[xml]$index=$reader.ReadToEnd()}finally{$reader.Dispose()}
  foreach($master in $index.Masters.Master){
   if($master.NameU -match $Pattern){[pscustomobject]@{Stencil=$f.BaseName;Master=$master.NameU;Path=$f.FullName}}
  }
 }catch{Write-Warning "$($f.Name) could not be read."}finally{if($archive){$archive.Dispose()}}
}
