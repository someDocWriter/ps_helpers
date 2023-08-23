."\\mathworks\home\nbenatma\xml_script\include\start.ps1"

<#
Update table that lists all checkers and their shortnames
Parse all xml files in shareddoc\polyspace\ref\checks\bugfinder
Check if checker is linked from table, if not, add link to checker and its short name.


#>
Set-Location $sandbox
$file_table="$sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ug\review\shared\ch_hide_results_using_annotations.xml"

$table_xml = get_xml $file_table

$checkout=0 

$defect_books=(Get-ChildItem $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\checks\bugfinder\books_defect_groups)
$files=@()
foreach($defect_book in $defect_books){
    [xml]$defect_book_xml=get-content $defect_book.fullname
    $includes=$defect_book_xml.selectnodes("//xi:include[not(contains(@href,'urn:mathworks'))]", $ns)
    foreach($include in $includes){
        $files+=(Join-Path (Split-Path -parent $defect_book.fullname) $include.href)
    }

}
$files.count

$total=$files.count

$progress=1

$additions=@()
$additions2=@()

foreach ($file in $files){

    #$progress=progress_bar $progress $total

   [xml]$checker_xml=Get-Content $file
    
    $checker_href='bugfinder_ref#'+$checker_xml.refentry.id
   
    $rows_checkers=$table_xml.xml.SelectNodes("//ns:section[@xml:id='mw_40c8e07f-f15f-420e-90f8-a66476c460d8']//ns:tbody/ns:row", $ns)
    # $checker_href

    if($rows_checkers.entry.runtimecheck.href -notcontains $checker_href){
        if($checkout -eq 0){
            p4 edit $file_table
            $checkout+=1
        }

        $checker_longname=getText $checker_xml.refentry.refnamediv.refname
        
        $checker_shortname=$checker_xml.SelectSingleNode("//ns:emphasis[text()='Command-Line Syntax:']", $ns).nextsibling.innertext

        $index=list_sort $rows_checkers.entry.runtimecheck.innertext $checker_longname
        #$index

        $row=new_elem 'row' $table_xml.xml

        $entry1=new_elem 'entry' $table_xml.xml
        $runtimecheck=new_elem 'runtimecheck' $table_xml.xml
        $runtimecheck.href=$checker_href
        $runtimecheck.innertext="$checker_longname"
        $entry1.AppendChild($runtimecheck) |Out-Null
        $row.appendchild($entry1) | Out-Null

        $entry2=new_elem 'entry' $table_xml.xml
        $literal=new_elem 'literal' $table_xml.xml
        $literal.innertext="$checker_shortname"
        $entry2.AppendChild($literal) | Out-Null
        $entry2.appendchild($table_xml.xml.createcomment("###CHECK THIS!!###")) | Out-Null
        $row.appendchild($entry2) | Out-Null

        $rows_checkers.parentnode.insertbefore($row, $rows_checkers[$index]) | out-null
        $additions+="Bugfinder: Added: $checker_longname | $checker_shortname`n"
    
    }
}

if($checkout){
    save_noBOM $file_table $table_xml.xml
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