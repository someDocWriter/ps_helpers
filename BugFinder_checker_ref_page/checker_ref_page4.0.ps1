<# This powershell script automates the process of populating the *Result Information* section of a Polyspace checker ref page.
The user enters the name of a checker, an XML file is created with the name 'check_checker.xml' using 'Reference_page-Polyspace-check.xml'
as a template. Polyspace catalogs are then parsed to extract information relevant to the checker, which is then entered in the newly created
file.   #>

."H:\xml_script\include\start.ps1"



# Path for checker ref page template
Set-Variable template \\mathworks\devel\jobarchive\Bdoctooling\latest_pass\matlab\doc\tools\Oxygen\frameworks\tmwbook.framework\templates\tmwbook\;
#Path to Polyspace gui catalogs
Set-Variable gui_catalogs \\mathworks\devel\jobarchive\Bpolyspace_core\latest_pass\matlab\resources\polyspace\en\gui;
# Path for Polyspace catalogs
Set-Variable catalogs \\mathworks\devel\jobarchive\Bpolyspace_core\latest_pass\matlab\polyspace\src\shared\definitions\catalogs\;
# Path where you want to save your generated xml
Set-Variable savepath $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\checks\bugfinder
# # Path where you want to save your xinclude
# Set-Variable xinclude_path $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\internal
# # Path to list of CERT rules URL:
# Set-Variable CERT_rule_url \\mathworks\Public\Nadjib_Benatmane\scripts\BugFinder_checker\CERT_rules_url.txt
# # Path to list of CERT recommendationss URL:
# Set-Variable CERT_recommendation_url \\mathworks\Public\Nadjib_Benatmane\scripts\BugFinder_checker\CERT_recommendations_url.txt
# # Path to list of CERT rules URL:
# Set-Variable CERT_CPP_rule_url \\mathworks\Public\Nadjib_Benatmane\scripts\BugFinder_checker\CERT_CPP_rules_url.txt


#Create xml objects for different polyspace catalogs
[xml]$defect_book= Get-Content $catalogs\defects_catalog.xml;
#[xml]$iso_book=Get-Content $catalogs\iso-17961_catalog.xml;
#[xml]$cert_book=Get-Content $catalogs\cert_catalog.xml;
#[xml]$cert_cpp_book=Get-Content $catalogs\cert_cpp_catalog.xml;
[xml]$cwe_book=Get-Content $catalogs\cwe_catalog.xml;
[xml]$gui_book=Get-Content $gui_catalogs\checks.xml;

# Ask user for name of checker
$checker_name=Read-host -promt "Enter checker short name";
$checker_name=$checker_name.Trim().ToUpper();

#get checker element from catalog

$check = $defect_book.SelectSingleNode("//check[@id='$checker_name']")

#if checker not found in catalog, check spelling or quit program 
while($defect_book.SelectSingleNode("//check[@id='$checker_name']").id.Length -eq 0){
    $checker_name=Read-Host -prompt "Checker does not exist, check spelling or type 'quit' to exit"
    $checker_name=$checker_name.trim().ToUpper();
    if ($checker_name -eq "quit") {
    exit
    }
}

 $checker_name=$checker_name.tolower()     
