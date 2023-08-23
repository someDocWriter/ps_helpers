."H:\xml_script\include\start.ps1"

Set-Variable ch_bf_defects_path $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\checks
Set-Variable defect

#p4 edit $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\checks\ch_bf_defects.xml
$alpha_checks_xml =  get_xml $ch_bf_defects_path\ch_bf_defects.xml #( Select-Xml -Path $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\checks\ch_bf_defects.xml -XPath / ).Node 


$files=dir $ch_bf_defects_path\bugfinder\*.xml

$total=$files.count
$count=1
$checkout=0

$additions=@()

foreach ($file in $files.name){

    $count=progress_bar $count $total
    $xincludes=$alpha_checks_xml.xml.SelectNodes("//xi:include[contains(@href,'bugfinder/')]", $ns)



    if(($xincludes.href -replace ".+(?=check_)", "") -notcontains $file) {
        if($checkout -eq 0) {
            p4 edit $ch_bf_defects_path\ch_bf_defects.xml
            $checkout+=1
        }
        $longname_list=@()
        foreach($path in $xincludes.href){
            [xml]$xml=Get-Content $ch_bf_defects_path\$path
            $name=$xml.refentry.refnamediv.refname
            $longname_list+=$name
        }

        [xml]$xml=Get-Content $ch_bf_defects_path\bugfinder\$file
        $checker_longname=$xml.refentry.refnamediv.refname
    
        $xinclude=new_elem 'xi:include' $alpha_checks_xml.xml
        $href="./bugfinder/$file"
        $xinclude.href=$href

        $fallback=$alpha_checks_xml.xml.CreateElement("xi","fallback", "http://www.w3.org/2001/XInclude")
        $fallback.appendchild($alpha_checks_xml.xml.CreateComment("fallback for ./bugfinder/$file")) |Out-Null

        $xinclude.appendchild($fallback) | Out-Null
        if($xincludes.count){
            $index =list_sort $longname_list $checker_longname

            $xincludes.parentnode.insertbefore($xinclude, $xincludes[$index]) |Out-Null
        
        }
        else {$alpha_checks_xml.xml.chapter.AppendChild($xinclude) | out-null}
        
        $additions+="Added $file as xinclude"
    
    }


}
if($checkout) { save_noBOM $ch_bf_defects_path\ch_bf_defects.xml $alpha_checks_xml.xml }

#$utf8WithoutBom = New-Object System.Text.UTF8Encoding($false)
#$saveParam = New-Object System.IO.StreamWriter("$sandbox\matlab\doc\src\toolbox\bugfinder\ref\alpha_checks.xml", $false, $utf8WithoutBom)
#$alpha_checks_xml.xml.Save($saveParam)
#$saveParam.Close()

if($additions){
    Write-Host `##############`n
    Write-Host Here is what changed:
    $additions

}
else{
    Write-host `n`#########`n
    Write-Host There were no changes to the file
}