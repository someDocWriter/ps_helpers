."H:\xml_script\include\start.ps1"

p4 edit $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ug\configuration\shared\ch_configure_bug_finder_defect_checkers.xml | Out-Null
$table_xml = get_xml $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ug\configuration\shared\ch_configure_bug_finder_defect_checkers.xml


#$rows_checkers=$table_xml.SelectNodes("//ns:section[@xml:id='bvh7j77']//ns:tbody/ns:row", $ns)
$files=dir $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\checks\bugfinder\*.xml

$additions=@()
$additions2=@()

foreach ($file in $files.name){

    #$file

    [xml]$checker_xml=Get-Content $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\checks\bugfinder\$file
    #$checker_href=
    $checker_href='bugfinder_ref#'+$checker_xml.refentry.id
    $rows_checkers=$table_xml.SelectNodes("//ns:section[@xml:id='mw_822c42ca-0080-4c8d-a290-695bce26e4ab']//ns:tbody/ns:row", $ns)
   # $checker_href

    if($rows_checkers.entry.runtimecheck.href -notcontains $checker_href){

        $default=$checker_xml.SelectSingleNode("//ns:emphasis[contains(.,'Default')]",$ns).nextsibling.innertext.trim()
        $default=$default.ToLower()

        if($default -eq "on"){

            $checker_longname=$checker_xml.refentry.refnamediv.refname
            $checker_shortname=$checker_xml.SelectSingleNode("//ns:emphasis[contains(.,'Command-Line Syntax:')]", $ns).nextsibling.innertext
            
            $index=list_sort $rows_checkers.entry.runtimecheck.innertext $checker_longname
        #$index

            $row=new_elem 'row' $table_xml

            $entry1=new_elem 'entry' $table_xml
            $runtimecheck=new_elem 'runtimecheck' $table_xml
            $runtimecheck.href=$checker_href
            $runtimecheck.innertext="$checker_longname"
            $entry1.AppendChild($runtimecheck) |Out-Null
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

save_noBOM $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ug\configuration\shared\ch_configure_bug_finder_defect_checkers.xml $table_xml


if($additions){

    write-host `###############`n
    Write-Host Here is what changed:
    $additions | sort

}
else{
    Write-Host `#########`n
    Write-Host "Nothing was added to the file `n"
    Write-Host `#########`n 
    p4 revert -a  $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ug\configuration\shared\ch_configure_bug_finder_defect_checkers.xml | Out-Null

}