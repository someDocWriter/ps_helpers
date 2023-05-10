."H:\xml_script\include\start.ps1"


$myPath="$sandbox\matlab\doc\src\toolbox\shareddoc\polyspace"


$paths=Get-ChildItem -path $myPath -directory -recurse |
? {(Get-ChildItem $_.fullname | ? {$_.mode -match "r"})  } | 
? {$_.fullname -notmatch ".+\\internal(\\.+)*|.+\\future_releases(\\.+)*"} 

foreach($path in $paths.fullname){
    $path =$path -replace "\\", "/" -replace ".+/matlab", ("wildcard $"+"(MATLAB)")
    $path="`$("+$path+"/*) \"
    $path

}