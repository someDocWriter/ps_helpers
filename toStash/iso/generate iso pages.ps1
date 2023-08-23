#Generate ISO pages from ISO catalog mapping (reference=internal only!)
#using existing checkers and MISRA pages.

."H:\xml_script\include\start.ps1"


# Path for checker ref page template
Set-Variable template \\mathworks\devel\jobarchive\Bdoctooling\latest_pass\matlab\doc\tools\Oxygen\frameworks\tmwbook.framework\templates\tmwbook\;


Set-Variable savepath $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\coding_rules\iso_17961

if(-not(Test-Path $savepath)  ) {mkdir $savepath};

[xml]$iso_catalog=get-content //mathworks/devel/jobarchive/Bpolyspace/latest_pass/matlab/polyspace/src/shared/definitions/catalogs/iso-17961_catalog.xml

$checks=$iso_catalog.SelectNodes("//check[@implemented='true']")

foreach($check in $checks){

    #Get check info from catalog
	$decidability=$check.decidability.trim()
    $iso_id=$check.id
    $iso_title="ISO/IEC TS 17961 [$iso_id]"
    $iso_description=$check.description

    #Check if page already exists
    $test_id=("iso_17961_$iso_id").tolower()
    if(Test-Path $savepath\$test_id.xml) {continue;}
    
    #Load template ref page
    $iso_obj=get_xml \\mathworks\devel\jobarchive\Bdoctooling\latest_pass\matlab\doc\tools\Oxygen\frameworks\tmwbook.framework\templates\tmwbook\Reference_page-Polyspace_Check.xml
    $iso_xml=$iso_obj.xml
    #Generate XML ID for ref page
    $uuid=(New-Guid).guid
    $uuid="mw_"+$uuid
    $iso_xml.refentry.id="$uuid"

    $iso_xml.refentry.info.releaseinfo.introduced="R2019a"

    #Remove unneeded refsect1
    $refsect1_to_delete=$iso_xml.SelectSingleNode("//ns:refsect1[./ns:title[text()='Diagnosing This Check']]",$ns)
    $refsect1_to_delete.ParentNode.RemoveChild($refsect1_to_delete) |Out-Null

    $refsect1_to_delete=$iso_xml.SelectSingleNode("//ns:refsect1[./ns:title[text()='Result Information']]",$ns)
    $refsect1_to_delete.ParentNode.RemoveChild($refsect1_to_delete) |Out-Null

    #Remove unneeded refsect2

    #add links to related links section
    $relatedlinks=$iso_xml.SelectSingleNode("//ns:relatedlinks",$ns)
    $concepts=$iso_xml.SelectSingleNode("//ns:conceptsgroup",$ns)
    

    $bf_link=new_elem 'link' $iso_xml
    $bf_link.Attributes.Append($iso_xml.CreateAttribute('xlink','role',"http://www.w3.org/1999/xlink")) | Out-Null 
    $bf_link.role="http://docbook.org/xlink/role/olink"
    $bf_link.setattribute('shareproduct', 'bugfinder')
    $bf_link.href="bugfinder_ug#mw_08f82b7a-bcbd-468d-82b5-c9c68b7ae54d"

    $cp_link=new_elem 'link' $iso_xml
    $cp_link.Attributes.Append($iso_xml.CreateAttribute('xlink','role',"http://www.w3.org/1999/xlink")) | Out-Null 
    $cp_link.role="http://docbook.org/xlink/role/olink"
    $cp_link.setattribute('shareproduct', 'codeprover')
    $cp_link.href="codeprover_ug#mw_08f82b7a-bcbd-468d-82b5-c9c68b7ae54d"

    $concepts.appendchild($bf_link) |out-null
    $concepts.appendchild($cp_link) |out-null

    #Remove unused xml:id attributes
    $with_IDs=$iso_xml.SelectNodes("//*[@xml:id='mw_`${uuid}']", $ns)
    if($with_IDs.id){
        foreach($with_ID in $with_IDs){ $with_ID.RemoveAttribute("xml:id") | Out-Null }
    }

    #add refname and refentryname
    $refname=$iso_xml.SelectSingleNode("//ns:refname",$ns)
    $refname.InnerText="$iso_title"
    $refentrytitle=$iso_xml.SelectSingleNode("//ns:refentrytitle",$ns)
    $refentrytitle.InnerText="$iso_title"

    $refpurpose=$iso_xml.SelectSingleNode("//ns:refpurpose",$ns)
    $refpurpose.InnerText="$iso_description"

    #create Rule definition refsect2 and add it to Description refsect1
    $rule_description_title= new_elem 'title' $iso_xml
    $rule_description_title.innertext="Rule Definition"
    $rule_description_refsect2=new_elem 'refsect2' $iso_xml
    $rule_description_para=$iso_xml.SelectSingleNode("//ns:refsect1[@role='description']/ns:para",$ns)
    $rule_description_para.emphasis.RemoveAttribute('role') 
    $rule_description_para.emphasis.innertext="$iso_description."
    $rule_description_refsect2.appendchild($rule_description_title) |Out-Null
    $rule_description_refsect2.appendchild($rule_description_para) | Out-Null
    $iso_xml.SelectSingleNode("//ns:refsect1[@role='description']", $ns).appendchild($rule_description_refsect2)

    #Remove existing refsect2 in Examples section
    $refsect2s=$iso_xml.SelectNodes("//ns:refsect1[@role='examples']/ns:refsect2",$ns)
    foreach($refsect2 in $refsect2s){ $iso_xml.SelectSingleNode("//ns:refsect1[@role='examples']", $ns).removechild($refsect2)}

    #Add check information section before related links
    $member=new_elem 'member' $iso_xml
    $emphasis=new_elem 'emphasis' $iso_xml
    $emphasis.SetAttribute('role','bold')
    $emphasis.InnerText='Decidability:'
    $member.AppendChild($emphasis) |Out-Null
    $member.AppendChild($iso_xml.CreateTextNode(" $decidability")) | Out-Null
    $simplelist=new_elem 'simplelist' $iso_xml
    $simplelist.Appendchild($member) |Out-Null

    $last_ref=new_elem 'refsect1' $iso_xml
    $last_ref.SetAttribute('role', 'checkinformation')
    $title=new_elem 'title' $iso_xml
    $title.innertext="Check Information"
    $last_ref.appendchild($title) | Out-Null
    $last_ref.appendchild($simplelist) | Out-Null

    $relatedlinks.ParentNode.InsertBefore($last_ref,$relatedlinks)

    foreach($mapping in $check.mapping){
        if(($mapping.reference -eq'internal') -and ($mapping.ids -match "MISRA_C3")){
            foreach($rule in $mapping.ids.split(" ")){
                $rule=$rule.replace("MISRA_C3_","")
                $rule=$rule.replace("DIR_","d")
                if(Test-Path $savepath\..\misra_c_2012\$rule.xml){
                    $misra_obj=get_xml $savepath\..\misra_c_2012\$rule.xml
                    $misra_xml=$misra_obj.xml
                    $refsect2_to_insert=new_elem 'refsect2' $iso_xml

                    $refsect2_to_insert_title=new_elem 'title' $iso_xml
                    $rule_title=$misra_xml.refentry.refnamediv.refname
                    $refsect2_to_insert_title.innertext="$rule_title"
                    $refsect2_to_insert.appendchild($refsect2_to_insert_title) | out-null

                    $description_ref3=new_elem 'refsect3' $iso_xml
                    $description_ref3_title=new_elem 'title' $iso_xml
                    $description_ref3_title.innertext="Description"
                    $description_ref3.appendchild($description_ref3_title) | out-null
                    $para_def=$misra_xml.SelectNodes("//ns:refsect2[ns:title[contains(.,'Definition')]]//ns:para", $ns)
                    $para=new_elem 'para' $iso_xml
                    $para.innerxml=$para_def.innerxml
                    $description_ref3.appendchild($para) | Out-Null

                    if($misra_xml.SelectNodes("//ns:refsect2[ns:title[contains(.,'Implementation')]]//ns:para", $ns).innerxml){
                        
                        $paras_impl=$misra_xml.SelectNodes("//ns:refsect2[ns:title[contains(.,'Implementation')]]//ns:para", $ns)
                        foreach($para_impl in $paras_impl){
                            $para=new_elem 'para' $iso_xml
                            $para.innerxml=$para_impl.innerxml
                            $description_ref3.AppendChild($para) | out-null
                        
                        }
                    
                    }
                    $refsect2_to_insert.AppendChild($description_ref3) | out-null

                    if($misra_xml.SelectSingleNode("//ns:refsect2[ns:title[text()='Rationale']]", $ns).innerxml){
                        $rationale_section=$misra_xml.SelectSingleNode("//ns:refsect2[ns:title[text()='Rationale']]", $ns)
                        $risk_ref3=new_elem 'refsect3' $iso_xml
                        $risk_ref3.innerxml=$rationale_section.innerxml
                        $risk_ref3.title.innertext='Risk'
                        $refsect2_to_insert.AppendChild($risk_ref3) | out-null
                    
                    }
                    if($misra_xml.SelectSingleNode("//ns:refsect1[@role='examples']", $ns).innerxml){
                        $refsect2_examples=$misra_xml.SelectNodes("//ns:refsect1[@role='examples']/ns:refsect2", $ns)
                        
                        foreach($refsect2_example in $refsect2_examples){
                            $example_ref3=new_elem 'refsect3' $iso_xml
                            $example_ref3.innerxml=$refsect2_example.innerxml
                            $example_ref3.title.insertbefore($iso_xml.CreateTextNode('Example - '), $example_ref3.title.firstchild)
                            $refsect2_to_insert.AppendChild($example_ref3)
                        }
                    
                    }
    


                    
                }
                else {
                    write-host "Error: $rule.xml not found!"
                    write-host "Check mapping for $check."
                    continue;
                }
                    
            }
            $iso_xml.SelectSingleNode("//ns:refsect1[@role='examples']", $ns).appendchild($refsect2_to_insert)
                    
        }
        if(($mapping.reference -eq'internal') -and ($mapping.ids -notmatch "MISRA_C3")){
            foreach($rule in $mapping.ids.split(" ")){
                $rule=$rule.tolower()
                $rule="check_$rule"
                if(Test-Path $savepath\..\..\checks\bugfinder\$rule.xml ){
                    $check_obj=get_xml $savepath\..\..\checks\bugfinder\$rule.xml
                    $check_xml=$check_obj.xml
                    $refsect2_to_insert=new_elem 'refsect2' $iso_xml

                    $refsect2_to_insert_title=new_elem 'title' $iso_xml
                    $rule_title=$check_xml.refentry.refnamediv.refname
                    $refsect2_to_insert_title.innertext="$rule_title"
                    $refsect2_to_insert.appendchild($refsect2_to_insert_title) | out-null

                    $description_ref3=new_elem 'refsect3' $iso_xml
                    $check_description=$check_xml.selectsinglenode("//ns:refsect1[@role='description']", $ns)
                    $description_ref3.innerxml=$check_description.innerxml
                    $refsect2_to_insert.AppendChild($description_ref3) | out-null

                    if($description_ref3.selectsinglenode("./ns:refsect2[ns:title[text()='Risk']]", $ns).innerxml){
                        $check_risk=$description_ref3.selectsinglenode("./ns:refsect2[ns:title[text()='Risk']]", $ns)
                        $risk_ref3=new_elem 'refsect3' $iso_xml
                        $risk_ref3.innerxml=$check_risk.innerxml
                        $check_risk.parentnode.removechild($check_risk)
                        $refsect2_to_insert.AppendChild($risk_ref3)| out-null

                    
                    }
                    if($description_ref3.selectsinglenode("./ns:refsect2[ns:title[text()='Fix']]", $ns).innerxml){
                        $check_fix=$description_ref3.selectsinglenode("./ns:refsect2[ns:title[text()='Fix']]", $ns)
                        $fix_ref3=new_elem 'refsect3' $iso_xml
                        $fix_ref3.innerxml=$check_fix.innerxml
                        $check_fix.parentnode.removechild($check_fix)
                        $refsect2_to_insert.AppendChild($fix_ref3)| out-null

                    
                    }
                    
                    if($check_xml.SelectSingleNode("//ns:refsect1[@role='examples']", $ns).innerxml){
                        $refsect2_examples=$check_xml.SelectNodes("//ns:refsect1[@role='examples']/xi:include", $ns)
                        
                        foreach($refsect2_example in $refsect2_examples){
                            $href=$refsect2_example.href
                            $example_obj=get_xml $savepath\$href
                            $example_xml=$example_obj.xml
                            $example_ref3=new_elem 'refsect3' $iso_xml
                            $example_ref3.innerxml=$example_xml.refsect2.innerxml
                            $example_ref3.title.insertbefore($iso_xml.CreateTextNode('Example - '), $example_ref3.title.firstchild)
                            $refsect2_to_insert.AppendChild($example_ref3)
                            $example_refsect3s=$example_ref3.SelectNodes("./ns:refsect3",$ns)
                            foreach($example_refsect3 in $example_refsect3s){
                                $example_ref3=new_elem 'refsect3' $iso_xml
                                $example_ref3.innerxml=$example_refsect3.innerxml
                                $example_refsect3.parentnode.removechild($example_refsect3)
                                $refsect2_to_insert.AppendChild($example_ref3)| out-null
   

                            
                            }
                        }
                    
                    }
    


                    
                }
                else {
                    write-host "Error: $rule.xml not found!"
                    write-host "Check mapping for $check."
                    continue;
                }
                $iso_xml.SelectSingleNode("//ns:refsect1[@role='examples']", $ns).appendchild($refsect2_to_insert)
                    
            }
   
                    
        } 
    
    }
    $iso_id="iso_17961_$iso_id"

    $anchor=new_elem 'anchor' $iso_xml
    $anchor.SetAttribute("xml:id",$iso_id)
    $iso_xml.refentry.info.AppendChild($anchor) | Out-Null

    save_noBOM $savepath\$iso_id.xml $iso_xml
    p4 add -d -c default $savepath\$iso_id.xml
  



}


