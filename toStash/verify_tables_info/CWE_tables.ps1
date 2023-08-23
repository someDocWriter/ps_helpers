."H:\xml_script\include\start.ps1"



# Path to CWE catalog
Set-Variable catalogs \\mathworks\devel\jobarchive\Blcmdaleaf\latest_pass\matlab\polyspace\src\shared\definitions\catalogs\;
[xml]$cwe_book=Get-Content $catalogs\cwe_catalog.xml
$mapped_checks=$cwe_book.SelectNodes("//check[mapping]")
$total=$mapped_checks.count

#check out file for edits and create xml object
Set-Variable table_path $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ug\configuration\shared\ch_configure_bug_finder_defect_checkers.xml
Set-Variable bf_checkers_folder_path $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\checks\bugfinder\
#p4 edit $sandbox\matlab\doc\src\toolbox\bugfinder\ug\ch_configure_bug_finder_defect_checkers.xml
$checkout=0
$table_obj = get_xml $table_path
$table_xml=$table_obj



$errors=@()
$additions=@()

$count=0

foreach ($mapped_check in $mapped_checks){

    $count=progress_bar $count $total
    
    if($mapped_check.replaced_by.length -ne 0) { continue } #ignore mapped rules that were replaced
    $erase_count_defect=0
   
    $defects=@() #create list of mapped defect for each rule
    foreach ($defect in $mapped_check.mapping){
        if($defect.reference -eq 'defects') {
            foreach ($name in $defect.ids.split()){ $defects+=$name} 
        }
    }

    
   

    

 # "//ns:section[@xml:id='mw_b465da7c-c251-4ca9-85e7-262d7b16c162']//ns:section[./ns:title[text()=
    $mapped_check_id=[string]$mapped_check.id.replace("CWE-","")
    
    
     #section xml:id is hardcoded!
    $table=$table_xml.Selectsinglenode("//ns:section[@xml:id='bvk014h']//ns:informaltable",$ns) #select a particular table
    $row=$table.Selectsinglenode(".//ns:row[.//ns:link[text()='$mapped_check_id']]",$ns) #select row in that the above table

    if($table.innerxml){

        if($row.innerxml){

            if($defects.count){
            
                foreach ($defect in $defects.tolower().trim()){
        
                if(Test-Path $bf_checkers_folder_path\check_$defect.xml){
            
                    [xml]$file_xml=get-content $bf_checkers_folder_path\check_$defect.xml
                    
                    $checker_href='bugfinder_ref#'+$file_xml.refentry.id
                    $checker_longname=$file_xml.refentry.refnamediv.refname
                    if($row.entry[2].para.runtimecheck.href -notcontains $checker_href){ #check if href link already exists

                        if($checkout -eq 0){
                            p4 edit $table_path
                            $checkout+=1
                        }

                        $para=new_elem 'para' $table_xml
                        $runtimecheck=new_elem 'runtimecheck' $table_xml
                        $runtimecheck.href=$checker_href;
                        $runtimecheck.innertext="$checker_longname";

                        $para.AppendChild($runtimecheck) | Out-Null
                        $para.appendchild($table_xml.createcomment("###CHECK THIS!!###")) | Out-Null

                        #$entry2=new_elem 'entry' $table_xml

                        $cell=$table_xml.SelectNodes("//ns:section[@xml:id='bvk014h']//ns:row[.//ns:link[text()='$mapped_check_id']]/ns:entry[3]",$ns)
                        #must select cell corresponding to 3rd column of row to be able to manipulate it

                        if($cell.para.runtimecheck.count -eq 0) { #if cell doesn't have a runtimecheck, erase any existing content and append the link to the defect#> 
                            
                            if($erase_count_defect -eq 0) {$cell.removeall() ; $erase_count++}
                            $cell.AppendChild($para) | out-null 
                            $additions+="Table: $group `n Row: $mapped_check_id `n Adding $checker_longname`n"
                            
                        }
                        else{

                            $index=list_sort $cell.para.runtimecheck.innertext $checker_longname # $sorted_list.indexof($checker_longname)
                            if ($index -eq 0) { $cell.InsertBefore($para, $cell.firstchild) | Out-Null }
                            else{$cell.InsertBefore($para, $cell.para[$index]) | Out-Null}
                            #$cell.InsertBefore($para, $cell.para[$index])

                            $additions+="Table: $group `n Row: $mapped_check_id `n Adding $checker_longname`n"
                            
                        }
                    
                        
                    }
        
                }
                else{ $errors+="Error: check_$defect.xml does not exist." }
        
            }
            
            
            }

            
           
                
            
            

            
       

            
       
        
        }
        else{ #create a populate new row for cert-c rule or rec. 
           # $new_row=$table_xml.CreateElement('row',"http://docbook.org/ns/docbook" );
            $new_row=new_elem 'row' $table_xml 
            $entry0=new_elem 'entry' $table_xml #$table_xml.createelement('entry',"http://docbook.org/ns/docbook")
            
            $entry1=new_elem 'entry' $table_xml #$table_xml.createelement('entry',"http://docbook.org/ns/docbook")
            
            $entry2=new_elem 'entry' $table_xml #$table_xml.createelement('entry',"http://docbook.org/ns/docbook")
            
                       
            if($defects.count){

                if($checkout -eq 0){
                    p4 edit $table_path
                    $checkout+=1
                }

				foreach ($defect in $defects.tolower().trim()){
			
					if(Test-Path $bf_checkers_folder_path\check_$defect.xml){
				
						[xml]$file_xml=get-content $bf_checkers_folder_path\check_$defect.xml
						
						$checker_href='bugfinder_ref#'+$file_xml.refentry.id
						$checker_longname=$file_xml.refentry.refnamediv.refname
						
						$para=new_elem 'para' $table_xml
						$runtimecheck=new_elem 'runtimecheck' $table_xml
						$runtimecheck.href=$checker_href;
						$runtimecheck.innertext="$checker_longname";

						$para.AppendChild($runtimecheck) | Out-Null
						$para.appendchild($table_xml.createcomment("###CHECK THIS!!###")) | Out-Null

						#$cell=$table_xml.Selectnodes("//ns:section[@xml:id='mw_b465da7c-c251-4ca9-85e7-262d7b16c162']//ns:table[./ns:title[text()='$group']]//ns:row[.//ns:link[text()='$mapped_check_id']]/ns:entry[3]",$ns)
						
							if($entry2.para.count -eq 0) {
                                $entry2.AppendChild($para) | Out-Null
                                $additions+="Table: $group `n Row: $mapped_check_id `n Adding $checker_longname"
                            }
							else{
								
								$index=list_sort $entry2.para.runtimecheck.InnerText $checker_longname
								if ($index -eq 0) { $entry2.InsertBefore($para, $entry2.firstchild) | Out-Null}
								else{$entry2.InsertBefore($para, $entry2.para[$index]) | Out-Null}
								$additions+="Table: $group `n Row: $mapped_check_id `n Adding $checker_longname"
						 
							}

					}
					else{ $errors+="Error: check_$defect.xml does not exist." }
				

			
				
				}
			}
                                   

            
              $cwe_link=new_elem 'link' $table_xml # $file_xml.SelectNodes("//ns:member//ns:link[text()='$mapped_check_id']", $ns)
              $cwe_link.innertext="$mapped_check_id"
              $cwe_link.RemoveAttribute('xlink:role')
              $cwe_link.href="https://cwe.mitre.org/data/definitions/$mapped_check_id.html"
             
            $entry0.AppendChild($cwe_link) | Out-Null
            
            
            $description=$mapped_check.summary
            $entry1.innertext="$description"

            $new_row.AppendChild($entry0) | out-null
            $new_row.AppendChild($entry1) | out-null
            $new_row.AppendChild($entry2) | out-null
            

            $table_list=@()
            for($i=0; $i -lt $table.tgroup.tbody.row.count; $i++){
                $table_list+=$table.tgroup.tbody.row[$i].entry[0].innertext
            
            }
            
            $table_list+=$mapped_check_id
            $table_list=$table_list |  sort { [int]$_.substring(0) }
            $table_index=$table_list.indexof($mapped_check_id)

            if($entry2.HasChildNodes){ #only append new row if defect cell is not empty
            
                $table.tgroup.tbody.InsertBefore($new_row, $table.tgroup.tbody.row[$table_index])
            }

            

            

           
        
    
    
    }
    }
    else{ $errors+="Error: There is no table for $group `n You need to create one. `n" }

}
    
    
   

