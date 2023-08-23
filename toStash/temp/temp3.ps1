."C:\Users\nbenatma\Desktop\xml_scripts\include\start.ps1"

$root_path="$sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks"

[xml]$gui_catalog=get-content //mathworks/devel/jobarchive/Bpolyspace_core/latest_pass/matlab/resources/polyspace/en/gui/checks.xml

$files=dir $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\*.xml

#$file="ch_configure_bug_finder_defect_checkers.xml"

$additions=@()

foreach($file in $files.name){

    #$additions+="$file`n"
    
    $checkout=0;
    #p4 edit $sandbox\matlab\doc\src\toolbox\bugfinder\ref\alpha_checks.xml
    $file_xml = ( Select-Xml -Path $root_path\$file -XPath / ).Node 
    $release_date=$file_xml.refentry.info.releaseinfo.introduced
    if($release_date -eq "R2018b"){
        Write-host `n
        $file_xml.refentry.refnamediv.refname
        $short_name=$file.replace("check_", "").replace(".xml", "")
        #$short_name
        $gui_catalog.SelectNodes("//entry[@key='$short_name']").innertext
        $short_name
    }
    $links=$file_xml.SelectNodes("//ns:emphasis[text()='CERT C++ ID:']", $ns)
    if($links.haschildnodes){
    if($links.nextsibling){}
    else{
        $additions+=$file
    }
    }

    <#foreach ($link in $links) {
    
    
        if($link.href -match "http://cwe"){
            
            if($checkout -eq 0) { p4 edit $root_path\$file; $checkout++ }
        
            #$link.Attributes.Append($file_xml.CreateAttribute("compexcep")) |Out-Null
            #$link.compexcep="172"
            $new_link=$link.href.replace("http://cwe", "https://cwe")
            $link.href="$new_link"

            $additions+=$link
           # $additions+="$file`n"
        
        }
    
    }

    if($checkout -gt 0) {
    
        $utf8WithoutBom = New-Object System.Text.UTF8Encoding($false)
    $saveParam = New-Object System.IO.StreamWriter("$root_path\$file", $false, $utf8WithoutBom)
    $file_xml.Save($saveParam)
    $saveParam.Close()
    }#>



}


write-host `############`n
Write-Host Here is what changed:
$additions