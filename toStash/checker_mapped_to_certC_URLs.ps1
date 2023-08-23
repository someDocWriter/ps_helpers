<# Generate mathworks links for checkers mapped to CertC rules, ordered by release.
#>



."C:\Users\nbenatma\Desktop\xml_scripts\include\start.ps1"

$pattern = '[^a-zA-Z]'

$files=(dir $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\check_*.xml)
$count=0
<#
foreach ($file in $files.name){

    $file_xml= ( Select-Xml -Path $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\$file -XPath / ).Node;

    $introduced=$file_xml.SelectNodes("//*[@introduced]", $ns).introduced

    if( ($introduced -gt "R2016a") -and ($introduced -lt "R2018a")){
    
        $cert_section=$file_xml.SelectSingleNode("//ns:emphasis[contains(text(), 'CERT C')]", $ns).parentnode.link.innertext
        $name=$file_xml.SelectSingleNode("//ns:refname", $ns).innertext

        $name= ($name -replace $pattern, '')

        $name=$name.ToLower().replace(" ", "").trim()
        $count++

        if($cert_section.length -ne 0){
            
            Write-Host "https://www.mathworks.com/help/bugfinder/ref/$name.html"  $cert_section
       }
    
    }
    
    
}#>

Write-Host `n R2016b Checkers `n
foreach ($file in $files.name){

    $file_xml= ( Select-Xml -Path $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\$file -XPath / ).Node;

    $introduced=$file_xml.SelectNodes("//*[@introduced]", $ns).introduced

    
    if($introduced -eq 'R2016b'){
         $name=$file_xml.SelectSingleNode("//ns:refname", $ns).innertext

        $name= ($name -replace $pattern, '')

        $name=$name.ToLower().replace(" ", "").trim()
        $cert_section=$file_xml.SelectSingleNode("//ns:emphasis[contains(text(), 'CERT C')]", $ns).parentnode.link.innertext
        if($cert_section.length -ne 0){

            Write-Host "https://www.mathworks.com/help/bugfinder/ref/$name.html" $cert_section
        }
    
    
    }
}

Write-Host `n R2017a Checkers `n
foreach ($file in $files.name){

    $file_xml= ( Select-Xml -Path $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\$file -XPath / ).Node;

    $introduced=$file_xml.SelectNodes("//*[@introduced]", $ns).introduced

    
    if($introduced -eq 'R2017a'){
         $name=$file_xml.SelectSingleNode("//ns:refname", $ns).innertext

        $name= ($name -replace $pattern, '')

        $name=$name.ToLower().replace(" ", "").trim()
        $cert_section=$file_xml.SelectSingleNode("//ns:emphasis[contains(text(), 'CERT C')]", $ns).parentnode.link.innertext
        if($cert_section.length -ne 0){

            Write-Host "https://www.mathworks.com/help/bugfinder/ref/$name.html" $cert_section
        }
    
    
    }
}

Write-Host `n R20117b Checkers `n
foreach ($file in $files.name){

    $file_xml= ( Select-Xml -Path $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\$file -XPath / ).Node;

    $introduced=$file_xml.SelectNodes("//*[@introduced]", $ns).introduced

    
    if($introduced -eq 'R2017b'){
         $name=$file_xml.SelectSingleNode("//ns:refname", $ns).innertext

        $name= ($name -replace $pattern, '')

        $name=$name.ToLower().replace(" ", "").trim()
        $cert_section=$file_xml.SelectSingleNode("//ns:emphasis[contains(text(), 'CERT C')]", $ns).parentnode.link.innertext
        if($cert_section.length -ne 0){

            Write-Host "https://www.mathworks.com/help/bugfinder/ref/$name.html" $cert_section
        }
    
    
    }
}
Write-Host `n R2018a Checkers `n
foreach ($file in $files.name){

    $file_xml= ( Select-Xml -Path $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\$file -XPath / ).Node;

    $introduced=$file_xml.SelectNodes("//*[@introduced]", $ns).introduced

    
    if($introduced -eq 'R2018b'){
         $name=$file_xml.SelectSingleNode("//ns:refname", $ns).innertext

        $name= ($name -replace $pattern, '')

        $name=$name.ToLower().replace(" ", "").trim()
        $cert_section=$file_xml.SelectSingleNode("//ns:emphasis[contains(text(), 'CERT C++')]", $ns).parentnode.link.innertext
        if($cert_section.length -ne 0){

            Write-Host "https://www.mathworks.com/help/bugfinder/ref/$name.html" $cert_section $file
        }
    
    
    }
}
