#Update CWE tables in the doc
#User provides a text file with a list of checker names (cmd line names)
#Go to corresponding ref file, check if there is a CWE section
# if there is, grab name of all rules, go to CWE table in pve_results.xml
#if cwe entry exists in table, append link to checker ref page to 3rd 
#column element of table for that particular row.
#if there is no existing CWE entry, clone the 1st row, replace values
#as needed, and insert row in proper location in table.

."C:\Users\nbenatma\Desktop\xml_scripts\start.ps1"




p4 edit $sandbox\matlab\doc\src\toolbox\bugfinder\ug\ch_configure_bug_finder_defect_checkers.xml

$change=0
$files=(dir $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\check_*.xml)


$total=$files.name.count


foreach($file in $files.name){
    
    $current_file=$files.name.IndexOf($file)+1
    

    Write-host "`rChecking file $current_file of $total`: " -NoNewline
    start-sleep -m 10

   

    [xml]$file_xml=Get-Content $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\$file
    $section=$file_xml.SelectSingleNode("//ns:member//ns:emphasis[text()='CWE ID:']", $ns)
    
    if($section){

        

        
        $check_longname=$file_xml.refentry.refnamediv.refname
        
        $href_checker='bugfinder_ref#'+$file_xml.refentry.id
        
        $cwe_array=@()
        $cwe_array+=$section.ParentNode.link.innertext

        foreach ($value in $cwe_array){

            $pve_results= ( Select-Xml -Path $sandbox\matlab\doc\src\toolbox\bugfinder\ug\ch_configure_bug_finder_defect_checkers.xml -XPath / ).Node

            

            $cwe_table=$pve_results.SelectSingleNode("//ns:section[@xml:id='bvk014h']//ns:tbody", $ns)
            $ids=@()
            for ($i=0; $i -lt $cwe_table.row.count; $i++){
                $ids+=$cwe_table.row[$i].entry[0].link.innertext
            }
          
        
            $list_index=$ids.indexOf($value.trim())
            

            if ($list_index -eq -1){
				
				$ids += $value.trim()
				$ids =$ids | sort { [int]$_.substring(0) }
				$list_index=$ids.indexOf($value.trim())
                #Write-Host $list_index


                $rule_number='CWE-'+$value.trim()
                $cwe_check=$cwe_book.SelectSingleNode("//check[@id='$rule_number']")
                $summary=$cwe_check.summary.Substring(0,1)+$cwe_check.summary.Substring(1).tolower()
                #Write-Host $value not found in table for $check_longname
				#$cwe_section=$pve_results.SelectNodes("//*[@chunkname='cwe-and-polyspace-results']")
				$row_copy=$pve_results.CreateElement('row',"http://docbook.org/ns/docbook" );
				#$row_copy=$cwe_section.section[2].informaltable.tgroup.tbody.row[0].clone()
                $col1_copy=$cwe_table.row[0].entry[0].clone()
				$col1_copy.link.href=$col1_copy.link.href.replace('15',$value.trim())
                $col1_copy.link.'#text'=$value.trim()

                $row_copy.AppendChild($col1_copy)

                $col2_copy=$pve_results.CreateElement('entry', "http://docbook.org/ns/docbook")
                $col2_copy.InnerText=$summary

                $row_copy.AppendChild($col2_copy)

                $col3_copy=$pve_results.CreateElement("entry", "http://docbook.org/ns/docbook")
                
				$col3_copy.appendchild(($pve_results.SelectSingleNode("//ns:section[@xml:id='bvk014h']//ns:tbody//ns:runtimecheck", $ns).parentnode).Clone())
                $col3_copy.para.runtimecheck.href=$href_checker
                $col3_copy.para.runtimecheck.'#text'=$check_longname

                $row_copy.AppendChild($col3_copy)

                $cwe_table.InsertBefore($row_copy, $cwe_table.row[$list_index])
                Write-host Created row for rule $rule_number and appended $check_longname

                $utf8WithoutBom = New-Object System.Text.UTF8Encoding($false)
                $saveParam = New-Object System.IO.StreamWriter("$sandbox\matlab\doc\src\toolbox\bugfinder\ug\ch_configure_bug_finder_defect_checkers.xml", $false, $utf8WithoutBom)
                $pve_results.Save($saveParam)
                $saveParam.Close()
                $change++
                
                }
			else{
                
               

                if(-not($pve_results.SelectSingleNode("//ns:section[@xml:id='bvk014h']//ns:row[$list_index+1]//ns:runtimecheck[@xlink:href='$href_checker']", $ns))){

                    $col3_copy=($pve_results.SelectSingleNode("//ns:section[@xml:id='bvk014h']//ns:tbody//ns:runtimecheck", $ns).parentnode).Clone()
                    $col3_copy.runtimecheck.href=$href_checker
                    $col3_copy.runtimecheck.'#text'="$check_longname"
                    $cwe_table.row[$list_index].entry[2].AppendChild($col3_copy)

                    Write-Host Appended $check_longname to $cwe_table.row[$list_index].entry[0].link.'#text'

                    $utf8WithoutBom = New-Object System.Text.UTF8Encoding($false)
                    $saveParam = New-Object System.IO.StreamWriter("$sandbox\matlab\doc\src\toolbox\bugfinder\ug\ch_configure_bug_finder_defect_checkers.xml", $false, $utf8WithoutBom)
                    $pve_results.Save($saveParam)
                    $saveParam.Close()
                    $change++
                
                
                }

               
                }

                }

            
    }
    else { #Write-Host $check_longname has no CWE
    }
}

cd $here





