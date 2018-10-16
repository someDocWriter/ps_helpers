."C:\Users\nbenatma\Desktop\xml_scripts\include\start.ps1"


$template_file=( Select-Xml -Path $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\check_assert.xml -XPath / ).Node 
$template_fix=$template_file.SelectSingleNode("//ns:refsect2[./ns:title[text()='Fix']]", $ns)


$files=(dir $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\check_*.xml)



foreach($file in $files.name){

    $file_xml = ( Select-Xml -Path $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\$file -XPath / ).Node 

    $fix_section=$file_xml.SelectSingleNode("//ns:refsect2[./ns:title[text()='Fix']]", $ns)

    if($fix_section){
        continue
    }
    else{
       
        p4 edit $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\$file
        $description=$file_xml.SelectSingleNode("//ns:refsect1[./ns:title[text()='Description']]", $ns)
        $fix=new_elem "refsect2" $file_xml
        $fix.innerxml=$template_fix.innerxml
        
        $description.AppendChild($fix)
        save_noBOM $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\$file $file_xml
    }

}