# Create template and save it to specified path with name 'check_checkername.xml'if file doesn't already exist
if (-Not (Test-Path $savepath\check1_$checker_name.xml)){
    $checker_xml= ( Select-Xml -Path $template\Reference_page-Polyspace_Check.xml -XPath / ).Node;

    ###This does the same thing as generate ID in Oxygen
    $uuid=(New-Guid).guid
    $uuid="mw_"+$uuid
    $refentry=$checker_xml.SelectSingleNode("//ns:refentry", $ns)
    $refentry.id=$uuid

    #####clean up to remove existing xml:id="mw_${uuid}"####
    $with_IDs=$checker_xml.SelectNodes("//*[@xml:id='mw_`${uuid}']", $ns)
    if($with_IDs.id){
        foreach($with_ID in $with_IDs){
            $with_ID.RemoveAttribute("xml:id")
        
        }
    }
    $node=$checker_xml.SelectSingleNode("//ns:refsect1[@role='description']", $ns)

    $risk=new_elem 'refsect2' $checker_xml
    $risk_title= new_elem 'title' $checker_xml
    $risk_title.InnerText="Risk"
    $risk.AppendChild($risk_title) | Out-Null
    $node.Appendchild($risk) | Out-Null

    $fix=new_elem 'refsect2' $checker_xml
    $fix_title= new_elem 'title' $checker_xml
    $fix_title.InnerText="Fix"
    $fix.AppendChild($fix_title) | Out-Null
    $node.Appendchild($fix) | Out-Null
    
    $anchor=new_elem 'anchor' $checker_xml;
    $anchor.Attributes.Append($checker_xml.CreateAttribute("xml:id")) | Out-Null
    $anchor.id=$checker_name.tolower();
    $checker_xml.refentry.info.AppendChild($anchor) | Out-Null

    $fix_anchor=$anchor.clone()
    $fix_anchor.id=$fix_anchor.id+"_fix_section";
    $risk.appendchild($fix_anchor) | out-null
#convert examples section to xinclude
    # $examples=$checker_xml.selectsinglenode("//ns:refsect1[ns:title[text()='Examples']]", $ns)

    # [xml]$doc=New-Object System.Xml.XmlDocument
    # $declaration=$doc.CreateXmlDeclaration("1.0","UTF-8",$null)
    # $doc.AppendChild($declaration) | Out-Null
        
    
    # $refsect1=new_elem "refsect1" $doc

    # $refsect1.SetAttribute('xmlns:xi',$doc_center.DocumentElement.xi)
    # $refsect1.SetAttribute('xmlns:xlink',$doc_center.DocumentElement.xlink)
    # $refsect1.SetAttribute('xmlns:mw',$doc_center.DocumentElement.mw)
    # $refsect1.SetAttribute('version',$doc_center.DocumentElement.version)
    # $refsect1.SetAttribute('role','examples')

    # $refsect1.innerxml=$examples.innerxml
        
    # $doc.AppendChild($refsect1) | Out-Null
    
    # save_noBOM $xinclude_path\$checker_name.xml $doc

    # $xinclude=new_elem 'xi:include' $checker_xml
                
    # $xinclude.SetAttribute('xmlns:xi',$doc_center.DocumentElement.xi)
    # $xinclude_path="../../../shareddoc/polyspace/ref/internal/$checker_name.xml"
    # $xinclude.href=$xinclude_path

    # $fallback=new_elem 'xi:fallback' $checker_xml
    # $fallback.AppendChild($checker_xml.CreateComment("Fallback for $xinclude_path")) | Out-Null

    # $xinclude.AppendChild($fallback) | out-null

    # $examples.parentnode.InsertBefore($xinclude, $examples)
    # $examples.ParentNode.RemoveChild($examples)


    $del=$checker_xml.SelectSingleNode("//ns:refsect1[@role='checkdiagnosis']", $ns)
    $del.ParentNode.RemoveChild($del) | out-null
}
else {
    Write-Host "A file with the name check_$checker_name.xml already exist in $savepath. Move file or rename it, then try again"
    exit
};

if ([int](date +%m) -le 1) {
    $release='R'+(date +%Y)+'a' 
    }
Elseif (([int](date +%m) -gt 1) -and ([int](date +%m) -lt 8)){
    $release='R'+(date +%Y)+'b'
    }
Else {$release='R'+((date +%Y)-(-1))+'a'}

$checker_xml.refentry.info.releaseinfo.introduced=$release
$member=$checker_xml.SelectNodes("//ns:refsect1[@role='checkinformation']//ns:member",$ns);


##########################################
#Get checker gui name from catalog and 
#assign to corresponding fields in xml
##########################################
$checker_name=$checker_name.ToLower()

$gui_name=($gui_book.SelectSingleNode("//*[@key='$checker_name']")).'#text';

if ($gui_name.length -eq 0){
    Write-Host No GUI name found
    exit
    };
    

$checker_xml.refentry.refmeta.refentrytitle=$gui_name;
$checker_xml.refentry.refnamediv.refname=$gui_name;
$checker_xml.refentry.SelectSingleNode('//*[@role="description"]').para.emphasis.innerxml=$gui_name;

##########################################
#insert xml comment as reminder to generate
#an ID for the ref page and to rebuild targetdb
##########################################

$comment=$checker_xml.CreateComment("###`n ### Make sure to rebuild targetdb!")
$checker_xml.refentry.insertbefore($comment, $checker_xml.refentry.refnamediv) | Out-Null

