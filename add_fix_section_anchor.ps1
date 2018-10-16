."C:\Users\nbenatma\Desktop\xml_scripts\include\start.ps1"

Set-Variable file_path $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks
$files=dir $file_path\*.xml
$nofix=@()

foreach($file in $files.name){

    $file_xml=(Select-Xml -path $file_path\$file -XPath /).Node

    $fix_title=$file_xml.SelectSingleNode("//ns:refsect2/ns:title[text()='Fix']",$ns)

    if($fix_title.HasChildNodes){
    
        if($file_xml.SelectSingleNode("//ns:refsect2[./ns:title[text()='Fix']]/ns:anchor",$ns)){
        }
        else{
            p4 edit $file_path\$file | out-null

            $anchor=$file_xml.SelectSingleNode("//ns:info/ns:anchor", $ns)

            $text=$anchor.id
            $text=$text+"_fix_section"


            $fix_anchor=new_elem 'anchor' $file_xml
            $fix_anchor.setattribute('xml:id', $text)
            $fix_title.ParentNode.InsertAfter($fix_anchor, $fix_title)

            save_noBOM $file_path\$file $file_xml
        }
         
    }
    else{
        $release=$file_xml.refentry.info.releaseinfo.introduced
        $nofix+= "$file has no fix section. Introduced $release"

    }



}

$nofix