if($checkout) { save_noBOM $table_path $table_xml }




if($additions){
    Write-Host `############`n
    Write-Host Here is what was added:`n
    $additions | sort
}
else{write-host No changes!}

if($errors){
    Write-Host `############`n
    Write-Host There were these errors:`n
    $errors
}
else{ Write-Host No errors!}







<# Used this script to sort entries in third column of CWE table
$table_xml = get_xml $table_path
$table=$table_xml.Selectsinglenode("//ns:section[@xml:id='bvk014h']//ns:informaltable",$ns)

foreach($row in $table.tgroup.tbody.row){
    $entry=$row.SelectSingleNode(".//ns:entry[3]",$ns)
    $text=@()
    $text1=@()
    foreach($para in $entry.para){
        $text+=$para.runtimecheck.innertext -replace "\n","" -replace "\s+", " "
        $text1+=$para.runtimecheck.innertext
    }
    $text1=$text1|sort
    if($text.count -gt 1){
    
        $new_entry=new_elem 'entry' $table_xml
        foreach($x in $text1){
            $new_para=new_elem 'para' $table_xml
            $runtimecheck=$entry.SelectSingleNode(".//ns:runtimecheck[contains(.,'$x')]",$ns)
            $new_para.appendchild($runtimecheck) | Out-Null
            $new_entry.appendchild($new_para) | out-null


        }  
        
        $entry.parentnode.RemoveChild($entry) | out-null
        $row.AppendChild($new_entry) | out-null  
    
    }

}

save_noBOM $table_path $table_xml
#>













<#


$xml_files=(dir $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\*.xml)


if (Test-Path $sandbox\matlab\doc\src\toolbox\bugfinder\ug\ch_configure_bug_finder_defect_checkers.xml){
    
    p4 edit $sandbox\matlab\doc\src\toolbox\bugfinder\ug\ch_configure_bug_finder_defect_checkers.xml
    $table_xml = ( Select-Xml -Path $sandbox\matlab\doc\src\toolbox\bugfinder\ug\ch_configure_bug_finder_defect_checkers.xml -XPath / ).Node 

    $rule_tables=$file.SelectNodes("//ns:section[@xml:id='bu57vix']//ns:tbody", $ns).parentnode.parentnode
    $rec_tables=$file.SelectNodes("//ns:section[@xml:id='bu5840f-1']//ns:tbody", $ns).parentnode.parentnode



    $short_names=@()
    foreach($row in $table.row){
        
        $short_names+=$row.entry[1].literal.tolower().trim()
    }

    $long_names=@()
    foreach($row in $table.row){
    
        $long_names+=$row.entry[0].function.innertext
    
    }

    foreach( $xml_file in $xml_files){
        

        [xml]$file_xml=get-content $xml_file
        $check_longname=$file_xml.refentry.refnamediv.refname
        $href_checker='bugfinder_ref#'+$file_xml.refentry.id
        $check_shortname=$file_xml.SelectNodes("//ns:member//ns:emphasis",$ns)
        $check_shortname=$check_shortname[3].NextSibling.InnerText.trim()
        
    
        if($short_names.IndexOf($check_shortname.tolower()) -eq -1){

            

            $short_names+=$check_shortname
            $long_names+=$check_longname
            $long_names=$long_names | sort {$_.substring(0)}
            #$short_names=$short_names | sort {$_.substring(0)}

            $insert_index=$long_names.IndexOf($check_longname)

            

            
            
            $new_row=$table.row[1].clone()
            $new_row.entry[0].runtimecheck.href=$href_checker
            $new_row.entry[0].runtimecheck.innertext="$check_longname #NEW#"
            $new_row.entry[1].literal=$check_shortname.toupper()
            $table.insertbefore($new_row, $table.row[$insert_index])

            Write-host added $check_longname to table
                    
            
            }
           <# $short_names=@()
            foreach($row in $table.row){
        
                $short_names+=$row.entry[1].literal.tolower()
        
            } 
    
    }


$utf8WithoutBom = New-Object System.Text.UTF8Encoding($false)
$saveParam = New-Object System.IO.StreamWriter("$sandbox\matlab\doc\src\toolbox\bugfinder\ug\ch_configure_bug_finder_defect_checkers.xml", $false, $utf8WithoutBom)
$file.Save($saveParam)
$saveParam.Close()
                   

}







#>



#cd $here