<# $count=0

$list=@()

foreach($line in $csv){

if($line -match "\w+\d+-CPP"){

    $list+=$Matches.values
    $count++
    }

}


foreach($id in $list){

    $check=$autosar_catalog.SelectSingleNode("//check[contains(@id,'$id')]")

    if(-not($check.outerxml))
         { write-host $id Not found}

    #$check.description



}
 #>


."H:\xml_script\include\start.ps1"

[xml]$autosar_catalog=Get-Content //mathworks/devel/jobarchive/Bpolyspace/latest_pass/matlab/polyspace/src/shared/definitions/catalogs/autosar_cpp14_catalog.xml


# Path for checker ref page template
Set-Variable template \\mathworks\devel\jobarchive\Bdoctooling\latest_pass\matlab\doc\tools\Oxygen\frameworks\tmwbook.framework\templates\tmwbook\;
Set-Variable savepath $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\coding_rules\autosar_cpp14


#$checks=$autosar_catalog.SelectNodes("//check[@implemented='true']")

foreach($id in $list){
$id

    $check=$autosar_catalog.SelectSingleNode("//check[contains(@id,'$id')]")
	$autosar_family=($check.parentnode.name -replace "\d+", "").trim()
    $autosar_id=$check.id
    #check if page already exists
    $test_id=("autosar_cpp14_$autosar_id").tolower()
    if((Test-Path $savepath\$test_id.xml) -or (Test-Path $savepath\deferred\$test_id.xml)) {write-host File already exists; continue}
    
    $autosar_title="AUTOSAR C++14 Rule $autosar_id"


    $autosar_description=$check.description
    #load template 'OTHER' ref file
    $autosar_xml= ( Select-Xml -Path $template\Reference_page-Other.xml -XPath / ).Node;

    $autosar_xml.refentry.role="runtimecheck"

    $uuid=(New-Guid).guid
    $uuid="mw_"+$uuid
    $autosar_xml.refentry.id="$uuid"

    $autosar_xml.refentry.info.releaseinfo.introduced="R2021b"

    $refsynopsisdiv=$autosar_xml.SelectSingleNode("//ns:refsynopsisdiv",$ns)
    $refsynopsisdiv.ParentNode.RemoveChild($refsynopsisdiv) | Out-Null
    
    #Description
    $refsect1_description=$autosar_xml.SelectSingleNode("//ns:refsect1",$ns)
    $refsect1_description.title="Description"
    $refsect1_description.SetAttribute('role', 'description')
    
    #Rule definition
    $refsect2_definition = titled_elem 'refsect2' 'Rule Definition' $autosar_xml

    $emphasis_definition=new_elem 'emphasis' $autosar_xml
    $emphasis_definition.innertext=$autosar_description

    $para_definition=new_elem 'para' $autosar_xml
    $para_definition.appendchild($emphasis_definition) | out-null
    $refsect2_definition.appendchild($para_definition) | out-null
    $refsect1_description.appendchild($refsect2_definition) | Out-Null
    
    
    #Rationale
    $refsect2_rationale=titled_elem 'refsect2' "Rationale" $autosar_xml
    $refsect1_description.AppendChild($refsect2_rationale) | Out-Null


    #Polyspace Implementation
    $refsect2_implementation=new_elem 'refsect2' $autosar_xml
    $implementation_title=new_elem 'title' $autosar_xml

    $product_xinclude=new_elem 'xi:include' $autosar_xml
    $product_xinclude.href="urn:mathworks:pn:tm_polyspace.xml"
    $product_xinclude.fallback."#comment"="fallback for tm_polyspace"

    $implementation_title.appendchild($product_xinclude) | out-null
    $implementation_title.AppendChild($autosar_xml.CreateTextNode(" Implementation")) | out-null

    $refsect2_implementation.AppendChild($implementation_title) |out-null

    $refsect1_description.AppendChild($refsect2_implementation) | Out-Null

    #Example
    $refsect1_example=titled_elem 'refsect1' "Examples" $autosar_xml
    $refsect1_example.setattribute('role', 'examples')

    $refsect2_example=titled_elem 'refsect2' "Example title" $autosar_xml
    $refsect2_example.appendchild($autosar_xml.CreateElement('programlisting', "http://docbook.org/ns/docbook")) | out-null
    $refsect1_example.AppendChild($refsect2_example) | Out-Null


    #Related links
    $refsgroup=$autosar_xml.SelectSingleNode("//ns:refsgroup", $ns)
    $analysisopt=new_elem 'analysisopt' $autosar_xml
    $analysisopt.href="bugfinder_ref#mw_8eb71501-57c6-4723-898c-0f43bb561164"
    $analysisopt.setattribute("shareproduct", "bugfinder")
    $analysisopt.InnerText="Check AUTOSAR C++ 14 (-autosar-cpp14)"
    $refsgroup.appendchild($analysisopt) | out-null

    $relatedlinks=$autosar_xml.SelectSingleNode("//ns:relatedlinks",$ns)
    $concepts=$autosar_xml.SelectSingleNode("//ns:conceptsgroup",$ns)
    
    if($concepts.innerxml.length -eq 0){
        $concepts=new_elem 'conceptsgroup' $autosar_xml
        #Concepts group has to be inserted before External website. Who knows why?
        $relatedlinks.Insertbefore($concepts,$relatedlinks.LastChild.PreviousSibling)
    }

    $bf_link=new_elem 'link' $autosar_xml
    $bf_link.Attributes.Append($autosar_xml.CreateAttribute('xlink','role',"http://www.w3.org/1999/xlink")) | Out-Null 
    $bf_link.role="http://docbook.org/xlink/role/olink"
    $bf_link.setattribute('shareproduct', 'bugfinder')
    $bf_link.href="bugfinder_ug#mw_08f82b7a-bcbd-468d-82b5-c9c68b7ae54d"

    #doc center links
    $desktop_link=new_elem 'runtimecheck' $autosar_xml
    $link_path=$autosar_xml.refentry.id
    $link_path="bugfinder_ref#"+$link_path
    $desktop_link.href=$link_path
    $desktop_link.innertext=$autosar_title

    $concepts.AppendChild($desktop_link) | out-null


    # $access_link=new_elem 'runtimecheck' $autosar_xml
    # $link_path=$autosar_xml.refentry.id
    # $link_path="polyspace_bug_finder_access_ref#"+$link_path
    # $access_link.href=$link_path
    # $access_link.innertext=$autosar_title

    # $concepts.AppendChild($access_link) | out-null
    #$conceptsgroup=new_elem 'conceptsgroup' $autosar_xml
    $concepts.appendchild($bf_link) |out-null
    #$concepts.appendchild($cp_link) |out-null
    #$relatedlinks.AppendChild($conceptsgroup) | Out-Null

    #$refsgroup=$autosar_xml.SelectSingleNode("//ns:refsgroup",$ns)
    #$link=new_elem 'link' $autosar_xml

    #delete extraneous xml:ids
    $with_IDs=$autosar_xml.SelectNodes("//*[@xml:id='mw_`${uuid}']", $ns)
    if($with_IDs.id){
        foreach($with_ID in $with_IDs){
            $with_ID.RemoveAttribute("xml:id") | Out-Null
    
        }
    }

    #Page title
    $refname=$autosar_xml.SelectSingleNode("//ns:refname",$ns)
    $refname.InnerText="$autosar_title"

    $refpurpose=$autosar_xml.SelectSingleNode("//ns:refpurpose",$ns)
    $refpurpose.InnerText="$autosar_description"

     
     #Check Information
        $member=new_elem 'member' $autosar_xml
        $emphasis=new_elem 'emphasis' $autosar_xml
        $emphasis.SetAttribute('role','bold')
        $emphasis.InnerText='Group:'
        $member.AppendChild($emphasis) |Out-Null
        $member.AppendChild($autosar_xml.CreateTextNode(" $autosar_family")) | Out-Null
        $simplelist=new_elem 'simplelist' $autosar_xml
        $simplelist.Appendchild($member) |Out-Null

        $cat=$check.category
        $cat=$cat.substring(0,1).toupper()+$cat.substring(1).tolower()
        $auto=$check.static_analysis
        $auto=$auto.substring(0,1).toupper()+$auto.substring(1).tolower()
    
        $cat_member=new_elem 'member' $autosar_xml
        $emphasis=new_elem 'emphasis' $autosar_xml
        $emphasis.SetAttribute('role','bold')
        $emphasis.InnerText='Category:'
        $cat_member.AppendChild($emphasis) |Out-Null
        $cat_member.AppendChild($autosar_xml.CreateTextNode(" $cat, $auto")) | Out-Null
        $simplelist.AppendChild($cat_member) | out-null

        $last_ref=titled_elem 'refsect1' "Check Information" $autosar_xml
        $last_ref.setattribute('role', 'checkinformation')
        $last_ref.appendchild($simplelist) | Out-Null

        $relatedlinks.ParentNode.InsertBefore($last_ref,$relatedlinks)


        $last_ref.parentnode.insertbefore($refsect1_example, $last_ref) | out-null



        #Troubleshooting
        $troubleshooting= new_elem "xi:include" $autosar_xml #.SelectSingleNode("//xi:include[contains(@href,'troubleshooting')]",$ns)
        $troubleshooting.href="../misra_cpp_2008/shared/coding_rules_troubleshooting.xml"
        $troubleshooting.fallback."#comment"="fallback for ../misra_cpp_2008/shared/coding_rules_troubleshooting.xml"

        $refsect1_description.AppendChild($troubleshooting) | out-null

        $autosar_id=$autosar_id.tolower()
        $autosar_id="autosar_cpp14_$autosar_id"

        #anchor
        $anchor=new_elem 'anchor' $autosar_xml
        $anchor_id=$autosar_id.tolower().replace("-","_")
        $anchor.SetAttribute("xml:id", $anchor_id)
        $autosar_xml.refentry.info.AppendChild($anchor) | Out-Null

        save_noBOM $savepath\$autosar_id.xml $autosar_xml
        p4 add -d -c default $savepath\$autosar_id.xml



}
Set-Location $here
