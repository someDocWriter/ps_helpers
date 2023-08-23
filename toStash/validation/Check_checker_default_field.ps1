."\\mathworks\home\nbenatma\xml_script\include\start.ps1"
<# 
Parse the checkers catalog and for each implemented checkers, opens the corresponding XML file
and verifies that the Default field is set correctly (On, On for handwritten code, off for generated code, Off)
 #>
 $cluster="BR2022ad"
[xml]$catalog=get-content //mathworks/devel/jobarchive/$cluster/latest_pass/matlab/polyspace/src/shared/definitions/catalogs/defects_catalog.xml

$checks=$catalog.SelectNodes("//check[not(@deprecated) and @implemented='true']")

foreach($check in $checks){
    $id=$check.id.tolower()
    $file="check_"+$id+".xml"
    $path="$sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\checks\bugfinder\$file"
    $catalog_default="off"
    if($check.default_selection){
        $catalog_default=$check.default_selection
    }
    #$id
    #$catalog_default
    if(test-path -path $path -PathType Leaf){
        $xml=get_xml $path
        $file_default=$xml.xml.SelectSingleNode("//ns:emphasis[contains(.,'Default')]",$ns).nextsibling.innertext.trim().tolower()
        $file_default=$file_default -replace "\r", " "
        $file_default=$file_default -replace "\n", " "
        $file_default=$file_default -replace "\s+", " "
        if($catalog_default -eq "off"){
            if($file_default -ne "off"){
                Write-host $id default should be OFF
            }
        }
        elseif($catalog_default -eq "Hand-Code"){
            if($file_default -ne "on for handwritten code, off for generated code"){
                write-host $id default should be on for handwritten code, off for generated code
            }
        }
        elseif($catalog_default -eq "Hand-Code Code-Gen"){
            if($file_default -ne "on"){
                write-host $id Default should be On
            }

        }
    }else{
        #write-host $id has no ref page
             
    } 



} 

Set-Location $here