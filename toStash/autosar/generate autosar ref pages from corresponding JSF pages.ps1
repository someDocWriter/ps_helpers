."H:\xml_script\include\start.ps1"


# Path for checker ref page template
Set-Variable template \\mathworks\devel\jobarchive\Bdoctooling\latest_pass\matlab\doc\tools\Oxygen\frameworks\tmwbook.framework\templates\tmwbook\;


Set-Variable savepath $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\coding_rules\autosar_cpp14

if(-not(Test-Path $savepath)  ) {mkdir $savepath};

[xml]$autosar_catalog=get-content //mathworks/devel/jobarchive/Bpolyspace_core/latest_pass/matlab/polyspace/src/shared/definitions/catalogs/autosar_cpp14_catalog.xml
[xml]$jsf_catalog=get-content //mathworks/devel/jobarchive/Bpolyspace_core/latest_pass/matlab/polyspace/src/shared/definitions/catalogs/jsf_av_rules_catalog.xml
[xml]$misra_catalog=get-content //mathworks/devel/jobarchive/Bpolyspace_core/latest_pass/matlab/polyspace/src/shared/definitions/catalogs/misra_cpp_2008_catalog.xml 

[xml]$jsf_table=get-content $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ug\configuration\analysis_options\coding_rules.xml



$checks=$autosar_catalog.SelectNodes("//check[@implemented='true']")

