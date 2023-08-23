."H:\xml_script\include\start.ps1"

$savepath="$sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\coding_rules\autosar_cpp14"
$files=dir $savepath

foreach($file in $files.name){

    $xml=get_xml $savepath\$file

    if($xml.innerxml -cmatch 'Autosar'){

        p4 edit $savepath\$file
    
    
        $innerxml=$xml.innerxml.replace("Autosar C++ 14","AUTOSAR C++14")
        $xml.InnerXml=$innerxml
    
    }

    save_noBOM $savepath\$file $xml

}