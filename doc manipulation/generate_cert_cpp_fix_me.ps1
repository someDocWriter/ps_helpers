."H:\xml_script\include\start.ps1"


[hashtable]$category_num=@{};
$category_num["Declarations and Initialization (DCL)"]="01. Declarations and Initialization (DCL)";
$category_num["Expressions (EXP)"]="02. Expressions (EXP)";
$category_num["Integers (INT)"]="03. Integers (INT)";
$category_num["Containers (CTR)"]="04. Containers (CTR)";
$category_num["Characters and Strings (STR)"]="05. Characters and Strings (STR)";
$category_num["Memory Management (MEM)"]="06. Memory Management (MEM)";
$category_num["Input Output (FIO)"]="07. Input Output (FIO)";
$category_num["Exceptions and Error Handling (ERR)"]="08. Exceptions and Error Handling (ERR)";
$category_num["Object Oriented Programming (OOP)"]="09. Object Oriented Programming (OOP)";
$category_num["Concurrency (CON)"]="10. Concurrency (CON)";
$category_num["Miscellaneous (MSC)"]="49. Miscellaneous (MSC)";


$rule=Get-Content D:\R2021a\CERT_CPP_rules_url.txt


# Path for checker ref page template
Set-Variable template \\mathworks\devel\jobarchive\Bdoctooling\latest_pass\matlab\doc\tools\Oxygen\frameworks\tmwbook.framework\templates\tmwbook\;


Set-Variable savepath $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\coding_rules\cert_cpp

if(-not(Test-Path $savepath)  ) {mkdir $savepath};

[xml]$cert_cpp_catalog=get-content //mathworks/devel/jobarchive/Bpolyspace_mbd/latest_pass/matlab/polyspace/src/shared/definitions/catalogs/cert_cpp_catalog.xml

#Grab footnote text and related links from existing file
$files=Get-ChildItem $savepath\*.xml
$existing_file=get_xml $files[0]
$existing_footnote=$existing_file.xml.SelectSingleNode("//ns:footnote", $ns)
$existing_relatedlinks=$existing_file.xml.SelectSingleNode("//ns:relatedlinks", $ns)

