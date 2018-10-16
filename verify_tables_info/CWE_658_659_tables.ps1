<# Lazy brute force method for updating the CWE C (658) and C++ (659) mapping table.
This requires getting a list of those rules from the CWE website, and storing them in
2 text files, 658 rules and 659 rules.
If a rule from these 2 subset is found in the main table of CWE rules, its row is copied
and appended to the table of subset of rules (658 or 659 tabes in the doc)
After this is done, delete all previously existing rows. 
This creates a big hole of white spcae betwen <tbody> and first <row> tag. Doesnt' seem to 
imapct build, but should fix this.
#>


."C:\Users\nbenatma\Desktop\xml_scripts\include\start.ps1"

$cwe_658= get-content C:\Users\nbenatma\Desktop\xml_scripts\cwe-658.txt

$cwe_659= get-content C:\Users\nbenatma\Desktop\xml_scripts\cwe-659.txt



p4 edit $sandbox\matlab\doc\src\toolbox\bugfinder\ug\ch_configure_bug_finder_defect_checkers.xml

$pve_results= ( Select-Xml -Path $sandbox\matlab\doc\src\toolbox\bugfinder\ug\ch_configure_bug_finder_defect_checkers.xml -XPath / ).Node
$all_cwe_row=$pve_results.SelectNodes("//ns:section[@xml:id='bvk014h']//ns:tbody//ns:row", $ns)
$cwe_rules=@()
foreach ($row in $all_cwe_row){

    $cwe_rules+=$row.entry[0].innertext.trim()
}

#$updated_658_table=new_elem 'tbody' $pve_results
$658_table=$pve_results.SelectNodes("//ns:section[@xml:id='bvo6bee']//ns:tbody", $ns)
$count=$658_table.row.count


foreach ($rule in $cwe_658){

    if (($cwe_rules.IndexOf($rule.trim())) -ne -1){
    
        $row_to_append=($pve_results.Selectsinglenode("//ns:section[@xml:id='bvk014h']//ns:tbody//ns:row[./ns:entry/ns:link[text()='$rule']]", $ns)).clone()
        $658_table.appendchild($row_to_append)
    }
}

for($i=0; $i -lt $count; $i++) {
    
    $658_table.removechild($658_table.row[0])
    
    }


$659_table=$pve_results.SelectNodes("//ns:section[@xml:id='bvo6bfi']//ns:tbody", $ns)
$count=$659_table.row.count


foreach ($rule in $cwe_659){

    if (($cwe_rules.IndexOf($rule.trim())) -ne -1){
    
        $row_to_append=($pve_results.Selectsinglenode("//ns:section[@xml:id='bvk014h']//ns:tbody//ns:row[./ns:entry/ns:link[text()='$rule']]", $ns)).clone()
        $659_table.appendchild($row_to_append)
    }
}

for($i=0; $i -lt $count; $i++) {
    
    $659_table.removechild($659_table.row[0])
    
    }

#$old_658_table=$pve_results.SelectNodes("//ns:section[@xml:id='bvo6bee']//ns:tbody", $ns)

#$old_658_table.parentnode.insertbefore($updated_658_table, $old_658_table)
#$old_658_table.parentnode.removechild($old_658_table)



$utf8WithoutBom = New-Object System.Text.UTF8Encoding($false)
$saveParam = New-Object System.IO.StreamWriter("$sandbox\matlab\doc\src\toolbox\bugfinder\ug\ch_configure_bug_finder_defect_checkers.xml", $false, $utf8WithoutBom)
$pve_results.Save($saveParam)
$saveParam.Close()