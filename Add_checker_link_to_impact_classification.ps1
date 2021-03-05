<# Update classification by impact section.
Go through all checker ref files, and grab:
GUI name, href, group, impact.
In shareddoc/polyspace/ug/review/ch_manage_results.xml, select section titled '$impact impact defect'
then select subsection title $goup
Check checker is listed in subsection by checking for href, if it doesnt' exist,
create lisitem/para/runtimecheck element, create and populate attributes of runtimecheck
append listitem to subsection, sorting gui names alphabetically.

#>


."\\mathworks\home\nbenatma\xml_script\include\start.ps1"

$here=Get-Location

Set-Location $sandbox
$impact_file =get_xml $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ug\review\ch_manage_results.xml 
$checkout=0

$impact_file_access = get_xml $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ug\review\Access\ch_manage_access_results.xml
$checkout_access=0

$files=(Get-ChildItem $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\checks\bugfinder\*.xml)


$added=@()
$errors=@()

#$total=$files.count
#$count=1

foreach ($file in $files.name){
   # $count=progress_bar $count $total

    [xml]$file_xml=get-content $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\checks\bugfinder\$file

    $checker_href='bugfinder_ref#'+$file_xml.refentry.id
    $checker_href_access ='polyspace_bug_finder_access_ref#'+$file_xml.refentry.id
    $checker_longname=$file_xml.refentry.refnamediv.refname
    if($checker_longname.innerxml) {$checker_longname=$checker_longname.innertext}
    $checker_info=$file_xml.SelectNodes("//ns:member", $ns)
    $checker_impact=$checker_info[4].'#text'.trim() 
    #$checker_longname
    $checker_group=$checker_info[0].'#text'.trim()
        
    $TextInfo = (Get-Culture).TextInfo
    $checker_group=$TextInfo.ToTitleCase($checker_group) #make first letter of all words uppercase

    $section=$impact_file.SelectNodes("//ns:section[./ns:title[contains(.,'$checker_impact')]]/ns:section[./ns:title[contains(.,'$checker_group')]]//ns:itemizedlist", $ns)
    #$runtimechecks=$impact_file.SelectNodes("//ns:section[./ns:title[contains(.,'$checker_impact')]]/ns:section[./ns:title[contains(.,'$checker_group')]]//ns:runtimecheck", $ns)
    $runtimechecks=$section.SelectNodes(".//ns:runtimecheck",$ns)

    if($section.haschildnodes){
        

        if($runtimechecks.href -notcontains $checker_href){
            if(-not($checkout)){
                
                p4 edit "$sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ug\review\ch_manage_results.xml"
                $checkout+=1
            }
                


            $listitem=new_elem 'listitem' $impact_file # $impact_file.CreateElement('listitem', "http://docbook.org/ns/docbook");
            $para=new_elem 'para' $impact_file # $impact_file.CreateElement('para', "http://docbook.org/ns/docbook");
            $runtimecheck=new_elem 'runtimecheck' $impact_file


            $runtimecheck.role="http://docbook.org/xlink/role/olink";
            $runtimecheck.href=$checker_href;
            $runtimecheck.innertext="$checker_longname";

            $para.AppendChild($runtimecheck) | Out-Null
            $para.appendchild($impact_file.createcomment("###CHECK THIS!!###")) | Out-Null
            $listitem.Appendchild($para) | Out-Null
        

            $index=list_sort $runtimechecks.innertext $checker_longname
            #$index
            if ($index -eq 0) { $section.insertbefore($listitem, $section.firstchild) | Out-Null}
            else{$section.insertbefore($listitem, $section.listitem[$index])| Out-Null}

            $added+="Bug Finder $checker_impact impact defect/$checker_group`nAdded: $checker_longname `n"
             
        }
    }

    else{   
        
        $errors+="Error: Bug Finder $checker_impact impact defects has no $checker_group section"
        $errors+="Error: $checker_longname not added `n"
    }
    
    $section_access=$impact_file_access.SelectNodes("//ns:section[./ns:title[contains(.,'$checker_impact')]]/ns:section[./ns:title[contains(.,'$checker_group')]]//ns:itemizedlist", $ns)
    #$runtimechecks=$impact_file.SelectNodes("//ns:section[./ns:title[contains(.,'$checker_impact')]]/ns:section[./ns:title[contains(.,'$checker_group')]]//ns:runtimecheck", $ns)
    $runtimechecks_access=$section_access.SelectNodes(".//ns:runtimecheck",$ns)

    if($section_access.haschildnodes){
        

        if($runtimechecks_access.href -notcontains $checker_href_access){
            if(-not($checkout_access)){
                
                p4 edit "$sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ug\review\Access\ch_manage_access_results.xml"
                $checkout_access+=1
            }
                


            $listitem=new_elem 'listitem' $impact_file_access # $impact_file.CreateElement('listitem', "http://docbook.org/ns/docbook");
            $para=new_elem 'para' $impact_file_access # $impact_file.CreateElement('para', "http://docbook.org/ns/docbook");
            $runtimecheck=new_elem 'runtimecheck' $impact_file_access


            $runtimecheck.role="http://docbook.org/xlink/role/olink";
            $runtimecheck.href=$checker_href_access;
            $runtimecheck.innertext="$checker_longname";

            $para.AppendChild($runtimecheck) | Out-Null
            $para.appendchild($impact_file_access.createcomment("###CHECK THIS!!###")) | Out-Null
            $listitem.Appendchild($para) | Out-Null
        

            $index=list_sort $runtimechecks_access.innertext $checker_longname
            #$index
            if ($index -eq 0) { $section_access.insertbefore($listitem, $section_access.firstchild) | Out-Null}
            else{$section_access.insertbefore($listitem, $section_access.listitem[$index])| Out-Null}

            $added+="Access $checker_impact impact defect/$checker_group`nAdded: $checker_longname `n"
             
        }
    }

    else{   
        
        $errors+="Error: Access $checker_impact impact defects has no $checker_group section"
        $errors+="Error: Access $checker_longname not added `n"
    }



}
Set-Location $here


