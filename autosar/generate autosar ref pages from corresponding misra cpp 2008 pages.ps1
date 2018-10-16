
."C:\Users\nbenatma\Desktop\xml_scripts\include\start.ps1"


# Path for checker ref page template
Set-Variable template \\mathworks\devel\jobarchive\Bdoctooling\latest_pass\matlab\doc\tools\Oxygen\frameworks\tmwbook.framework\templates\tmwbook\;


Set-Variable savepath $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\coding_rules\autosar_cpp14

if(-not(Test-Path $savepath)  ) {mkdir $savepath};

[xml]$autosar_catalog=get-content //mathworks/devel/jobarchive/Bpolyspace_core/latest_pass/matlab/polyspace/src/shared/definitions/catalogs/autosar_cpp14_catalog.xml
[xml]$jsf_catalog=get-content //mathworks/devel/jobarchive/Bpolyspace_core/latest_pass/matlab/polyspace/src/shared/definitions/catalogs/jsf_av_rules_catalog.xml
[xml]$misra_catalog=get-content //mathworks/devel/jobarchive/Bpolyspace_core/latest_pass/matlab/polyspace/src/shared/definitions/catalogs/misra_cpp_2008_catalog.xml 





$checks=$autosar_catalog.SelectNodes("//check")

foreach($check in $checks){


    $autosar_family=$check.parentnode.family.replace("_", " ")
    $autosar_family=(Get-Culture).textinfo.ToTitleCase("$autosar_family".tolower());
    $autosar_id=$check.id

    $test_id=("autosar_cpp14_$autosar_id").tolower()
    if(Test-Path $savepath\$test_id.xml) {continue;}
    
    $autosar_title="Autosar C++ 14 Rule $autosar_id"
    $autosar_description=$check.description

    $autosar_xml= ( Select-Xml -Path $template\Reference_page-Other.xml -XPath / ).Node;

    $autosar_xml.refentry.role="runtimecheck"

    $uuid=(New-Guid).guid
    $uuid="mw_"+$uuid
    $autosar_xml.refentry.id="$uuid"

    $autosar_xml.refentry.info.releaseinfo.introduced="R2019a"

    $refsynopsisdiv=$autosar_xml.SelectSingleNode("//ns:refsynopsisdiv",$ns)
    $refsynopsisdiv.ParentNode.RemoveChild($refsynopsisdiv) | Out-Null

    $refsect1_to_delete=$autosar_xml.SelectSingleNode("//ns:refsect1",$ns)
    $refsect1_to_delete.ParentNode.RemoveChild($refsect1_to_delete) |Out-Null

    $relatedlinks=$autosar_xml.SelectSingleNode("//ns:relatedlinks",$ns)
    $concepts=$autosar_xml.SelectSingleNode("//ns:conceptsgroup",$ns)
    

    $bf_link=new_elem 'link' $autosar_xml
    $bf_link.Attributes.Append($autosar_xml.CreateAttribute('xlink','role',"http://www.w3.org/1999/xlink")) | Out-Null 
    $bf_link.role="http://docbook.org/xlink/role/olink"
    $bf_link.setattribute('shareproduct', 'bugfinder')
    $bf_link.href="bugfinder_ug#mw_08f82b7a-bcbd-468d-82b5-c9c68b7ae54d"

    $cp_link=new_elem 'link' $autosar_xml
    $cp_link.Attributes.Append($autosar_xml.CreateAttribute('xlink','role',"http://www.w3.org/1999/xlink")) | Out-Null 
    $cp_link.role="http://docbook.org/xlink/role/olink"
    $cp_link.setattribute('shareproduct', 'codeprover')
    $cp_link.href="codeprover_ug#mw_08f82b7a-bcbd-468d-82b5-c9c68b7ae54d"

    $conceptsgroup=new_elem 'conceptsgroup' $autosar_xml
    $concepts.appendchild($bf_link) |out-null
    $concepts.appendchild($cp_link) |out-null
    $relatedlinks.AppendChild($conceptsgroup) | Out-Null

    $refsgroup=$autosar_xml.SelectSingleNode("//ns:refsgroup",$ns)
    $link=new_elem 'link' $autosar_xml

    $with_IDs=$autosar_xml.SelectNodes("//*[@xml:id='mw_`${uuid}']", $ns)
    if($with_IDs.id){
        foreach($with_ID in $with_IDs){
            $with_ID.RemoveAttribute("xml:id") | Out-Null
    
        }
    }

    $refname=$autosar_xml.SelectSingleNode("//ns:refname",$ns)
    $refname.InnerText="$autosar_title"

    $refpurpose=$autosar_xml.SelectSingleNode("//ns:refpurpose",$ns)
    $refpurpose.InnerText="$autosar_description"

     if(($check.mapping) -and ($check.mapping.ids -match "MISRA")){
        foreach($misra_map in $check.mapping.ids.split(" ")){
            $misra_map=$misra_map.tolower().trim()
            $misra_xml= ( Select-Xml -Path $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\coding_rules\misra_cpp_2008\$misra_map.xml -XPath / ).Node;
            $refsect1s=$misra_xml.SelectNodes("//ns:refsect1[not(@role='checkinformation')]",$ns)
            foreach($refsect1 in $refsect1s){
                $refsect1_to_insert=new_elem "refsect1" $autosar_xml
                $refsect1_to_insert.innerxml=$refsect1.innerxml

                $relatedlinks.ParentNode.InsertBefore($refsect1_to_insert,$relatedlinks) |Out-Null
            
                
            }
            
        }

        $member=new_elem 'member' $autosar_xml
        $emphasis=new_elem 'emphasis' $autosar_xml
        $emphasis.SetAttribute('role','bold')
        $emphasis.InnerText='Group:'
        $member.AppendChild($emphasis) |Out-Null
        $member.AppendChild($autosar_xml.CreateTextNode(" $autosar_family")) | Out-Null
        $simplelist=new_elem 'simplelist' $autosar_xml
        $simplelist.Appendchild($member) |Out-Null

        $last_ref=new_elem 'refsect1' $autosar_xml
        $title=new_elem 'title' $autosar_xml
        $title.innertext="Check Information"
        $last_ref.appendchild($title) | Out-Null
        $last_ref.appendchild($simplelist) | Out-Null

        $relatedlinks.ParentNode.InsertBefore($last_ref,$relatedlinks)


        $message_in_report=$autosar_xml.SelectSingleNode("//ns:refsect2/ns:title[text()='Message in Report']",$ns).parentnode
        $message_in_report.parentnode.RemoveChild($message_in_report)
        
        $troubleshooting=$autosar_xml.SelectSingleNode("//xi:include[contains(@href,'troubleshooting')]",$ns)
        $href=$troubleshooting.href
        $href="../misra_cpp_2008/$href"
        $troubleshooting.href="$href"

        $autosar_id=$autosar_id.tolower()
        $autosar_id="autosar_cpp14_$autosar_id"

        $anchor=new_elem 'anchor' $autosar_xml
        $anchor.SetAttribute("xml:id",$autosar_id)
        $autosar_xml.refentry.info.AppendChild($anchor) | Out-Null

        save_noBOM $savepath\$autosar_id.xml $autosar_xml
        p4 add -d -c default $savepath\$autosar_id.xml
     
     }



}


