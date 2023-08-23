."H:\xml_script\include\start.ps1"

<#
Remove references to CERT C in the Results information section
#>
Set-Variable shareddocref $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref


$checks_files=dir $shareddocref\checks\bugfinder\*.xml

foreach($file in $checks_files){

    $xml=get_xml $file
    $member=$xml.SelectSingleNode("//ns:member[ns:emphasis[contains(.,'CERT C++ ID')]]", $ns)
    if($member.innerxml){
        p4 edit $file
        $member.parentnode.removechild($member)
        save_noBOM $file $xml
            
    }

}


$misra_c_2012_files=dir $shareddocref\coding_rules\misra_c_2012\*.xml

foreach($file in $misra_c_2012_files){

    $xml=get_xml $file
    $member=$xml.SelectSingleNode("//ns:member[ns:emphasis[contains(.,'CERT C++ ID')]]", $ns)
    if($member.innerxml){
        p4 edit $file
        $member.parentnode.removechild($member)
        save_noBOM $file $xml
            
    }

}