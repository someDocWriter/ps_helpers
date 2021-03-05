."\\mathworks\home\nbenatma\xml_script\include\start.ps1"
<#
Update table that lists checkers that are enabled by default:
Parse all xml files in shareddoc\polyspace\ref\checks\bugfinder
Check if checker is linked from table, if not, check if checker is enabled by default.
If yes, add a link to bugfinder doc with shareproduct=bugfinder, and a link to bugfinder access doc
with shareproduct=polyspace_bug_finder_server

#>
$here=Get-Location
Set-Location $sandbox
Set-Variable file_path $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ug\configuration\shared\sec_bugfinder_default_checkers.xml

#p4 edit $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ug\configuration\shared\ch_configure_bug_finder_defect_checkers.xml | Out-Null
$table_xml = get_xml $file_path

$checkout=0


#$rows_checkers=$table_xml.SelectNodes("//ns:section[@xml:id='bvh7j77']//ns:tbody/ns:row", $ns)
$files=dir $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\checks\bugfinder\*.xml

$additions=@()
$additions2=@()

$total=$files.count
$count=1

foreach ($file in $files.name){

    #$file
    $count=progress_bar $count $total

    [xml]$checker_xml=Get-Content $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\checks\bugfinder\$file
    #$checker_href=
    $checker_href='bugfinder_ref#'+$checker_xml.refentry.id
    $rows_checkers=$table_xml.SelectNodes("//ns:section[@xml:id='mw_822c42ca-0080-4c8d-a290-695bce26e4ab']//ns:tbody/ns:row", $ns)
   # $checker_href

    if($rows_checkers.entry.runtimecheck.href -notcontains $checker_href){
        if(-not($checkout)){
            p4 edit $file_path
            $checkout+=1
        }

        $default=$checker_xml.SelectSingleNode("//ns:emphasis[contains(.,'Default')]",$ns).nextsibling.innertext.trim()
        $default=$default.ToLower()

        if($default -match "on"){

            $checker_longname=$checker_xml.refentry.refnamediv.refname
            if($checker_longname.innerxml) {$checker_longname=$checker_longname.innertext}
            $checker_shortname=$checker_xml.SelectSingleNode("//ns:emphasis[contains(.,'Command-Line Syntax:')]", $ns).nextsibling.innertext
            
            $full_list=$rows_checkers.selectnodes(".//ns:runtimecheck[@shareproduct='bugfinder']",$ns).innertext
            $full_list.count
            $index=list_sort $full_list $checker_longname
        

            $row=new_elem 'row' $table_xml

            $entry1=new_elem 'entry' $table_xml
            $runtimecheck=new_elem 'runtimecheck' $table_xml
            $runtimecheck.href=$checker_href
            $runtimecheck.innertext="$checker_longname"
            $runtimecheck.SetAttribute('shareproduct','bugfinder')
            $entry1.AppendChild($runtimecheck) |Out-Null

            $server_link=$runtimecheck.clone()

            $href=$server_link.href
            $href=$href.replace('bugfinder','polyspace_bug_finder_access')
            $server_link.href=$href
            $server_link.shareproduct='polyspace_bug_finder_access;polyspace_bug_finder_server'

            $entry1.Appendchild($server_link) | Out-Null
            $row.appendchild($entry1) | Out-Null

            $entry2=new_elem 'entry' $table_xml
            $literal=new_elem 'literal' $table_xml
            $literal.innertext="$checker_shortname"
            $entry2.AppendChild($literal) | Out-Null
            $entry2.appendchild($table_xml.createcomment("###CHECK THIS!!###")) | Out-Null
            $row.appendchild($entry2) | Out-Null

            $rows_checkers.parentnode.insertbefore($row, $rows_checkers[$index]) | out-null
            $additions+="Added: $checker_longname | $checker_shortname`n"
        }
    }
}

if($checkout){
    save_noBOM $file_path $table_xml
}

if($additions){

    write-host `###############`n
    Write-Host Here is what changed:
    $additions | sort

}
else{
    Write-Host `#########`n
    Write-Host "Nothing was added to the file `n"
    Write-Host `#########`n 
}
Set-Location $here
<#

foreach($rows_checker in $rows_checkers){

    
    $rows_checker.entry[0].runtimecheck.SetAttribute('shareproduct','bugfinder')

    $server_link=$rows_checker.entry[0].runtimecheck.clone()
    $href=$server_link.href.replace('bugfinder','polyspace_bug_finder_access')
    $server_link.href=$href
    $server_link.shareproduct='polyspace_bug_finder_server'
    $rows_checker.entry[0].appendchild($server_link) | out-null

}

save_noBOM $file_path $table_xml

#>