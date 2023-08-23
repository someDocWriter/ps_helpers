."C:\Users\nbenatma\Desktop\xml_scripts\include\start.ps1"


[xml]$defect_book=get-content //mathworks/devel/jobarchive/Bpolyspace_core/latest_pass/matlab/polyspace/src/shared/definitions/catalogs/defects_catalog.xml


$files=(dir $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\check_*.xml)

$changes=@()
$nochanges=@()

foreach ($file in $files.name){

    

    $file_xml= ( Select-Xml -Path $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\$file -XPath / ).Node;
    $name=$file.substring(6,$file.length-10)
    $name=$name.toupper()

    $lang_section=$file_xml.SelectSingleNode("//ns:member//ns:emphasis[text()='Language:']", $ns).NextSibling
    $lang_section_text=$lang_section.InnerText.replace("| ", "").trim()

    $catalog_lang=$defect_book.SelectSingleNode("//check[@id='$name']").language.trim()

    if ($catalog_lang -ne $lang_section_text){

        p4 edit $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\$file

        if($catalog_lang.split(" ").count -eq 1){
            $lang_section.InnerText="$catalog_lang" 
            $changes+="$name language is $catalog_lang"       
        
        }
        if($catalog_lang.split(" ").count -eq 2){
            $lang_section.InnerText=" C | C++"
            $changes+="$name language is C | C++"
        
        }
            
     $utf8WithoutBom = New-Object System.Text.UTF8Encoding($false)
     $saveParam = New-Object System.IO.StreamWriter("$sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\$file", $false, $utf8WithoutBom)
     $file_xml.Save($saveParam)
     $saveParam.Close()   
    
    
    }
    else{
        $nochanges+="$name was not changed"
    
    }
}

Write-Host `n `################ `n
Write-Host "Changes that were made`n"
$changes
Write-Host `n `################ `n
Write-Host "Unchanged files`n"
$nochanges
   
