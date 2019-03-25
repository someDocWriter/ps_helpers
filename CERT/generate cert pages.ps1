#Generate CERT pages from CERT catalog mapping (reference=internal only!)
#using existing checkers and MISRA pages.

."H:\xml_script\include\start.ps1"

# Path to list of CERT rules URL:
Set-Variable CERT_rule_url \\mathworks\Public\Nadjib_Benatmane\scripts\BugFinder_checker\CERT_rules_url.txt
# Path to list of CERT recommendationss URL:
Set-Variable CERT_recommendation_url \\mathworks\Public\Nadjib_Benatmane\scripts\BugFinder_checker\CERT_recommendations_url.txt

[hashtable]$category_num=@{};
$category_num["Preprocessor (PRE)"]="01. Preprocessor (PRE)";
$category_num["Declarations and Initialization (DCL)"]="02. Declarations and Initialization (DCL)";
$category_num["Expressions (EXP)"]="03. Expressions (EXP))";
$category_num["Integers (INT)"]="04. Integers (INT)";
$category_num["Floating Point (FLP)"]="05. Floating Point (FLP)";
$category_num["Arrays (ARR)"]="06. Arrays (ARR)";
$category_num["Characters and Strings (STR)"]="07. Characters and Strings (STR)";
$category_num["Memory Management (MEM)"]="08. Memory Management (MEM)";
$category_num["Input Output (FIO)"]="09. Input Output (FIO)";
$category_num["Environment (ENV)"]="10. Environment (ENV)";
$category_num["Signals (SIG)"]="11. Signals (SIG)";
$category_num["Error Handling (ERR)"]="12. Error Handling (ERR)";
$category_num["Application Programming Interfaces (API)"]="13. Application Programming Interfaces (API)";
$category_num["Concurrency (CON)"]="14. Concurrency (CON)";
$category_num["Miscellaneous (MSC)"]="48. Miscellaneous (MSC)";
$category_num["POSIX (POS)"]="50. POSIX (POS)";
$category_num["Microsoft Windows (WIN)"]="51. Microsoft Windows (WIN)";


$rule=Get-Content $CERT_rule_url
$recommendation=Get-Content $CERT_recommendation_url

# Path for checker ref page template
Set-Variable template \\mathworks\devel\jobarchive\Bdoctooling\latest_pass\matlab\doc\tools\Oxygen\frameworks\tmwbook.framework\templates\tmwbook\;


Set-Variable savepath $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\coding_rules\cert_c

if(-not(Test-Path $savepath)  ) {mkdir $savepath};

[xml]$cert_catalog=get-content //mathworks/devel/jobarchive/Blcmdaleaf/latest_pass/matlab/polyspace/src/shared/definitions/catalogs/cert_catalog.xml

$checks=$cert_catalog.SelectNodes("//check[@implemented='true' and not(@deprecated='true')]")

