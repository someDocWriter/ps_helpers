."H:\xml_script\include\start.ps1"


# Path for checker ref page template
$template="\\mathworks\devel\jobarchive\Bdoctooling\latest_pass\matlab\doc\tools\Oxygen\frameworks\tmwbook.framework\templates\tmwbook\"


Set-Variable savepath $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\coding_rules\cwe

if(-not(Test-Path $savepath)  ) {mkdir $savepath};

[xml]$cwe_native_catalog=get-content //mathworks/devel/jobarchive/Bpolyspace_mbd/latest_pass/matlab/polyspace/src/shared/definitions/catalogs/cwe_native_catalog.xml


# $list=$cwe_native_catalog.selectnodes("//check[@implemented='true']").id | sort {[int]$_}
foreach($id in $list){

    #Get check info from catalog
    $check=$cwe_native_catalog.SelectSingleNode("//check[@id='$id']") 
    if(-not($check.outerxml)){
        Write-Host "$id could not be found in XML catalog, skipping"
        continue;
    }    
	$cert_cpp_family=$check.parentnode.name
    $cert_cpp_family=$category_num[$cert_cpp_family]    
    $cert_cpp_id=$check.id
    $cert_cpp_title="CERT C++: $cert_cpp_id"
    $cert_cpp_description=$check.description

    #Check if page already exists
    $test_id=("cert_cpp_$cert_cpp_id").tolower()
    if(Test-Path $savepath\$test_id.xml) {
        write-host "$test_id.xml already exists, skipping"
        continue;}

    #create page using Other ref template
    $cert_cpp_obj=get_xml $template\Reference_page-Other.xml
    $cert_cpp_xml=$cert_cpp_obj.xml    
    $cert_cpp_xml.refentry.role="runtimecheck"
    
    #Generate xml ID
    $uuid=(New-Guid).guid
    $uuid="mw_"+$uuid
    $cert_cpp_xml.refentry.id="$uuid"

    #delete synopsis element
    $refsynopsisdiv=$cert_cpp_xml.SelectSingleNode("//ns:refsynopsisdiv",$ns)
    $refsynopsisdiv.ParentNode.RemoveChild($refsynopsisdiv) | Out-Null

    #add introduce in and refentrytitle
    $cert_cpp_xml.refentry.info.releaseinfo.introduced="R2022b"

    $refmeta=new_elem "refmeta" $cert_cpp_xml
    $refentrytitle=new_elem "refentrytitle" $cert_cpp_xml
    $refentrytitle.InnerText="$cert_cpp_title"
    $refmeta.AppendChild($refentrytitle) | Out-Null
    $cert_cpp_xml.refentry.InsertAfter($refmeta, $cert_cpp_xml.refentry.info) | out-null
    
    #add refname and purpose line
    $refname=$cert_cpp_xml.SelectSingleNode("//ns:refname",$ns)
    $refname.InnerText="$cert_cpp_title"

    $refpurpose=$cert_cpp_xml.SelectSingleNode("//ns:refpurpose",$ns)
    $refpurpose.InnerText="$cert_cpp_description"

    #Description
    $refsect1_description=$cert_cpp_xml.SelectSingleNode("//ns:refsect1",$ns)
    $refsect1_description.title="Description"
    $refsect1_description.SetAttribute('role', 'description')

    #Rule definition
    $refsect2_definition=new_elem 'refsect2' $cert_cpp_xml
    $definition_title=new_elem 'title' $cert_cpp_xml
    $definition_title.innertext='Rule Definition'
    $refsect2_definition.appendchild($definition_title) | out-null

    $emphasis_definition=new_elem 'emphasis' $cert_cpp_xml
    if($cert_cpp_description[-1] -eq '.'){
        $emphasis_definition.innertext=$cert_cpp_description
    }
    else{
        $emphasis_definition.innertext="$cert_cpp_description."
    }

    $footnote=new_elem 'footnote' $cert_cpp_xml
    $footnote.innerxml=$existing_footnote.innerxml
    $emphasis_definition.AppendChild($footnote) | Out-Null

    $para_definition=new_elem 'para' $cert_cpp_xml
    $para_definition.appendchild($emphasis_definition) | out-null
    $refsect2_definition.appendchild($para_definition) | out-null
    $refsect1_description.appendchild($refsect2_definition) | Out-Null

    #Polyspace Implementation
    $refsect2_implementation=new_elem 'refsect2' $cert_cpp_xml
    $implementation_title=new_elem 'title' $cert_cpp_xml

    $product_xinclude=new_elem 'xi:include' $cert_cpp_xml
    $product_xinclude.href="urn:mathworks:pn:tm_polyspace.xml"
    $product_xinclude.fallback."#comment"="fallback for tm_polyspace"

    $implementation_title.appendchild($product_xinclude) | out-null
    $implementation_title.AppendChild($cert_cpp_xml.CreateTextNode(" Implementation")) | out-null
    $refsect2_implementation.AppendChild($implementation_title) |out-null

    $refsect2_implementation_para=new_elem 'para' $cert_cpp_xml
    $refsect2_implementation_para.appendchild($cert_cpp_xml.CreateTextNode("This checker checks for ")) | out-null
    $refsect2_implementation.AppendChild($refsect2_implementation_para) | out-null

    $refsect1_description.AppendChild($refsect2_implementation) | Out-Null

    #Example refsect1

    $refsect1_example=titled_elem 'refsect1' 'Examples' $cert_cpp_xml
    $refsect1_example.SetAttribute('role','examples')

    $refsect2_example=titled_elem 'refsect2' 'Replace me' $cert_cpp_xml
    $refsect3_issue=titled_elem 'refsect3' 'Issue' $cert_cpp_xml
    $refsect3_issue.AppendChild($cert_cpp_xml.CreateElement('para', "http://docbook.org/ns/docbook")) | Out-Null
    $refsect3_risk=titled_elem 'refsect3' 'Risk' $cert_cpp_xml
    $refsect3_risk.AppendChild($cert_cpp_xml.CreateElement('para', "http://docbook.org/ns/docbook")) | Out-Null
    $refsect3_fix=titled_elem 'refsect3' 'Fix' $cert_cpp_xml
    $refsect3_fix.AppendChild($cert_cpp_xml.CreateElement('para', "http://docbook.org/ns/docbook")) | Out-Null
    $refsect3_example=titled_elem 'refsect3' 'Example -' $cert_cpp_xml # 2014 is UTF-8 code for em dash
    $refsect3_example.appendchild($cert_cpp_xml.CreateElement('programlisting', "http://docbook.org/ns/docbook")) | out-null
    $refsect3_correction=titled_elem 'refsect3' 'Correction -' $cert_cpp_xml # 2014 is UTF-8 code for em dash
    $refsect3_correction.appendchild($cert_cpp_xml.CreateElement('programlisting', "http://docbook.org/ns/docbook")) | out-null

    append_to_elem $refsect2_example @($refsect3_issue, $refsect3_risk, $refsect3_fix, $refsect3_example, $refsect3_correction)
    $refsect1_example.AppendChild($refsect2_example) | Out-Null

    #related links
    $related_links=$cert_cpp_xml.SelectSingleNode("//ns:relatedlinks", $ns)
    $related_links.innerxml=$existing_relatedlinks.InnerXml
    $related_links.parentnode.insertBefore($refsect1_example, $related_links)

    $related_links.externalgroup.link.innertext="$cert_cpp_id"
    $external_link_href=$rule[$rule.IndexOf($cert_cpp_id)+1] 
    $related_links.externalgroup.link.href="$external_link_href"
   
    #Add check information section before related links
    $member=new_elem 'member' $cert_cpp_xml
    $emphasis=new_elem 'emphasis' $cert_cpp_xml
    $emphasis.SetAttribute('role','bold')
    $emphasis.InnerText='Group:'
    $member.AppendChild($emphasis) |Out-Null
    $cert_cpp_family="Rule $cert_cpp_family"
    
    $member.AppendChild($cert_cpp_xml.CreateTextNode(" $cert_cpp_family")) | Out-Null
    $simplelist=new_elem 'simplelist' $cert_cpp_xml
    $simplelist.Appendchild($member) |Out-Null


    $last_ref=titled_elem 'refsect1' 'Check Information' $cert_cpp_xml
    $last_ref.SetAttribute('role', 'checkinformation')

    $last_ref.appendchild($simplelist) | Out-Null

    $related_links.ParentNode.InsertBefore($last_ref,$related_links)


    #Remove unused xml:id attributes
    $with_IDs=$cert_cpp_xml.SelectNodes("//*[@xml:id='mw_`${uuid}']", $ns)
    if($with_IDs.id){
        foreach($with_ID in $with_IDs){ $with_ID.RemoveAttribute("xml:id") | Out-Null }
    }
    #create anchor then save and add to default changelist
    $cert_cpp_id="cert_cpp_$cert_cpp_id".tolower()
    $anchor_id=$cert_cpp_id.replace("-", "_")
    $anchor=new_elem 'anchor' $cert_cpp_xml
    $anchor.SetAttribute("xml:id",$anchor_id)
    $cert_cpp_xml.refentry.info.AppendChild($anchor) | Out-Null

    save_noBOM $savepath\$cert_cpp_id.xml $cert_cpp_xml
    p4 add -d -c default $savepath\$cert_cpp_id.xml
}
write-host going to $here
Set-Location $here

