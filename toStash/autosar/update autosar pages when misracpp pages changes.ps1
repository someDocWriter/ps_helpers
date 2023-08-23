."C:\Users\nbenatma\Desktop\xml_scripts\include\start.ps1"

[xml]$autosar_catalog=get-content //mathworks/devel/jobarchive/Bpolyspace_core/latest_pass/matlab/polyspace/src/shared/definitions/catalogs/autosar_cpp14_catalog.xml

$autosar_files=(dir $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\coding_rules\autosar_cpp14\*.xml)
#$misra_files=(dir $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\coding_rules\autosar_cpp14\*.xml)

$changes=@()

foreach($autosar_file in $autosar_files){

    $autosar_rule=$autosar_file.name.replace("autosar_cpp14_","").replace(".xml","").toupper()
    $mapped_misra=$autosar_catalog.SelectSingleNode("//check[@id='$autosar_rule']//mapping[contains(@ids,'MISRA')]")

    if($mapped_misra){
        
        #check if rule is mapped to more than one misra rule
        #if it is, check manually for updates
        if($mapped_misra.ids.count -gt 1) {
            write-host check $mapped_misra.ids manually for changes `n to $autosar_file; 
            continue;
        }

    $autosar_xml=(select-xml -path $autosar_file -XPath / ).Node
    $rule_def_autosar=$autosar_xml.SelectSingleNode("//ns:refsect2[ns:title[text()='Rule Definition']]",$ns)
 
    
    $misra_file=$mapped_misra.ids.tolower()
    $misra_file+=".xml"
    $misra_xml=(Select-Xml -path $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\coding_rules\misra_cpp_2008\$misra_file -XPath / ).Node 
    
    $rule_def_misra=$misra_xml.SelectSingleNode("//ns:refsect2[ns:title[text()='Rule Definition']]",$ns)
    $diff=diff ($rule_def_autosar -replace "\s+", "") ($rule_def_misra -replace "\s+", "")
    if($diff) {$rule_def_misra.InnerXml=$rule_def_autosar.InnerXml}
    
    $report=$misra_xml.SelectSingleNode("//ns:refsect2[ns:title[text()='Message in Report']]",$ns)
    $report.parentnode.removechild($report) |Out-Null
    
    $troubleshooting=$misra_xml.Selectsinglenode("//xi:include[contains(@href,'troubleshooting')]",$ns)
    $new_href=$troubleshooting.href
    $new_href="../misra_cpp_2008/"+$new_href
    $troubleshooting.href="$new_href"


    $misra_ref1s=$misra_xml.SelectNodes("//ns:refsect1[not(@role='checkinformation')]",$ns)
    $checkout=0;
    foreach($misra_ref1 in $misra_ref1s){
    
        $role=$misra_ref1.role
        $autosar_ref1=$autosar_xml.SelectSingleNode("//ns:refsect1[@role='$role']",$ns)
        if($autosar_ref1){
        
            $diff_ref1=diff ($autosar_ref1.innerxml -replace "\s+", " ") ($misra_ref1.innerxml -replace "\s+", " ")
            if($diff_ref1) { 
                if(-not($checkout)) {p4 edit $autosar_file; $checkout+=1;}
                $autosar_ref1.innerxml=$misra_ref1.innerxml
                $changes+="Updated content of section $role for $autosar_file from $misra_file`n"

             }
            #else{write-host sections1 are identical between $misra_file and $autosar_file }
        }
        else {
            write-host no matching refsect1 in autosar check $misra_file
            $insert_after=$autosar_xml.SelectSingleNode("//ns:refsect1[@role='checkinformation']",$ns)
            $new_refsect1=new_elem "refsect1" $autosar_xml
            $new_refsect1.innerxml=$misra_ref1.innerxml
            $new_refsect1.setattribute("role",$role)
            $insert_after.ParentNode.InsertBefore($new_refsect1,$insert_after)

            $changes+="Added new section $role to $autosar_file form $misra_file `n"
        
        }
    
    
    }
    if($checkout){ save_noBOM $autosar_file $autosar_xml}

    
    
    
    
    
    }

    


}


if($changes) {
    write-host Here is what changes:`n
    $changes
}

Write-host Too lazy to implement this in the script
Write-host Below is a list of misra files that reference
Write-Host other MISRA rules in their description
Write-Host CHECK THOSE MANUALLY to fix corresponding AUTOSAR ref page

 foreach($misra_file in $misra_files){

    $misra_rule=$misra_file.name.replace("misra_cpp_","").replace(".xml","")

    if($autosar_catalog.SelectNodes("//mapping[contains(@ids,'_$misra_rule')]").count -ne 0){
 
    [xml]$xml=get-content $misra_file
   
    $ref1=$xml.SelectSingleNode("//ns:refsect1[@role='description']",$ns)

    if ($ref1.InnerText -match "MISRA | rule\s\d") {$misra_file.name} 
    }
 
 }