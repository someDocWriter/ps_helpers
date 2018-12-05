."C:\Users\nbenatma\Desktop\xml_scripts\include\start.ps1"

p4 edit $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ug\review\ch_fix_or_comment_results.xml
$table_xml = ( Select-Xml -Path $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ug\review\ch_fix_or_comment_results.xml -XPath / ).Node 


#$rows_checkers=$table_xml.SelectNodes("//ns:section[@xml:id='bvh7j77']//ns:tbody/ns:row", $ns)
$files=dir $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\checks\bugfinder\*.xml

$additions=@()
$additions2=@()

foreach ($file in $files.name){

    #$file

   [xml]$checker_xml=Get-Content $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\checks\bugfinder\$file
    #$checker_href=
    $checker_href='bugfinder_ref#'+$checker_xml.refentry.id
    $rows_checkers=$table_xml.SelectNodes("//ns:section[@xml:id='bvh7j77']//ns:tbody/ns:row", $ns)
   # $checker_href

    if($rows_checkers.entry.runtimecheck.href -notcontains $checker_href){

        $checker_longname=$checker_xml.refentry.refnamediv.refname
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
        $additions+="Added: $checker_longname | $checker_shortname`n"
    
    }
}

$utf8WithoutBom = New-Object System.Text.UTF8Encoding($false)
$saveParam = New-Object System.IO.StreamWriter("$sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ug\review\ch_fix_or_comment_results.xml", $false, $utf8WithoutBom)
$table_xml.Save($saveParam)
$saveParam.Close()

if($additions){

    write-host `###############`n
    Write-Host Here is what changed:
    $additions | sort

}
else{
    Write-Host "Nothing was added to the file"

}