foreach($id in $list){

    #Get check info from catalog
    $check=$cert_cpp_catalog.SelectSingleNode("//check[@id='$id']") 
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
    $cert_cpp_xml=get_xml $template\Reference_page-Other.xml
    $cert_cpp_xml.xml.refentry.role="runtimecheck"
    
    #Generate xml ID
    $uuid=(New-Guid).guid
    $uuid="mw_"+$uuid
    $cert_cpp_xml.xml.refentry.id="$uuid"

    #delete synopsis element
    $refsynopsisdiv=$cert_cpp_xml.xml.SelectSingleNode("//ns:refsynopsisdiv",$ns)
    $refsynopsisdiv.ParentNode.RemoveChild($refsynopsisdiv) | Out-Null

    #add introduce in and refentrytitle
    $cert_cpp_xml.xml.refentry.info.releaseinfo.introduced="R2022b"

    $refmeta=new_elem "refmeta" $cert_cpp_xml.xml
    $refentrytitle=new_elem "refentrytitle" $cert_cpp_xml.xml
    $refentrytitle.InnerText="$cert_cpp_title"
    $refmeta.AppendChild($refentrytitle) | Out-Null
    $cert_cpp_xml.xml.refentry.InsertAfter($refmeta, $cert_cpp_xml.xml.refentry.info) | out-null
    
    #add refname and purpose line
    $refname=$cert_cpp_xml.xml.SelectSingleNode("//ns:refname",$ns)
    $refname.InnerText="$cert_cpp_title"

    $refpurpose=$cert_cpp_xml.xml.SelectSingleNode("//ns:refpurpose",$ns)
    $refpurpose.InnerText="$cert_cpp_description"

    #Description
    $refsect1_description=$cert_cpp_xml.xml.SelectSingleNode("//ns:refsect1",$ns)
    $refsect1_description.title="Description"
    $refsect1_description.SetAttribute('role', 'description')

    #Rule definition
    $refsect2_definition=new_elem 'refsect2' $cert_cpp_xml.xml
    $definition_title=new_elem 'title' $cert_cpp_xml.xml
    $definition_title.innertext='Rule Definition'
    $refsect2_definition.appendchild($definition_title) | out-null

    $emphasis_definition=new_elem 'emphasis' $cert_cpp_xml.xml
    if($cert_cpp_description[-1] -eq '.'){
        $emphasis_definition.innertext=$cert_cpp_description
    }
    else{
        $emphasis_definition.innertext="$cert_cpp_description."
    }

    $footnote=new_elem 'footnote' $cert_cpp_xml.xml
    $footnote.innerxml=$existing_footnote.innerxml
    $emphasis_definition.AppendChild($footnote) | Out-Null

    $para_definition=new_elem 'para' $cert_cpp_xml.xml
    $para_definition.appendchild($emphasis_definition) | out-null
    $refsect2_definition.appendchild($para_definition) | out-null
    $refsect1_description.appendchild($refsect2_definition) | Out-Null

    #Polyspace Implementation
    $refsect2_implementation=new_elem 'refsect2' $cert_cpp_xml.xml
    $implementation_title=new_elem 'title' $cert_cpp_xml.xml

    $product_xinclude=new_elem 'xi:include' $cert_cpp_xml.xml
    $product_xinclude.href="urn:mathworks:pn:tm_polyspace.xml"
    $product_xinclude.fallback."#comment"="fallback for tm_polyspace"

    $implementation_title.appendchild($product_xinclude) | out-null
    $implementation_title.AppendChild($cert_cpp_xml.xml.CreateTextNode(" Implementation")) | out-null
    $refsect2_implementation.AppendChild($implementation_title) |out-null

    $refsect2_implementation_para=new_elem 'para' $cert_cpp_xml.xml
    $refsect2_implementation_para.appendchild($cert_cpp_xml.xml.CreateTextNode("This checker checks for ")) | out-null
    $refsect2_implementation.AppendChild($refsect2_implementation_para) | out-null

    $refsect1_description.AppendChild($refsect2_implementation) | Out-Null

    #Example refsect1

    $refsect1_example=titled_elem 'refsect1' 'Examples' $cert_cpp_xml.xml
    $refsect1_example.SetAttribute('role','examples')

    $refsect2_example=titled_elem 'refsect2' 'Replace me' $cert_cpp_xml.xml
    $refsect3_issue=titled_elem 'refsect3' 'Issue' $cert_cpp_xml.xml
    $refsect3_issue.AppendChild($cert_cpp_xml.xml.CreateElement('para', "http://docbook.org/ns/docbook")) | Out-Null
    $refsect3_risk=titled_elem 'refsect3' 'Risk' $cert_cpp_xml.xml
    $refsect3_risk.AppendChild($cert_cpp_xml.xml.CreateElement('para', "http://docbook.org/ns/docbook")) | Out-Null
    $refsect3_fix=titled_elem 'refsect3' 'Fix' $cert_cpp_xml.xml
    $refsect3_fix.AppendChild($cert_cpp_xml.xml.CreateElement('para', "http://docbook.org/ns/docbook")) | Out-Null
    $refsect3_example=titled_elem 'refsect3' 'Example -' $cert_cpp_xml.xml # 2014 is UTF-8 code for em dash
    $refsect3_example.appendchild($cert_cpp_xml.xml.CreateElement('programlisting', "http://docbook.org/ns/docbook")) | out-null
    $refsect3_correction=titled_elem 'refsect3' 'Correction -' $cert_cpp_xml.xml # 2014 is UTF-8 code for em dash
    $refsect3_correction.appendchild($cert_cpp_xml.xml.CreateElement('programlisting', "http://docbook.org/ns/docbook")) | out-null

    append_to_elem $refsect2_example @($refsect3_issue, $refsect3_risk, $refsect3_fix, $refsect3_example, $refsect3_correction)
    $refsect1_example.AppendChild($refsect2_example) | Out-Null

    #related links
    $related_links=$cert_cpp_xml.xml.SelectSingleNode("//ns:relatedlinks", $ns)
    $related_links.innerxml=$existing_relatedlinks.InnerXml
    $related_links.parentnode.insertBefore($refsect1_example, $related_links)

    $related_links.externalgroup.link.innertext="$cert_cpp_id"
    $external_link_href=$rule[$rule.IndexOf($cert_cpp_id)+1] 
    $related_links.externalgroup.link.href="$external_link_href"
   
    #Add check information section before related links
    $member=new_elem 'member' $cert_cpp_xml.xml
    $emphasis=new_elem 'emphasis' $cert_cpp_xml.xml
    $emphasis.SetAttribute('role','bold')
    $emphasis.InnerText='Group:'
    $member.AppendChild($emphasis) |Out-Null
    $cert_cpp_family="Rule $cert_cpp_family"
    
    $member.AppendChild($cert_cpp_xml.xml.CreateTextNode(" $cert_cpp_family")) | Out-Null
    $simplelist=new_elem 'simplelist' $cert_cpp_xml.xml
    $simplelist.Appendchild($member) |Out-Null


    $last_ref=titled_elem 'refsect1' 'Check Information' $cert_cpp_xml.xml
    $last_ref.SetAttribute('role', 'checkinformation')

    $last_ref.appendchild($simplelist) | Out-Null

    $related_links.ParentNode.InsertBefore($last_ref,$related_links)


    #Remove unused xml:id attributes
    $with_IDs=$cert_cpp_xml.xml.SelectNodes("//*[@xml:id='mw_`${uuid}']", $ns)
    if($with_IDs.id){
        foreach($with_ID in $with_IDs){ $with_ID.RemoveAttribute("xml:id") | Out-Null }
    }
    #create anchor then save and add to default changelist
    $cert_cpp_id="cert_cpp_$cert_cpp_id".tolower()
    $anchor_id=$cert_cpp_id.replace("-", "_")
    $anchor=new_elem 'anchor' $cert_cpp_xml.xml
    $anchor.SetAttribute("xml:id",$anchor_id)
    $cert_cpp_xml.xml.refentry.info.AppendChild($anchor) | Out-Null

    save_noBOM $savepath\$cert_cpp_id.xml $cert_cpp_xml.xml
    p4 add -d -c default $savepath\$cert_cpp_id.xml
}
write-host going to $here
Set-Location $here

