."C:\Users\nbenatma\Desktop\xml_scripts\include\start.ps1"


p4 edit $sandbox\matlab\doc\src\toolbox\bugfinder\ref\alpha_checks.xml
$alpha_checks_xml = ( Select-Xml -Path $sandbox\matlab\doc\src\toolbox\bugfinder\ref\alpha_checks.xml -XPath / ).Node 

$xincludes=$alpha_checks_xml.SelectNodes("//xi:include[contains(@href,'checks/')]", $ns)
$files=dir $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\*.xml

$additions=@()

foreach ($file in $files.name){



    if($xincludes.href.replace("checks/","") -notcontains $file) {

        $longname_list=@()
        foreach($path in $xincludes.href){
            [xml]$xml=Get-Content $sandbox\matlab\doc\src\toolbox\bugfinder\ref\$path
            $name=$xml.refentry.refnamediv.refname
            $longname_list+=$name
        }

        [xml]$xml=Get-Content $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\$file
        $checker_longname=$xml.refentry.refnamediv.refname
    
        $xinclude=new_elem 'xi:include' $alpha_checks_xml
        $href="checks/$file"
        $xinclude.href=$href

        $fallback=$alpha_checks_xml.CreateElement("xi","fallback", "http://www.w3.org/2001/XInclude")
        $fallback.appendchild($alpha_checks_xml.CreateComment("fallback for checks/$file")) |Out-Null

        $xinclude.appendchild($fallback) | Out-Null

        $index =list_sort $longname_list $checker_longname

        $xincludes.parentnode.insertbefore($xinclude, $xincludes[$index]) |Out-Null
        $additions+="Added $file as xinclude"
    
    }


}

$utf8WithoutBom = New-Object System.Text.UTF8Encoding($false)
$saveParam = New-Object System.IO.StreamWriter("$sandbox\matlab\doc\src\toolbox\bugfinder\ref\alpha_checks.xml", $false, $utf8WithoutBom)
$alpha_checks_xml.Save($saveParam)
$saveParam.Close()

if($additions){
    Write-Host `##############`n
    Write-Host Here is what changed:
    $additions

}
else{
    Write-host `n`#########`n
    Write-Host There were no changes to the file
}