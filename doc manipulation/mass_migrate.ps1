
<#
This script asks you to select one of your existing sandboxes, then
to specify the path of a file you want to parse.
THe specified file is parsed for imagedata elements containing
'bugfinder' in their fileref attribute.
If there are results, you are then asked to specify a destination folder.
All the files pointed to by the imagedata filref are moved to the destination 
using perfoce commands and the the fileref attribute is updated accordingly.
#>
."\\mathworks\Public\Nadjib_Benatmane\scripts\include\start.ps1"

$path_to_parse=Read-Host -prompt "Enter path of file to parse relative to $sandbox\`n"
Write-host `n
$path_to_parse=$path_to_parse.replace("\\","\").trim()

$xml_to_parse= ( Select-Xml -Path $sandbox\$path_to_parse -XPath / ).Node;

$imagedatas=$xml_to_parse.SelectNodes("//ns:imagedata[contains(@fileref,'bugfinder')]", $ns)
if(-not($imagedatas.count)) {Write-host No files found.; return}
p4 edit $sandbox\$path_to_parse
Write-host Found $imagedatas.count matching files

$Destination_path=Read-host -Prompt "Enter location where you want to move files relative to $sandbox`n"
$Destination_path=$Destination_path.replace("\\","\").trim()

Foreach($imagedata in $imagedatas){

    $path=$imagedata.fileref
    $path=$path.replace("/","\")
    p4 edit $sandbox\$path

    $last_index=$path.lastindexof("\")
    $substring=$path.substring(0,$last_index+1)
    $new_path=$path.replace($substring,$destination_path).replace("\\","\").trim()

    $imagedata.fileref="$new_path"

    p4 move $path $new_path   

}

save_noBOM $sandbox\$path_to_parse $xml_to_parse
