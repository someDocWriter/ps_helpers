<# Go into CWE catalog, grab names of checkers. For each checker name, go to ref file,
verify that there is an CWE section, grab all the CWE ids in that section. Make a list of all
CWE ids mapped to that particular checker in the catalog. Compare the two lists. 
Write a message if there are discrepancies #>

."H:\xml_script\include\start.ps1"

$BR_cluster=Read-host -prompt "`nSpecify the cluster that you want to load the catalogs from "

# Load catalogs

$catalogs_root="\\mathworks\devel\jobarchive\$BR_cluster\latest_pass\matlab\polyspace\src\shared\definitions\catalogs"
[xml]$cwe_book = Get-Content $catalogs_root\cwe_catalog.xml
[xml]$check_ui_names=get-content "//mathworks/devel/jobarchive/$BR_cluster/latest_pass/matlab/resources/polyspace/en/gui/checks.xml".replace("/","\")

#create hash that maps checker ui name to cwe IDs
$checkersHash=@{}
$cwe_ids=$cwe_book.SelectNodes("//check[.//mapping]")


#create hash that maps checker file path to checker gui name


$files=Get-ChildItem -path $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\checks\bugfinder\*.xml 
foreach($file in $files){

    $shortname=($file.name -replace "check_", "" -replace ".xml","").trim()
    $text=getText $check_ui_names.SelectSingleNode("//entry[@key='$shortname']")
    $checkersHash["$text"]=@{"path" = $file.fullname}
    $checkersHash.$text["isEdited"] = 0
    $checkersHash.$text["mappedCWE"] = @{}

}
foreach($cwe_id in $cwe_ids){
    $id=$cwe_id.id
    foreach($mapping in $cwe_id.mapping){
        $shortname=$mapping.ids.tolower().trim()
        $entry=$check_ui_names.SelectSingleNode("//entry[@key='$shortname']")
        $text=getText $entry
        $checkersHash.$text.mappedCWE["$id"]=1

    }
}


#load CWE table from  shareddoc\polyspace\ug\configuration\shared\ch_configure_bug_finder_defect_checkers.xml
$cwe_obj=get_xml "$sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ug\configuration\shared\ch_configure_bug_finder_defect_checkers.xml"
$cwe_doc=$cwe_obj.xml
$cwe_doc_table=$cwe_doc.SelectSingleNode("//ns:section[@xml:id='bvk014h']//ns:tbody", $ns)
$rows=$cwe_doc_table.selectnodes(".//ns:row", $ns)

#Do a quick check to see if number of rows in table -2 (658 and 659) is equal to number of mapped rules in catalog.
#Do quick check that mapped rules are all present in table (could have same number but one rule was replaced by another one in CWE standard)
#If not, exit
#TODO: Extend script to remove extra row or add missing row depending on condition

if(($rows.count - 2) -ne $cwe_ids.count){
    if(($rows.count -2) -gt $cwe_ids.count){
        write-host "Table has more rows than catalog"
        exit
    }
    elseif (($rows.count -2) -le $cwe_ids.count){
        foreach($id in ($cwe_ids.id -replace "CWE-", "")){
            if($rows.entry.link.innertext -notcontains $id){
                write-host "Rule CWE-$id is missing from the table"
                exit
            }

        }
    }
   
}



#iterate through rows of table and check that listed runtimechecks match catalog mapping
$checkout=0
foreach($row in $rows){

    $id=$row.entry[0].link.innertext.trim()
    if($id -eq 658 -or $id-eq 659){continue}
    $id="CWE-"+$id
    $catalogEntry=$cwe_book.SelectSingleNode("//check[@id='$id']")
    #check title of CWE rule
    $catalogtitle=getText $catalogEntry.summary
    if((getText $row.entry[1]) -ne $catalogtitle){
        $row.entry[1]="$catalogtitle"
    }
  
    $tableMap=getText ($row.selectnodes(".//ns:runtimecheck", $ns))

    $catalogMap=@()
    foreach($mapping in $catalogEntry.mapping){
        $shortname=$mapping.ids.tolower().trim()
        $catalogMap+=getText ($check_ui_names.SelectSingleNode("//entry[@key='$shortname']"))
    }
    $editTableEntry=1
    if($catalogMap.count -eq $tableMap.count){
        foreach($text in $catalogMap){
            if($tableMap.indexOf($text) -eq -1){
                
                $editTableEntry++
                break
            }
            else{
                $editTableEntry=0
            }
        }
    }



    
    if($editTableEntry){
        #write-host Editing row $id
        if($checkout -eq 0){
            p4 edit "$sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ug\configuration\shared\ch_configure_bug_finder_defect_checkers.xml"
            $checkout++
        }

        $newEntry= new_elem "entry" $cwe_doc
        
        foreach($longName in $catalogMap | Sort-Object ){

            $checker_obj=get_xml $checkersHash.$longname.path
            $checker_xml=$checker_obj.xml
            #Generate new set of <para><runtimecheck/></para> elements for table row based on catalog mapping
            $xmlID=$checker_xml.refentry.id
            $para=new_elem "para" $cwe_doc
            $runtimecheck=new_elem "runtimecheck" $cwe_doc

            $runtimecheck.href="bugfinder_ref#"+"$xmlID"
            $runtimecheck.innertext=$longName
            $para.appendchild($runtimecheck) | Out-Null
            $newEntry.appendchild($para) | out-null

            
            
            #Since checker file is checked out, might as well fix it now
            # Once that's done, set hash table entry to 0 to avoid duplicating the edits
            if($checkersHash.$longName.isEdited){ continue}

            $simplelist=$checker_xml.SelectSingleNode("//ns:refsect1[.//ns:title[contains(., 'Information')]]", $ns).simplelist

            $cweMember=$simplelist.SelectSingleNode(".//ns:member[contains(.,'CWE')]", $ns)
            
            $cweMapping=($checkersHash.$longname.mappedCWE.keys | Sort-Object).replace("CWE-","")
            $refPageCWELinks=($cweMember.link.innertext) | Sort-Object
           #if(-not($refPageCWELinks.count)){$refPageCWELinks=""} #Try to fix case where this is null?
          <# if($cweMapping.count -and ($refPageCWELinks.count -eq 0)){
                Write-Host $longName missing CWE section
                $cweMember=new_elem 'member' $checker_xml

           }#>
         
            if($refPageCWELinks.count -ne 0 -and -not((Compare-Object $cweMapping $refPageCWELinks).count)){ 
                $checkersHash.$longname.isEdited=1
                continue}

                #Write-Host Editing $longName
           
            p4 edit $checkersHash.$longName.path |out-null
                
            $newMember=new_elem 'member' $checker_xml
            $emphasis=new_elem 'emphasis' $checker_xml
            

            $emphasis.attributes.append($checker_xml.CreateAttribute('role')) | out-null
            $emphasis.role='bold'
            $emphasis.innertext="CWE ID:"
            
            $newMember.appendchild($emphasis) | out-null
            $newMember.appendchild($checker_xml.CreateTextNode(" ")) | out-null


            #generate and append new links
            $cweIDsMappedToCheckers=$checkersHash.$longname.mappedCWE.keys  | Sort-Object  
            foreach($idl in $cweIDsMappedToCheckers){
                $id=$idl.replace("CWE-","").trim()
                $cweLink="https://cwe.mitre.org/data/definitions/"+"$id"+".html"
                $newLink=$checker_xml.CreateElement('link',"http://docbook.org/ns/docbook" ) # Don't use new_elem function because it's sets xlink:role attribute which we don't want for external links
                $newLink.Attributes.Append($checker_xml.CreateAttribute('xlink','href',"http://www.w3.org/1999/xlink")) | Out-Null
                $newLink.innertext="$id"
                $newLink.href=$cweLink
                $newMember.appendchild($newLink) | Out-Null
                if($idl.count -ne 1 -and $idl -ne $cweIDsMappedToCheckers[$cweIDsMappedToCheckers.count-1]){
                    $idl
                    $cweIDsMappedToCheckers[$cweIDsMappedToCheckers.count-1]

                    $newMember.appendchild($checker_xml.CreateTextNode(", ")) | out-null
                }
            }
            if($cweMember.outerxml.length){
                $cweMember.parentnode.removechild($cweMember) | out-null
            }
            $simplelist.appendchild($newMember) | out-null
            if(-not($checkersHash.$longName.isEdited)){
                save_noBOM $checkersHash.$longname.path $checker_xml
                $checkersHash.$longName.isEdited=1

            }


            
        }
        #delete exising entry and append new one
        $row.entry[2].parentnode.removechild($row.entry[2]) | Out-Null
        $row.appendchild($newEntry) | Out-Null
    }

}
if($checkout){
   save_noBom "$sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ug\configuration\shared\ch_configure_bug_finder_defect_checkers.xml" $cwe_doc
}
set-location $here