# This was used to replace all existing <link> tags with <runtimecheck> tags
<#


$high=$impact_file.SelectNodes("//ns:section[@xml:id='bux4xpy']//ns:link",$ns)

foreach ($link in $high){

    $replacement=$impact_file.CreateElement('runtimecheck', "http://docbook.org/ns/docbook")
    $replacement.Attributes.Append($impact_file.CreateAttribute('xlink','href',"http://www.w3.org/1999/xlink"))
    $replacement.Attributes.Append($impact_file.CreateAttribute('xlink','role',"http://www.w3.org/1999/xlink"))

    $replacement.href=$link.href
    $replacement.role=$link.role[0]
    $replacement.innertext=$link.role[1]

    $link.ParentNode.InsertBefore($replacement, $link)
    $link.ParentNode.RemoveChild($link)

}

$medium=$impact_file.SelectNodes("//ns:section[@xml:id='bux4xp7-1']//ns:link",$ns)

foreach ($link in $medium){

    $replacement=$impact_file.CreateElement('runtimecheck', "http://docbook.org/ns/docbook")
    $replacement.Attributes.Append($impact_file.CreateAttribute('xlink','href',"http://www.w3.org/1999/xlink"))
    $replacement.Attributes.Append($impact_file.CreateAttribute('xlink','role',"http://www.w3.org/1999/xlink"))

    $replacement.href=$link.href
    $replacement.role=$link.role[0]
    $replacement.innertext=$link.role[1]

    $link.ParentNode.InsertBefore($replacement, $link)
    $link.ParentNode.RemoveChild($link)

}

$low=$impact_file.SelectNodes("//ns:section[@xml:id='bux4xp7-1_1']//ns:link",$ns)

foreach ($link in $low){

    $replacement=$impact_file.CreateElement('runtimecheck', "http://docbook.org/ns/docbook")
    $replacement.Attributes.Append($impact_file.CreateAttribute('xlink','href',"http://www.w3.org/1999/xlink"))
    $replacement.Attributes.Append($impact_file.CreateAttribute('xlink','role',"http://www.w3.org/1999/xlink"))

    $replacement.href=$link.href
    $replacement.role=$link.role[0]
    $replacement.innertext=$link.role[1]

    $link.ParentNode.InsertBefore($replacement, $link)
    $link.ParentNode.RemoveChild($link)

} 
#>

if($checkout){
    save_noBOM $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ug\review\ch_manage_results.xml $impact_file

}

if($checkout_access){
    save_noBOM $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ug\review\Access\ch_manage_access_results.xml $impact_file_access

}

if($added){
    Write-Host `############`n
    Write-Host Here is what was added:`n
    $added | Sort-Object
}
else{write-host No changes!}

if($errors){
    Write-Host `############`n
    Write-Host There were these errors:`n
    $errors
}
else{ Write-Host No errors!}