##########################################
#insert checker group name in list
##########################################

#get checker element group from catalog
$group=$check.parentnode.name
#format checker group to remove underscores and capitalize first letter
$group=(Get-Culture).textinfo.ToTitleCase("$group".tolower());
$group=$group.replace("_", " ").replace("Defects", "");



$member[0].AppendChild($checker_xml.CreateTextNode($group)) |Out-Null

##########################################
# insert checker language
##########################################
# Template has "C | C++" by default
# If check language attribute DOES NOT have a pair of space separated values,
# change language in list to catalog value, otherwise leave as is
if ($check.language.split(" ").length -eq 1) {
        $member[1].'#text'=" "+[string]$check.language;
        };
##########################################
#insert default value for checker
##########################################

#If there is a check default_selection attribute in catalog, set default in list to 'On', otherwise set to 'Off'
if ($check.default_selection.length -gt 0){
    if(check.default_selection -eq "Hand-Code"){
        $member[2].AppendChild($checker_xml.CreateTextNode('On for handwritten code, off for generated code')) | Out-Null
    }
    else{
        $member[2].AppendChild($checker_xml.CreateTextNode('On')) | Out-Null
    }
	
	}
else {
	$member[2].AppendChild($checker_xml.CreateTextNode('Off')) | Out-Null
	};

##########################################
#put in command line syntax
##########################################
$command=new_elem 'literal' $checker_xml
$command.innertext=$checker_name.ToUpper()
$member[3].AppendChild($command) | Out-Null # .CreateElement('literal', "http://docbook.org/ns/docbook" ))
#$member[3].literal.innertext=

##########################################
#put in impact level
##########################################
$membercopy=new_elem 'member' $checker_xml

$impact_link_bf=new_elem 'link' $checker_xml #.CreateElement('link',"http://docbook.org/ns/docbook")
$impact_link_bf.Attributes.Append($checker_xml.CreateAttribute('xlink','role',"http://www.w3.org/1999/xlink")) | Out-Null 
$impact_link_bf.Attributes.Append($checker_xml.CreateAttribute('shareproduct')) | Out-Null 
$impact_link_bf.role="http://docbook.org/xlink/role/olink";
$impact_link_bf.shareproduct="bugfinder";  
$impact_link_bf.innertext="Impact:"
$impact_link_bf.href="bugfinder_ug#buv35mh";

$impact_link_bf_access=new_elem 'link' $checker_xml #.CreateElement('link',"http://docbook.org/ns/docbook")
$impact_link_bf_access.Attributes.Append($checker_xml.CreateAttribute('xlink','role',"http://www.w3.org/1999/xlink")) | Out-Null 
$impact_link_bf_access.Attributes.Append($checker_xml.CreateAttribute('shareproduct')) | Out-Null 
$impact_link_bf_access.role="http://docbook.org/xlink/role/olink";
$impact_link_bf_access.shareproduct="polyspace_bug_finder_access";  
$impact_link_bf_access.innertext="Impact:"
$impact_link_bf_access.href="polyspace_bug_finder_access_ug#mw_1ea8794c-10dc-4bdb-99b2-9f7e27171812";

$emphasis=new_elem 'emphasis' $checker_xml
$emphasis.Attributes.Append($checker_xml.CreateAttribute('role')) | Out-Null
$emphasis.role='bold'
$emphasis.appendchild($impact_link_bf) | Out-Null
$emphasis.appendchild($impact_link_bf_access) | Out-Null

$membercopy.AppendChild($emphasis) | Out-Null

$impact=$check.impact
$membercopy.AppendChild($checker_xml.CreateTextNode(" $impact")) | Out-Null
$member.parentnode.appendchild($membercopy) | Out-Null

##########################################
#all sections below may or may not exist##
##########################################

$checker_name=$checker_name.ToUpper()

##########################################
#put in CWE ID section if there are 
#corresponding CWE rules
##########################################