foreach($check in $checks){

    #Get check info from catalog
	$cert_family=$check.parentnode.name
    $cert_family=$category_num[$cert_family]
    $cert_category=$check.cert_category # rule or description
    $cert_id=$check.id
    $cert_title="CERT C: Rec. $cert_id"
    if($cert_category -eq 'rule') { $cert_title="CERT C: Rule $cert_id"}

    $cert_description=$check.description

    #Check if page already exists
    $test_id=("cert_c_$cert_id").tolower()
    if(Test-Path $savepath\$test_id.xml) {continue;}
    
    #Load template ref page
    $cert_xml=get_xml \\mathworks\devel\jobarchive\Bdoctooling\latest_pass\matlab\doc\tools\Oxygen\frameworks\tmwbook.framework\templates\tmwbook\Reference_page-Polyspace_Check.xml

    #Generate XML ID for ref page
    $uuid=(New-Guid).guid
    $uuid="mw_"+$uuid
    $cert_xml.refentry.id="$uuid"

    $cert_xml.refentry.info.releaseinfo.introduced="R2019a"

    #Remove unneeded refsect1
    $refsect1_to_delete=$cert_xml.SelectSingleNode("//ns:refsect1[./ns:title[text()='Diagnosing This Check']]",$ns)
    $refsect1_to_delete.ParentNode.RemoveChild($refsect1_to_delete) |Out-Null

    $refsect1_to_delete=$cert_xml.SelectSingleNode("//ns:refsect1[./ns:title[text()='Result Information']]",$ns)
    $refsect1_to_delete.ParentNode.RemoveChild($refsect1_to_delete) |Out-Null

    #Remove unneeded refsect2

    #add links to related links section
    $relatedlinks=$cert_xml.SelectSingleNode("//ns:relatedlinks",$ns)

    $refsgroup=$cert_xml.SelectSingleNode("//ns:refsgroup",$ns)

    $analysisopt=new_elem 'analysisopt' $cert_xml
    $analysisopt.href="bugfinder_ref#mw_20f7fbef-f50b-4a4f-a681-74843cdc6ff9"
    $analysisopt.InnerText='Check SEI CERT-C (-cert-c)'
    $analysisopt.setattribute('shareproduct', 'bugfinder')| Out-Null
    $refsgroup.appendchild($analysisopt) |Out-Null

    $concepts=$cert_xml.SelectSingleNode("//ns:conceptsgroup",$ns)
    

    $bf_link=new_elem 'link' $cert_xml
    $bf_link.Attributes.Append($cert_xml.CreateAttribute('xlink','role',"http://www.w3.org/1999/xlink")) | Out-Null 
    $bf_link.role="http://docbook.org/xlink/role/olink"
    $bf_link.setattribute('shareproduct', 'bugfinder')
    $bf_link.href="bugfinder_ug#mw_08f82b7a-bcbd-468d-82b5-c9c68b7ae54d"

    $cp_link=new_elem 'link' $cert_xml
    $cp_link.Attributes.Append($cert_xml.CreateAttribute('xlink','role',"http://www.w3.org/1999/xlink")) | Out-Null 
    $cp_link.role="http://docbook.org/xlink/role/olink"
    $cp_link.setattribute('shareproduct', 'codeprover')
    $cp_link.href="codeprover_ug#mw_08f82b7a-bcbd-468d-82b5-c9c68b7ae54d"

    $concepts.appendchild($bf_link) |out-null
    $concepts.appendchild($cp_link) |out-null

    $externalgroup=$cert_xml.selectsinglenode("//ns:externalgroup",$ns)
    $link=new_elem 'link' $cert_xml
    $link.innertext="$cert_id"
    if($cert_category -eq "rule"){ $href=$rule[$rule.IndexOf($cert_id)+1] }
    else{ $href=$recommendation[$recommendation.IndexOf($cert_id)+1]  }
    $link.href="$href"

    $externalgroup.appendchild($link) | Out-Null

    #Remove unused xml:id attributes
    $with_IDs=$cert_xml.SelectNodes("//*[@xml:id='mw_`${uuid}']", $ns)
    if($with_IDs.id){
        foreach($with_ID in $with_IDs){ $with_ID.RemoveAttribute("xml:id") | Out-Null }
    }

    #add refname and refentryname
    $refname=$cert_xml.SelectSingleNode("//ns:refname",$ns)
    $refname.InnerText="$cert_title"
    $refentrytitle=$cert_xml.SelectSingleNode("//ns:refentrytitle",$ns)
    $refentrytitle.InnerText="$cert_title"

    $refpurpose=$cert_xml.SelectSingleNode("//ns:refpurpose",$ns)
    $refpurpose.InnerText="$cert_description"

    #create Rule definition refsect2 and add it to Description refsect1
    $rule_description_title= new_elem 'title' $cert_xml
    $rule_description_title.innertext="Rule Definition"
    $rule_description_refsect2=new_elem 'refsect2' $cert_xml
    $rule_description_para=$cert_xml.SelectSingleNode("//ns:refsect1[@role='description']/ns:para",$ns)
    $rule_description_para.emphasis.RemoveAttribute('role') 
    $rule_description_para.emphasis.innertext="$cert_description."
    $rule_description_refsect2.appendchild($rule_description_title) |Out-Null
    $rule_description_refsect2.appendchild($rule_description_para) | Out-Null
    $cert_xml.SelectSingleNode("//ns:refsect1[@role='description']", $ns).appendchild($rule_description_refsect2)

    #Remove existing refsect2 in Examples section
    $refsect2s=$cert_xml.SelectNodes("//ns:refsect1[@role='examples']/ns:refsect2",$ns)
    foreach($refsect2 in $refsect2s){ $cert_xml.SelectSingleNode("//ns:refsect1[@role='examples']", $ns).removechild($refsect2)}

    #Add check information section before related links
    $member=new_elem 'member' $cert_xml
    $emphasis=new_elem 'emphasis' $cert_xml
    $emphasis.SetAttribute('role','bold')
    $emphasis.InnerText='Group:'
    $member.AppendChild($emphasis) |Out-Null
    if($cert_category -eq 'rule') { $cert_family="Rule $cert_family"}
    else{$cert_family="Rec. $cert_family"}
    $member.AppendChild($cert_xml.CreateTextNode(" $cert_family")) | Out-Null
    $simplelist=new_elem 'simplelist' $cert_xml
    $simplelist.Appendchild($member) |Out-Null


    $last_ref=new_elem 'refsect1' $cert_xml
    $last_ref.SetAttribute('role', 'checkinformation')
    $title=new_elem 'title' $cert_xml
    $title.innertext="Check Information"
    $last_ref.appendchild($title) | Out-Null
    $last_ref.appendchild($simplelist) | Out-Null

    $relatedlinks.ParentNode.InsertBefore($last_ref,$relatedlinks)

    foreach($mapping in $check.mapping){
        if(($mapping.reference -eq'internal') -and ($mapping.ids -match "MISRA_C3")){
            foreach($mapped_rule in $mapping.ids.split(" ")){
                $mapped_rule=$mapped_rule.replace("MISRA_C3_","")
                $mapped_rule=$mapped_rule.replace("DIR_","d")
                if(Test-Path $savepath\..\misra_c_2012\$mapped_rule.xml){
                    $misra_xml=get_xml $savepath\..\misra_c_2012\$mapped_rule.xml

                    $refsect2_to_insert=new_elem 'refsect2' $cert_xml

                    $refsect2_to_insert_title=new_elem 'title' $cert_xml
                    $rule_title=$misra_xml.refentry.refnamediv.refname
                    $refsect2_to_insert_title.innertext="$rule_title"
                    $refsect2_to_insert.appendchild($refsect2_to_insert_title) | out-null

                    $description_ref3=new_elem 'refsect3' $cert_xml
                    $description_ref3_title=new_elem 'title' $cert_xml
                    $description_ref3_title.innertext="Description"
                    $description_ref3.appendchild($description_ref3_title) | out-null
                    $para_def=$misra_xml.SelectNodes("//ns:refsect2[ns:title[contains(.,'Definition')]]//ns:para", $ns)
                    $para=new_elem 'para' $cert_xml
                    $para.innerxml=$para_def.innerxml
                    $description_ref3.appendchild($para) | Out-Null

                    if($misra_xml.SelectNodes("//ns:refsect2[ns:title[contains(.,'Implementation')]]//ns:para", $ns).innerxml){
                        
                        $paras_impl=$misra_xml.SelectNodes("//ns:refsect2[ns:title[contains(.,'Implementation')]]//ns:para", $ns)
                        foreach($para_impl in $paras_impl){
                            $para=new_elem 'para' $cert_xml
                            $para.innerxml=$para_impl.innerxml
                            $description_ref3.AppendChild($para) | out-null
                        
                        }
                    
                    }
                    $refsect2_to_insert.AppendChild($description_ref3) | out-null

                    if($misra_xml.SelectSingleNode("//ns:refsect2[ns:title[text()='Rationale']]", $ns).innerxml){
                        $rationale_section=$misra_xml.SelectSingleNode("//ns:refsect2[ns:title[text()='Rationale']]", $ns)
                        $risk_ref3=new_elem 'refsect3' $cert_xml
                        $risk_ref3.innerxml=$rationale_section.innerxml
                        $risk_ref3.title.innertext='Risk'
                        $refsect2_to_insert.AppendChild($risk_ref3) | out-null
                    
                    }
                    if($misra_xml.SelectSingleNode("//ns:refsect1[@role='examples']", $ns).innerxml){
                        $refsect2_examples=$misra_xml.SelectNodes("//ns:refsect1[@role='examples']/ns:refsect2", $ns)
                        
                        foreach($refsect2_example in $refsect2_examples){
                            $example_ref3=new_elem 'refsect3' $cert_xml
                            $example_ref3.innerxml=$refsect2_example.innerxml
                            $example_ref3.title.insertbefore($cert_xml.CreateTextNode('Example - '), $example_ref3.title.firstchild)
                            $refsect2_to_insert.AppendChild($example_ref3)
                            $example_refsect3s=$example_ref3.SelectNodes("./ns:refsect3",$ns)
                            foreach($example_refsect3 in $example_refsect3s){
                                $example_ref3=new_elem 'refsect3' $cert_xml
                                $example_ref3.innerxml=$example_refsect3.innerxml
                                $example_refsect3.parentnode.removechild($example_refsect3)
                                $refsect2_to_insert.AppendChild($example_ref3)| out-null
                            }
                        }
                    
                    }
    


                    
                }
                else {
                    write-host "Error: $mapped_rule.xml not found!"
                    write-host "Check mapping for $check."
                    continue;
                }
                $cert_xml.SelectSingleNode("//ns:refsect1[@role='examples']", $ns).appendchild($refsect2_to_insert)
                    
            }
           
                    
        }
        if(($mapping.reference -eq'internal') -and ($mapping.ids -notmatch "MISRA_C3")){
            foreach($mapped_rule in $mapping.ids.split(" ")){
                $mapped_rule=$mapped_rule.tolower()
                $mapped_rule="check_$mapped_rule"
                if(Test-Path $savepath\..\..\checks\bugfinder\$mapped_rule.xml ){
                    $check_xml=get_xml $savepath\..\..\checks\bugfinder\$mapped_rule.xml

                    $refsect2_to_insert=new_elem 'refsect2' $cert_xml

                    $refsect2_to_insert_title=new_elem 'title' $cert_xml
                    $rule_title=$check_xml.refentry.refnamediv.refname
                    $refsect2_to_insert_title.innertext="$rule_title"
                    $refsect2_to_insert.appendchild($refsect2_to_insert_title) | out-null

                    $description_ref3=new_elem 'refsect3' $cert_xml
                    $check_description=$check_xml.selectsinglenode("//ns:refsect1[@role='description']", $ns)
                    $description_ref3.innerxml=$check_description.innerxml
                    $refsect2_to_insert.AppendChild($description_ref3) | out-null

                    if($description_ref3.selectsinglenode("./ns:refsect2[ns:title[text()='Risk']]", $ns).innerxml){
                        $check_risk=$description_ref3.selectsinglenode("./ns:refsect2[ns:title[text()='Risk']]", $ns)
                        $risk_ref3=new_elem 'refsect3' $cert_xml
                        $risk_ref3.innerxml=$check_risk.innerxml
                        $check_risk.parentnode.removechild($check_risk)
                        $refsect2_to_insert.AppendChild($risk_ref3)| out-null

                    
                    }
                    if($description_ref3.selectsinglenode("./ns:refsect2[ns:title[text()='Fix']]", $ns).innerxml){
                        $check_fix=$description_ref3.selectsinglenode("./ns:refsect2[ns:title[text()='Fix']]", $ns)
                        $fix_ref3=new_elem 'refsect3' $cert_xml
                        $fix_ref3.innerxml=$check_fix.innerxml
                        $check_fix.parentnode.removechild($check_fix)
                        $refsect2_to_insert.AppendChild($fix_ref3)| out-null

                    
                    }
                    
                    if($check_xml.SelectSingleNode("//ns:refsect1[@role='examples']", $ns).innerxml){
                        $refsect2_examples=$check_xml.SelectNodes("//ns:refsect1[@role='examples']/xi:include", $ns)
                        
                        foreach($refsect2_example in $refsect2_examples){
                            $href=$refsect2_example.href
                            $example_xml=get_xml $savepath\$href
                            $example_ref3=new_elem 'refsect3' $cert_xml
                            $example_ref3.innerxml=$example_xml.refsect2.innerxml
                            $example_ref3.title.insertbefore($cert_xml.CreateTextNode('Example - '), $example_ref3.title.firstchild)
                            $refsect2_to_insert.AppendChild($example_ref3)
                            $example_refsect3s=$example_ref3.SelectNodes("./ns:refsect3",$ns)
                            foreach($example_refsect3 in $example_refsect3s){
                                $example_ref3=new_elem 'refsect3' $cert_xml
                                $example_ref3.innerxml=$example_refsect3.innerxml
                                $example_refsect3.parentnode.removechild($example_refsect3)
                                $refsect2_to_insert.AppendChild($example_ref3)| out-null
   

                            
                            }
                        }
                    
                    }
    


                    
                }
                else {
                    write-host "Error: $mapped_rule.xml not found!"
                    write-host "Check mapping for $check."
                    continue;
                }
                $cert_xml.SelectSingleNode("//ns:refsect1[@role='examples']", $ns).appendchild($refsect2_to_insert)
                    
            }
   
                    
        } 
    
    }
    $cert_id="cert_c_$cert_id".tolower()
    $anchor_id=$cert_id.replace("-", "_")

    $anchor=new_elem 'anchor' $cert_xml
    $anchor.SetAttribute("xml:id",$anchor_id)
    $cert_xml.refentry.info.AppendChild($anchor) | Out-Null

    save_noBOM $savepath\$cert_id.xml $cert_xml
    p4 add -d -c default $savepath\$cert_id.xml
  



}



$files=dir .\matlab\doc\src\toolbox\shareddoc\polyspace\ref\coding_rules\cert_cpp\*.xml

foreach($file in $files){

    #p4 edit $file
    $cert_xml=get_xml $file

    $refentrytitle=$cert_xml.selectsinglenode("//ns:refentrytitle", $ns)
    $refname=$cert_xml.selectsinglenode("//ns:refname", $ns)
    $text1=$refentrytitle.InnerText
    $text1=$text1.replace("Rule ", "")

    $refentrytitle.InnerText="$text1"
    $refname.Innertext="$text1"
   # if($rows.parentnode) { $file.name }


    save_noBOM $file $cert_xml


    

}
