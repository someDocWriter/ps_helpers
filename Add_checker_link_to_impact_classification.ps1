<# Update classification by impact section.
Go through all checker ref files, and grab:
GUI name, href, group, impact.
In shareddoc/polyspace/ug/review/ch_manage_results.xml, select section titled '$impact impact defect'
then select subsection title $goup
Check checker is listed in subsection by checking for href, if it doesnt' exist,
create lisitem/para/runtimecheck element, create and populate attributes of runtimecheck
append listitem to subsection, sorting gui names alphabetically.

#>


."C:\Users\nbenatma\Desktop\xml_scripts\include\start.ps1"

p4 edit $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ug\review\ch_manage_results.xml

$impact_file = ( Select-Xml -Path $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ug\review\ch_manage_results.xml -XPath / ).Node 
<#
function list_sort($list, $new_entry){
                                $sorted_list=@()
                            
                                foreach ($text in $list){$sorted_list+=$text}
                                $sorted_list+=$new_entry
                                $sorted_list= $sorted_list | sort { $_.substring(0) }
                                $index=$sorted_list.indexof($new_entry)
                                return $index
                             }#>

$files=(dir $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\*.xml)
Out-Null

$added=@()
$errors=@()

foreach ($file in $files.name){

    [xml]$file_xml=get-content $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\$file

    $checker_href='bugfinder_ref#'+$file_xml.refentry.id
    $checker_longname=$file_xml.refentry.refnamediv.refname
    $checker_info=$file_xml.SelectNodes("//ns:member", $ns)
    $checker_impact=$checker_info[4].'#text'.trim() 
    $checker_group=$checker_info[0].'#text'.trim()
        
    $TextInfo = (Get-Culture).TextInfo
    $checker_group=$TextInfo.ToTitleCase($checker_group) #make first letter of all words uppercase

    $section=$impact_file.SelectNodes("//ns:section[./ns:title[contains(text(),'$checker_impact')]]/ns:section[./ns:title[contains(text(),'$checker_group')]]//ns:itemizedlist", $ns)
    $runtimechecks=$impact_file.SelectNodes("//ns:section[./ns:title[contains(text(),'$checker_impact')]]/ns:section[./ns:title[contains(text(),'$checker_group')]]//ns:runtimecheck", $ns)
    

    if($section.haschildnodes){
        

        if($runtimechecks.href -notcontains $checker_href){


            $listitem=new_elem 'listitem' $impact_file # $impact_file.CreateElement('listitem', "http://docbook.org/ns/docbook");
            $para=new_elem 'para' $impact_file # $impact_file.CreateElement('para', "http://docbook.org/ns/docbook");
            $runtimecheck=new_elem 'runtimecheck' $impact_file
            #$runtimecheck.Attributes.Append($impact_file.CreateAttribute('xlink','href',"http://www.w3.org/1999/xlink")) | Out-Null
            #$runtimecheck.Attributes.Append($impact_file.CreateAttribute('xlink','role',"http://www.w3.org/1999/xlink")) | Out-Null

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

            $added+="$checker_impact impact defect/$checker_group`nAdded: $checker_longname `n"
             
        }
    }

    else{   
        
        $errors+="Error: $checker_impact impact defects has no $checker_group section"
        $errors+="Error: $checker_longname not added `n"
    }



}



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


$utf8WithoutBom = New-Object System.Text.UTF8Encoding($false)
$saveParam = New-Object System.IO.StreamWriter("$sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ug\review\ch_manage_results.xml", $false, $utf8WithoutBom)
$impact_file.Save($saveParam)
$saveParam.Close()

if($added){
    Write-Host `############`n
    Write-Host Here is what was added:`n
    $added | sort
}
else{write-host No changes!}

if($errors){
    Write-Host `############`n
    Write-Host There were these errors:`n
    $errors
}
else{ Write-Host No errors!}
