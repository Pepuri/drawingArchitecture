param(
 [Parameter(Mandatory)][string]$Spec,
 [Parameter(Mandatory)][string]$OutDir,
 [ValidateSet('ko','en')][string[]]$Languages=@('en'),
 [string]$StencilDir = "$env:ProgramFiles/Microsoft Office/root/Office16/Visio Content/1033"
)
$ErrorActionPreference='Stop'
$raw=Get-Content -LiteralPath $Spec -Raw -Encoding utf8
$m=$raw|ConvertFrom-Json
if($m.name -notmatch '^[A-Za-z0-9_-]+$'){throw 'Invalid filename'}
foreach($ip in [regex]::Matches($raw,'(?<![\d.])(?:\d{1,3}\.){3}\d{1,3}(?![\d.])')){
 if($ip.Value -notmatch '^(10\.|172\.(1[6-9]|2\d|3[01])\.|192\.168\.|192\.0\.2\.|198\.51\.100\.|203\.0\.113\.)'){throw 'Review and mask public IPv4 addresses before rendering.'}
}
$dir=[IO.Directory]::CreateDirectory($OutDir).FullName
foreach($lang in $Languages){foreach($ext in 'vsdx','png'){if(Test-Path "$dir/$($m.name)-$lang.$ext"){throw 'Use a new name or output folder to preserve previous versions.'}}}
$colors=@{ink='RGB(28,48,66)';mute='RGB(67,85,101)';web='RGB(0,99,178)';receive='RGB(0,107,79)';send='RGB(170,64,14)';rule='RGB(181,198,210)'}
if($m.palette){
 foreach($key in $m.palette.PSObject.Properties){
  if($key.Value -notmatch '^[0-9a-fA-F]{6}$'){throw 'Invalid RGB'}
  $rgb=0,2,4 | ForEach-Object {[Convert]::ToInt32($key.Value.Substring($_,2),16)}
  $colors[$key.Name]="RGB($($rgb -join ','))"
 }
}
function Set-EquipmentFill($part,$fill){
 $part.CellsU('FillForegnd').FormulaForceU=$fill
 if($part.Type -eq 2){foreach($child in $part.Shapes){Set-EquipmentFill $child $fill}}
}
function Set-VCell($shape,$key,$formula){$shape.CellsU($key).FormulaU=[string]$formula}
function New-VLabel($x,$y,$width,$value,$size,$color,$bold,$anchor,$align){
 if($value -is [array]){$value=$value[[int]($lang -eq 'en')]}
 $height=$size*2.45
 $s=$page.DrawRectangle(($x-$width/2)/100,($m.h-$y-$height/2)/100,($x+$width/2)/100,($m.h-$y+$height/2)/100)
 $s.Text=[string]$value
 Set-VCell $s LinePattern 0
 Set-VCell $s FillPattern 0
 Set-VCell $s Char.Size "$size pt"
 Set-VCell $s Char.Color $colors[$color]
 Set-VCell $s Char.Style $bold
 if($null -eq $align){$align=1}
 Set-VCell $s Para.HorzAlign $align
 if($anchor){
   $parent=$items[$anchor]
   if(!$parent){throw "Missing label anchor $anchor"}
   foreach($axis in 'X','Y'){
    $key="Pin$axis"
    $offset=($s.CellsU($key).ResultIU-$parent.CellsU($key).ResultIU).ToString('0.######',[CultureInfo]::InvariantCulture)
    Set-VCell $s $key "Sheet.$($parent.ID)!$key+($offset in)"
   }
 }
 Set-VCell $s VerticalAlign 1
 foreach($key in 'LeftMargin','RightMargin','TopMargin','BottomMargin'){Set-VCell $s $key 0}
}
function Get-VPoint($ref){
 if($ref[0] -is [string]){
  $sh=$items[$ref[0]]
  if(!$sh){throw "Unknown node $($ref[0])"}
  return @(($sh.CellsU('PinX').ResultIU+($ref[1]-0.5)*$sh.CellsU('Width').ResultIU),($sh.CellsU('PinY').ResultIU+($ref[2]-0.5)*$sh.CellsU('Height').ResultIU))
 }
 return @(($ref[0]/100),(($m.h-$ref[1])/100))
}
$app=New-Object -ComObject Visio.InvisibleApp
try{
 $app.AlertResponse=7
 $app.EventsEnabled=0
 $stencils=@{}
 foreach($node in $m.nodes){
  $st=$node[1]
  if($st -notmatch '^[a-zA-Z0-9_ ()-]+$'){throw 'Bad stencil'}
  if(!$stencils[$st]){
  $files=@()
  $installed=Join-Path $StencilDir "$st.vssx"
  if(!(Test-Path -LiteralPath $installed)){
   $files=@(foreach($folder in ($app.MyShapesPath -split ';')){
    if($folder -and (Test-Path -LiteralPath $folder)){
     Get-ChildItem -LiteralPath $folder -Recurse -File -Filter "$st.vssx"
    }
   })
  }
  if($files.Count -gt 1){throw "Ambiguous stencil $st"}
  $path=if($files.Count){$files[0].FullName}else{Join-Path $StencilDir "$st.vssx"}
  if(!(Test-Path -LiteralPath $path)){throw "Missing $st.vssx. Check -StencilDir and My Shapes."}
  $stencils[$st]=$app.Documents.OpenEx($path,70)}
 }
 foreach($lang in $Languages){
  $base="$dir/$($m.name)-$lang"
  $doc=$app.Documents.Add('')
  $page=$doc.Pages.Item(1)
  $page.Name=$m.name
  Set-VCell $page.PageSheet PageWidth "$($m.w/100) in"
  Set-VCell $page.PageSheet PageHeight "$($m.h/100) in"
  foreach($band in $m.bands){
   $z=$page.DrawRectangle(($band[0]/100),(($m.h-$band[3])/100),($band[2]/100),(($m.h-$band[1])/100))
   Set-VCell $z LinePattern 0
   Set-VCell $z FillPattern 1
   Set-VCell $z FillForegnd "RGB($($band[4]),$($band[5]),$($band[6]))"
   Set-VCell $z LockSelect 1

  }
  $items=@{}; $expectedPairs=@{}
  foreach($node in $m.nodes){
   $master=$stencils[$node[1]].Masters.ItemU($node[2])
   $s=$page.Drop($master,($node[3]/100),(($m.h-$node[4])/100))
   if($items.ContainsKey($node[0])){throw "Duplicate shape ID $($node[0])"}; $s.NameU=$node[0]; if($s.Text){$s.Text=""}
   $ratio=$s.CellsU('Height').ResultIU/$s.CellsU('Width').ResultIU
   $s.CellsU('Width').ResultIUForce=[double]($node[5]/100)
   $s.CellsU('Height').ResultIUForce=$node[5]*$ratio/100
   $s.CellsU('PinX').ResultIU=[double]($node[3]/100)
   $s.CellsU('PinY').ResultIU=[double](($m.h-$node[4])/100)
   if($m.deviceColors){
    $key=$m.deviceColors.($node[0])
    if($key){Set-EquipmentFill $s $colors[$key]}
   }
   $items[$node[0]]=$s
  }
  $expected=0
  foreach($link in $m.lines){
   if($link[8] -eq 'parallel'){
    foreach($end in 0,1){
     $ref=$link[$end]
     $height=$items[$ref[0]].CellsU('Height').ResultIU*100
     $ref[2]=0.5-$link[9]/$height
     if($ref[2] -lt 0 -or $ref[2] -gt 1){throw "Increase the height of $($ref[0]) for parallel links"}
    }
   }
   $a=Get-VPoint $link[0]
   $b=Get-VPoint $link[1]
   if($link.Count -gt 6 -and $null -ne $link[6]){
    if($link[8] -eq 'x'){
     $mid=$link[6]/100
     $pts=[double[]]@($a[0],$a[1],$mid,$a[1],$mid,$b[1],$b[0],$b[1])
    }else{
    $mid=($m.h-$link[6])/100
    $pts=[double[]]@($a[0],$a[1],$a[0],$mid,$b[0],$mid,$b[0],$b[1])
    }
    $s=$page.DrawPolyline($pts,8)
    Set-VCell $s FillPattern 0
   }else{$s=$page.DrawLine($a[0],$a[1],$b[0],$b[1])}
   foreach($i in 0,1){
    $r=$link[$i]
    if($r[0] -is [string]){
     $cell=@('BeginX','EndX')[$i]
     $s.CellsU($cell).GlueToPos($items[$r[0]],$r[1],$r[2])
     $expectedPairs["$($s.ID)/$cell"]=$items[$r[0]].ID; $expected++
    }
   }
   Set-VCell $s LineColor $colors[$link[2]]
   Set-VCell $s LineWeight "$($link[3]) pt"
   Set-VCell $s LinePattern $link[4]
   Set-VCell $s EndArrow $link[5]
   if($link[7]){if($items.ContainsKey($link[7])){throw "Duplicate connector ID $($link[7])"}; $items[$link[7]]=$s}
  }
  foreach($label in $m.labels){New-VLabel $label[0] $label[1] $label[2] $label[3] $label[4] $label[5] $label[6] $label[7] $label[8]}
  if($page.Connects.Count -lt $expected){throw "Missing glued endpoints $($page.Connects.Count) of $expected"}
  $doc.SaveAs("$base.vsdx")|Out-Null
  $doc.Close()
  $doc=$app.Documents.OpenEx("$base.vsdx",66)
  $p=$doc.Pages.Item(1)
  if($p.Connects.Count -lt $expected){throw 'Lost connections on reopen'}
  $foundPairs=@{}
  $zip=[IO.Compression.ZipFile]::OpenRead("$base.vsdx")
  try{
   $reader=[IO.StreamReader]::new($zip.GetEntry('visio/pages/page1.xml').Open())
   try{[xml]$xml=$reader.ReadToEnd()}finally{$reader.Dispose()}
   foreach($cn in $xml.PageContents.Connects.Connect){$foundPairs["$($cn.FromSheet)/$($cn.FromCell)"]=[int]$cn.ToSheet}
  }finally{$zip.Dispose()}
  foreach($key in $expectedPairs.Keys){
   if($foundPairs[$key] -ne $expectedPairs[$key]){throw "Wrong connection at $key"}
  }
  $app.Settings.SetRasterExportResolution(3,180,180,0)
  $p.Export("$base.png")
  Write-Output "$base  shapes=$($p.Shapes.Count) links=$($p.Connects.Count) expected=$expected"
  $doc.Close()
 }
}finally{if($doc){try{$doc.Saved=$true;$doc.Close()}catch{}};$app.Quit()}
