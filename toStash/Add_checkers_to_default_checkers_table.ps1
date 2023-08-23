."\\mathworks\home\nbenatma\xml_script\include\start.ps1"
<#
Update table that lists checkers that are enabled by default:
Parse all xml files in shareddoc\polyspace\ref\checks\bugfinder
 Check if checker is linked from table, if not, check if checker is enabled by default.
If yes, add a link to bugfinder doc with shareproduct=bugfinder, and a link to bugfinder access doc
with shareproduct=polyspace_bug_finder_server

#>
#$here=Get-Location
#Set-Location $sandbox
$file_path_codegen="$sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ug\configuration\shared\ch_configure_bug_finder_defect_checkers.xml"

$file_path="$sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ug\configuration\shared\sec_bugfinder_default_checkers.xml"

#p4 edit $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ug\configuration\shared\ch_configure_bug_finder_defect_checkers.xml | Out-Null
$table_xml = get_xml $file_path
$table_xml_codegen=get_xml $file_path_codegen
$checkout=0
$checkout_codegen=0


#$rows_checkers=$table_xml.SelectNodes("//ns:section[@xml:id='bvh7j77']//ns:tbody/ns:row", $ns)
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

foreach ($file in $files){

    #$file
    #$count=progress_bar $count $total

    [xml]$checker_xml=Get-Content $file
    #$checker_href=
    $checker_href='bugfinder_ref#'+$checker_xml.refentry.id
    #select table of default checkers for handwritten code
    $rows_checkers=$table_xml.xml.SelectNodes("//ns:section[@xml:id='mw_822c42ca-0080-4c8d-a290-695bce26e4ab']//ns:tbody/ns:row", $ns)
    #select table of default checkers for generated code
    $rows_checkers_codegen=$table_xml_codegen.xml.SelectNodes("//ns:section[@xml:id='mw_937ecc76-c8ba-4534-837e-21381f8ed51e']//ns:tbody/ns:row", $ns)
   # $checker_href

   $default=$checker_xml.SelectSingleNode("//ns:emphasis[contains(.,'Default')]",$ns).nextsibling.innertext.trim()
   $default=$default.ToLower()
   $default=$default -replace "\r", " "
   $default=$default -replace "\n", " "
   $default=$default -replace "\s+", " "

    if($rows_checkers.entry.runtimecheck.href -notcontains $checker_href){
        if(-not($checkout)){
            p4 edit $file_path
            $checkout+=1
        }

        #Check if default 'matches' "on", i.e. default is On or On for handwritten code, off for generated code
        if($default -match "on"){

            $checker_longname=getText $checker_xml.refentry.refnamediv.refname
            $checker_shortname=$checker_xml.SelectSingleNode("//ns:emphasis[contains(.,'Command-Line Syntax:')]", $ns).nextsibling.innertext
            
            $full_list=$rows_checkers.selectnodes(".//ns:runtimecheck[@shareproduct='bugfinder']",$ns).innertext
            $full_list.count
            $index=list_sort $full_list $checker_longname
        

            $row=new_elem 'row' $table_xml.xml

            $entry1=new_elem 'entry' $table_xml.xml
            $runtimecheck=new_elem 'runtimecheck' $table_xml.xml
            $runtimecheck.href=$checker_href
            $runtimecheck.innertext="$checker_longname"
            $runtimecheck.SetAttribute('shareproduct','bugfinder')
            $entry1.AppendChild($runtimecheck) |Out-Null

          
            $row.appendchild($entry1) | Out-Null

            $entry2=new_elem 'entry' $table_xml.xml
            $literal=new_elem 'literal' $table_xml.xml
            $literal.innertext="$checker_shortname"
            $entry2.AppendChild($literal) | Out-Null
            $entry2.appendchild($table_xml.xml) | Out-Null
            $row.appendchild($entry2) | Out-Null

            $rows_checkers.parentnode.insertbefore($row, $rows_checkers[$index]) | out-null
            $additions+="Added: $checker_longname | $checker_shortname`n"
        }
    }
    if($rows_checkers_codegen.entry.runtimecheck.href -notcontains $checker_href){
        if(-not($checkout_codegen)){
            p4 edit $file_path_codegen
            $checkout_codegen+=1
        }



        #Check if default 'equals; "on", i.e. default is not Off or On for handwritten code, off for generated code
        #This selects only default checkers that apply to codegen
        if($default -eq "on"){
            write-host entering codegen loop
            $checker_longname=getText $checker_xml.refentry.refnamediv.refname
            $checker_shortname=$checker_xml.SelectSingleNode("//ns:emphasis[contains(.,'Command-Line Syntax:')]", $ns).nextsibling.innertext
            
            $full_list=$rows_checkers_codegen.selectnodes(".//ns:runtimecheck[@shareproduct='bugfinder']",$ns).innertext
            $full_list.count
            $index=list_sort $full_list $checker_longname
        

            $row=new_elem 'row' $table_xml_codegen.xml

            $entry1=new_elem 'entry' $table_xml_codegen.xml
            $runtimecheck=new_elem 'runtimecheck' $table_xml_codegen.xml
            $runtimecheck.href=$checker_href
            $runtimecheck.innertext="$checker_longname"
            $runtimecheck.SetAttribute('shareproduct','bugfinder')
            $entry1.AppendChild($runtimecheck) |Out-Null

          
            $row.appendchild($entry1) | Out-Null

            $entry2=new_elem 'entry' $table_xml_codegen.xml
            $literal=new_elem 'literal' $table_xml_codegen.xml
            $literal.innertext="$checker_shortname"
            $entry2.AppendChild($literal) | Out-Null
            $entry2.appendchild($table_xml_codegen.xml) | Out-Null
            $row.appendchild($entry2) | Out-Null

            $rows_checkers_codegen.parentnode.insertbefore($row, $rows_checkers_codegen[$index]) | out-null
            $additions+="Added: $checker_longname | $checker_shortname`n"
        }
    }
}

if($checkout){
    save_noBOM $file_path $table_xml.xml
}
if($checkout_codegen){
    save_noBOM $file_path_codegen $table_xml_codegen.xml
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