foreach($check in $checks){


    $autosar_family=$check.parentnode.name.replace("_", " ")
    $autosar_family=(Get-Culture).textinfo.ToTitleCase("$autosar_family".tolower());
    $autosar_id=$check.id

    $test_id=("autosar_cpp14_$autosar_id").tolower()
    if(Test-Path $savepath\$test_id.xml) {continue;}
    
    $autosar_title="AUTOSAR C++ 14 Rule $autosar_id"
    $autosar_description=$check.description

    $autosar_xml= ( Select-Xml -Path $template\Reference_page-Other.xml -XPath / ).Node;

    $autosar_xml.refentry.role="runtimecheck"

    $uuid=(New-Guid).guid
    $uuid="mw_"+$uuid
    $autosar_xml.refentry.id="$uuid"

    if ([int](date +%m) -le 1) {
        $release='R'+(date +%Y)+'a' 
    }
    Elseif (([int](date +%m) -gt 1) -and ([int](date +%m) -lt 8)){
        $release='R'+(date +%Y)+'b'
    }
    Else {$release='R'+((date +%Y)-(-1))+'a'}

    $autosar_xml.refentry.info.releaseinfo.introduced=$release

    $refsynopsisdiv=$autosar_xml.SelectSingleNode("//ns:refsynopsisdiv",$ns)
    $refsynopsisdiv.ParentNode.RemoveChild($refsynopsisdiv) | Out-Null

    $refsect1_to_insert=$autosar_xml.SelectSingleNode("//ns:refsect1",$ns)
    #$refsect1_to_delete.ParentNode.RemoveChild($refsect1_to_delete) |Out-Null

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

    #$conceptsgroup=new_elem 'conceptsgroup' $autosar_xml
    $concepts.appendchild($bf_link) |out-null
    $concepts.appendchild($cp_link) |out-null
    #$relatedlinks.AppendChild($conceptsgroup) | Out-Null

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

     $refsect1_to_insert.setattribute('role','description')
            $refsect1_to_insert.title="Description"

            $refsect2_rule_def=new_elem 'refsect2' $autosar_xml
            $title_rule_def=new_elem 'title' $autosar_xml
            $title_rule_def.InnerText="Rule Definition"
            $para_rule_def=new_elem 'para'$autosar_xml
            $emphasis_rule_def=new_elem 'emphasis' $autosar_xml
            $text_rule_def=$autosar_description -replace "\s+", " "
            $emphasis_rule_def.innertext="$text_rule_def"
            $para_rule_def.appendchild($emphasis_rule_def) | Out-Null
            $refsect2_rule_def.appendchild($title_rule_def) | out-null
            $refsect2_rule_def.appendchild($para_rule_def) | out-null
            $refsect1_to_insert.AppendChild($refsect2_rule_def) |Out-Null

     if(($check.mapping) -and ($check.mapping.ids -match "JSF")){
        $count=0
        foreach($jsf_map in $check.mapping.ids.split(" ")){
            $count+=1
            if($count -gt 1){ write-host check $savepath\$autosar_id.xml}

            $jsf_map=$jsf_map.tolower().trim()
            $jsf_id=$jsf_map.replace("jsf_cpp_","")
            
            $row=$jsf_table.SelectSingleNode("//ns:section[@xml:id='bru7_x0-3']//ns:tbody//ns:row[./ns:entry[text()='$jsf_id']]",$ns)
           
           

            #test to see if content of <entry> tag is empty
            #If its type is 'String' it's empty if length is zero
            #IF its typs is 'XmlElement', it contains child nodes and is obviously not emtpy
            if($row.entry[2].GetType().name -eq "String") { $test=$row.entry[2].length}
            if($row.entry[2].GetType().name -eq "XmlElement") {$test=1}
           
           #add this section only if $row.entry[2] is not empty
            if($test){
                $refsect2_poly_spec=new_elem 'refsect2' $autosar_xml
                $title_poly_spec=new_elem 'title' $autosar_xml
                $title_poly_spec.InnerXml='<xi:include href="urn:mathworks:pn:tm_polyspace.xml" xmlns:xi="http://www.w3.org/2001/XInclude"><xi:fallback /></xi:include> Specification'
                $refsect2_poly_spec.appendchild($title_poly_spec) |out-null

                if($row.entry[2].para.count){
                    foreach($para in $row.entry[2].para){
                        $new_para=new_elem 'para' $autosar_xml
                        $new_para.innerxml=$para.innerxml
                        if(-not($para.innerxml)){ $new_para.innertext=$para -replace "\s+"," "}
                        $refsect2_poly_spec.appendchild($new_para)|out-null
                    }
                
                }
                else{
                    $new_para=new_elem 'para' $autosar_xml
                    $new_para.innerxml=$row.entry[2].innerxml
                    if(-not($row.entry[2].innerxml)){ $new_para.innertext=$row.entry[2] -replace "\s+"," "}
                    $refsect2_poly_spec.appendchild($new_para)|out-null
                
                }

                $refsect1_to_insert.AppendChild($refsect2_poly_spec) |out-null


                

            
            }

            
        }

       
     
     }

      
        $emphasis=new_elem 'emphasis' $autosar_xml
        $emphasis.SetAttribute('role','bold')
        $emphasis.InnerText='Group:'

        $member=new_elem 'member' $autosar_xml
        $member.AppendChild($emphasis) |Out-Null
        $member.AppendChild($autosar_xml.CreateTextNode(" $autosar_family")) | Out-Null

        $simplelist=new_elem 'simplelist' $autosar_xml
        $simplelist.Appendchild($member) |Out-Null

        
        $title=new_elem 'title' $autosar_xml
        $title.innertext="Check Information"

        $last_ref=new_elem 'refsect1' $autosar_xml
        $last_ref.appendchild($title) | Out-Null
        $last_ref.appendchild($simplelist) | Out-Null

        $relatedlinks.ParentNode.InsertBefore($last_ref,$relatedlinks) |out-null


        #$message_in_report=$autosar_xml.SelectSingleNode("//ns:refsect2/ns:title[text()='Message in Report']",$ns).parentnode
        #$message_in_report.parentnode.RemoveChild($message_in_report)
        
        $troubleshooting='<xi:include href="../misra_cpp_2008/shared/coding_rules_troubleshooting.xml" xmlns:xi="http://www.w3.org/2001/XInclude"><xi:fallback><!--
	       Fallback markup for shared/coding_rules_troubleshooting.xml
	      --></xi:fallback></xi:include>'
        
        $refsect1_to_insert.InnerXml+="$troubleshooting"
        

        $autosar_id=$autosar_id.tolower().replace("-","_")
        $autosar_id="autosar_cpp14_$autosar_id"

        $anchor=new_elem 'anchor' $autosar_xml
        $anchor.SetAttribute("xml:id",$autosar_id)
        $autosar_xml.refentry.info.AppendChild($anchor) | Out-Null

        save_noBOM $savepath\$autosar_id.xml $autosar_xml
        p4 add -d -c default $savepath\$autosar_id.xml 



}