$mapped_cwe=$cwe_book.selectnodes("//mapping[contains(@ids, '$checker_name')]").parentnode
if ($mapped_cwe.id.count -ne 0){

    $membercopy=new_elem 'member' $checker_xml
    $emphasis=new_elem 'emphasis' $checker_xml
    $emphasis.Attributes.Append($checker_xml.CreateAttribute('role')) | Out-Null
    $emphasis.role='bold'
    $emphasis.InnerText="CWE ID:"
    $membercopy.AppendChild($emphasis) | Out-Null
    $membercopy.AppendChild($checker_xml.CreateTextNode(" ")) | Out-Null
       
    foreach($mapped_cwe_checks in $mapped_cwe){
    
        foreach($mapped_cwe_check in $mapped_cwe_checks.mapping.ids.split().trim()){
        
            if($mapped_cwe_check -eq $checker_name){
            
                $link_cwe=new_elem 'link' $checker_xml
                $cwe_rule=$mapped_cwe_checks.id.substring(4);
                $link_cwe.href="https://cwe.mitre.org/data/definitions/"+$cwe_rule+".html";
                $link_cwe.innertext="$cwe_rule";
                
                $membercopy.AppendChild($link_cwe) | Out-Null
                if(($mapped_cwe.id.IndexOf($mapped_cwe_checks.id)) -ne ($mapped_cwe.id.count-1)){
                
                    $membercopy.AppendChild($checker_xml.CreateTextNode(", ")) | Out-Null
                }
            }
        
        }
    
    }
    
    $member.parentnode.appendchild($membercopy) | Out-Null
    
    }

##########################################
# insert link to -checkers option conditionalized
# for bugfinder
##########################################

$refsgroup=$checker_xml.SelectSingleNode("//ns:refsgroup", $ns);
$analysisopt=new_elem 'analysisopt' $checker_xml
$analysisopt.attributes.append($checker_xml.createattribute('shareproduct')) | Out-Null
$analysisopt.shareproduct='bugfinder';
$analysisopt.href='bugfinder_ref#bt1ipbm-1';
$analysisopt.innertext="Find defects (-checkers)"

$refsgroup.AppendChild($analysisopt) | out-null
##########################################
# Insert links to the following topics at 
# the bottom of the page;
<# 
Interpret Polyspace Bug Finder Results
Address Polyspace Results Through Bug Fixes or Comments
#>
##########################################


$link_ids_bf=@("bugfinder_ug#mw_020368fa-ea24-44c9-8b5d-77d3f5054446", "bugfinder_ug#mw_d4959023-d25e-430d-ac42-205965896719")
$link_ids_bf_access=@("polyspace_bug_finder_access_ug#mw_09d680ac-a9e6-44fd-9f4a-ae36e6c0fa21", "polyspace_bug_finder_access_ug#mw_b47a0325-1f35-40ab-ae10-ed6713572ce2")

$conceptsgroup=$checker_xml.SelectSingleNode("//ns:conceptsgroup", $ns)
if($conceptsgroup.name.Length -ne 0){
    
    foreach($link_id in $link_ids_bf){
        
        $perm_link=new_elem 'link' $checker_xml 
        $perm_link.Attributes.Append($checker_xml.CreateAttribute('xlink','role',"http://www.w3.org/1999/xlink")) | Out-Null 
        $perm_link.role="http://docbook.org/xlink/role/olink";
        $perm_link.Attributes.Append($checker_xml.createattribute('shareproduct')) | Out-Null
        $perm_link.shareproduct="bugfinder"  
        $perm_link.href="$link_id";

        $conceptsgroup.AppendChild($perm_link) | Out-Null
            
    }
    foreach($link_id in $link_ids_bf_access){
        
        $perm_link=new_elem 'link' $checker_xml 
        $perm_link.Attributes.Append($checker_xml.CreateAttribute('xlink','role',"http://www.w3.org/1999/xlink")) | Out-Null 
        $perm_link.role="http://docbook.org/xlink/role/olink";
        $perm_link.Attributes.Append($checker_xml.createattribute('shareproduct')) | Out-Null
        $perm_link.shareproduct="polyspace_bug_finder_access"  
        $perm_link.href="$link_id";

        $conceptsgroup.AppendChild($perm_link) | Out-Null
            
    }    

}

    

$checker_name=$checker_name.ToLower()
save_noBOM $savepath\check1_$checker_name.xml $checker_xml
p4 add $savepath\check1_$checker_name.xml

   <# $checker_name=$checker_name.ToLower()
    $utf8WithoutBom = New-Object System.Text.UTF8Encoding($false)
    $saveParam = New-Object System.IO.StreamWriter("$savepath\check_$checker_name.xml", $false, $utf8WithoutBom)
    $checker_xml.Save($saveParam)
    $saveParam.Close() #>


