."\\mathworks\home\nbenatma\xml_script\include\start.ps1"

<#
Update table that lists all checkers and their shortnames
Parse all xml files in shareddoc\polyspace\ref\checks\bugfinder
Check if checker is linked from table, if not, add link to checker and its short name.


#>
$here=Get-Location

Set-Location $sandbox
$file_table="$sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ug\configuration\shared\ch_configure_bug_finder_defect_checkers.xml"
$file_table_access="$sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ug\review\Access\ch_fix_or_comment_access_results.xml"

$table_xml = get_xml $file_table
$table_xml_access = get_xml $file_table_access
$checkout=0 
$checkout_access=0


$files=dir $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\checks\bugfinder\*.xml

$total=$files.count

$progress=1

$additions=@()
$additions2=@()

foreach ($file in $files.name){

    #$progress=progress_bar $progress $total

   [xml]$checker_xml=Get-Content $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\checks\bugfinder\$file
    
    $checker_href='bugfinder_ref#'+$checker_xml.refentry.id
    $checker_href_access='polyspace_bug_finder_access_ref#'+$checker_xml.refentry.id

    $rows_checkers=$table_xml.SelectNodes("//ns:section[@xml:id='mw_72ce59f1-1d23-4be6-8896-6c20cf21583e']//ns:tbody/ns:row", $ns)
     $rows_checkers_access=$table_xml_access.SelectNodes("//ns:section[@xml:id='mw_f283f426-4b12-49a0-b95e-353586c401b8']//ns:tbody/ns:row", $ns)
   # $checker_href

    if($rows_checkers.entry.runtimecheck.href -notcontains $checker_href){
        if($checkout -eq 0){
            p4 edit $file_table
            $checkout+=1
        }

        $checker_longname=$checker_xml.refentry.refnamediv.refname
        if($checker_longname.innerxml) {$checker_longname=$checker_longname.innertext}
        $checker_shortname=$checker_xml.SelectSingleNode("//ns:emphasis[text()='Command-Line Syntax:']", $ns).nextsibling.innertext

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
        $additions+="Bugfinder: Added: $checker_longname | $checker_shortname`n"
    
    }
    if($rows_checkers_access.entry.runtimecheck.href -notcontains $checker_href_access){
        if($checkout_access -eq 0){
            p4 edit $file_table_access
            $checkout_access+=1
        }

        $checker_longname=$checker_xml.refentry.refnamediv.refname
        if($checker_longname.innerxml) {$checker_longname=$checker_longname.innertext}
        $checker_shortname=$checker_xml.SelectSingleNode("//ns:emphasis[text()='Command-Line Syntax:']", $ns).nextsibling.innertext

        $index=list_sort $rows_checkers_access.entry.runtimecheck.innertext $checker_longname
        #$index

        $row=new_elem 'row' $table_xml_access

        $entry1=new_elem 'entry' $table_xml_access
        $runtimecheck=new_elem 'runtimecheck' $table_xml_access
        $runtimecheck.href=$checker_href_access
        $runtimecheck.innertext="$checker_longname"
        $entry1.AppendChild($runtimecheck) |Out-Null
        $row.appendchild($entry1) | Out-Null

        $entry2=new_elem 'entry' $table_xml_access
        $literal=new_elem 'literal' $table_xml_access
        $literal.innertext="$checker_shortname"
        $entry2.AppendChild($literal) | Out-Null
        $entry2.appendchild($table_xml_access.createcomment("###CHECK THIS!!###")) | Out-Null
        $row.appendchild($entry2) | Out-Null

        $rows_checkers_access.parentnode.insertbefore($row, $rows_checkers_access[$index]) | out-null
        $additions+="Access: Added: $checker_longname | $checker_shortname`n"
    
    }
}

if($checkout){
    save_noBOM $file_table $table_xml
} 
if($checkout_access){
    save_noBOM $file_table_access $table_xml_access
}


if($additions){

    write-host `###############`n
    Write-Host Here is what changed:
    $additions | sort

}
else{
    Write-Host "Nothing was added to the file"

}

Set-Location $here