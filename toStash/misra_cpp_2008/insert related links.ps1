

."C:\Users\nbenatma\Desktop\xml_scripts\include\start.ps1"

# Path for checker ref page template
Set-Variable template \\mathworks\devel\jobarchive\Bdoctooling\latest_pass\matlab\doc\tools\Oxygen\frameworks\tmwbook.framework\templates\tmwbook\;


$files=(dir $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\coding_rules\misra_cpp_2008\*.xml)

$count=0
$template_xml= ( Select-Xml -Path $template\Reference_page-Other.xml -XPath / ).Node;

$refsgroup=$template_xml.SelectSingleNode("//ns:refsgroup",$ns)

foreach($file in $files.name){
    
    p4 edit $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\coding_rules\misra_cpp_2008\$file
    $misra_xml=( Select-Xml -Path $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\coding_rules\misra_cpp_2008\$file -XPath / ).Node;
    
    $bf_link=new_elem 'link' $misra_xml
    $bf_link.Attributes.Append($misra_xml.CreateAttribute('xlink','role',"http://www.w3.org/1999/xlink")) | Out-Null 
    $bf_link.role="http://docbook.org/xlink/role/olink"
    $bf_link.setattribute('shareproduct', 'bugfinder')
    $bf_link.href="bugfinder_ug#mw_08f82b7a-bcbd-468d-82b5-c9c68b7ae54d"

    $cp_link=new_elem 'link' $misra_xml
    $cp_link.Attributes.Append($misra_xml.CreateAttribute('xlink','role',"http://www.w3.org/1999/xlink")) | Out-Null 
    $cp_link.role="http://docbook.org/xlink/role/olink"
    $cp_link.setattribute('shareproduct', 'codeprover')
    $cp_link.href="codeprover_ug#mw_08f82b7a-bcbd-468d-82b5-c9c68b7ae54d"

    $conceptsgroup=new_elem 'conceptsgroup' $misra_xml
    $conceptsgroup.appendchild($bf_link) |out-null
    $conceptsgroup.appendchild($cp_link) |out-null
    

    if($misra_xml.SelectSingleNode("//ns:relatedlinks",$ns)){
    
        $relatedlinks=$misra_xml.SelectSingleNode("//ns:relatedlinks",$ns)
        $relatedlinks.AppendChild($conceptsgroup)|Out-Null
    }
    
    else{
        $relatedlinks=new_elem 'relatedlinks' $misra_xml
        $relatedlinks.AppendChild($conceptsgroup) | Out-Null
        $misra_xml.refentry.AppendChild($relatedlinks) | Out-Null    
    }

    save_noBOM $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\coding_rules\misra_cpp_2008\$file $misra_xml
    

}