# Get list of checkers nodes from catalog
<# $checkers_node = $cwe_book.SelectNodes("//mapping[@reference='defects']")

$checker_names = $checkers_node.ids.split(" ")
$checker_names = $checker_names.tolower() | Select-Object -Unique

$total = $checker_names.count 

$missing_page = @()
$missing_section = @()
$added_cwe = @()

foreach ($j in $checker_names) {

    $current=$checker_names.IndexOf($j)+1
    
    Write-host "`rChecking $current of $total`: " -NoNewline
        
    $j = $j.tolower().trim()
    $path="$sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\check_$j.xml"
    if (Test-Path $path) {
        #test if file path is correct
            
        $file = get_xml $path
        $cwe_text = $file.SelectSingleNode("//ns:member//ns:emphasis[text()='CWE ID:']", $ns).parentnode

        if (-not($cwe_text)) {
                
            $missing_section += "check_$j.xml"
            #Write-Host CWE section missing for $j 
            continue

        }
           
        $cwe_ids = @()
           
        $cwe_ids += $cwe_text.link.innertext
        $cwe_catalog_ids = @()
        $count = 0
        foreach ($k in $checkers_node.ids) {
            foreach ($l in $k.split(" ")) {
                if ($l -eq $j) {
                    $cwe_catalog_ids += $checkers_node[$count].ParentNode.id.remove(0, 4)

                }
            }               
            $count++
        }
            
    }

    else { $missing_page += "check_$j.xml"<# Write-Host ref page for $j is missing!; continue }
    #$j
    $discrepancy = (Compare-Object $cwe_ids $cwe_catalog_ids).inputObject
    if ($discrepancy) { 
        Set-Location $sandbox
        p4 edit $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\check_$j.xml

        $cwe_replace = $file.CreateElement('member', "http://docbook.org/ns/docbook")
        $emphasis = $file.Createelement('emphasis', "http://docbook.org/ns/docbook")
        $emphasis.Attributes.Append($file.CreateAttribute('role')) | Out-Null
        $emphasis.role = 'bold'
        $emphasis.innertext = 'CWE ID:'
        $cwe_replace.AppendChild($emphasis) | Out-Null
                
        for ($count = 0; $count -lt $cwe_catalog_ids.count; $count++) {

            $link_cwe = $file.CreateElement('link', "http://docbook.org/ns/docbook" );
            $link_cwe.attributes.append($file.CreateAttribute('xlink', 'href', "http://www.w3.org/1999/xlink")) | Out-Null
            $cwe_replace.AppendChild($link_cwe) | Out-Null
            if ($count -eq 0) {
                $cwe_replace.link.href = "https://cwe.mitre.org/data/definitions/" + $cwe_catalog_ids[$count] + ".html";
                $cwe_replace.link.innertext = $cwe_catalog_ids[$count];
                $cwe_replace.InsertBefore($file.CreateTextNode(" "), $link_cwe) | Out-Null
                $added_cwe_rule = $cwe_catalog_ids[$count];
                $added_cwe += "link to CWE $added_cwe_rule added to check_$j.xml"
            }
            else {
                $cwe_replace.link[$count].href = "https://cwe.mitre.org/data/definitions/" + $cwe_catalog_ids[$count] + ".html";
                $cwe_replace.link[$count].innertext = $cwe_catalog_ids[$count];
                $cwe_replace.Insertbefore($($file.CreateTextNode(", ")), $cwe_replace.link[-1]) | Out-Null
                $added_cwe_rule = $cwe_catalog_ids[$count];
                $added_cwe += "link to CWE $added_cwe_rule added to check_$j.xml"
                
            }    
                
        } 

        $cwe_text.parentnode.InsertAfter($cwe_replace, $cwe_text) | Out-Null
        $cwe_text.ParentNode.RemoveChild($cwe_text) | Out-Null

        $utf8WithoutBom = New-Object System.Text.UTF8Encoding($false)
        $saveParam = New-Object System.IO.StreamWriter("$sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\check_$j.xml", $false, $utf8WithoutBom)

        $file.Save($saveParam)

        $saveParam.Close()             
        $added_cwe += " "
    }
               
}
    
if ($missing_page) {
    Write-Host `n `################`n
    Write-Host "THESE PAGES ARE MISSING:`n"
    $missing_page
}

if ($missing_section) {
    Write-Host `n`################`n
    Write-Host "THESE PAGES DO NOT HAVE A CWE SECTION:`n"  
    $missing_section
}

if ($added_cwe) {
    Write-Host `n`################`n
    Write-Host "HERE IS WHAT WAS ADDED:`n"
    $added_cwe 
} #>
  
