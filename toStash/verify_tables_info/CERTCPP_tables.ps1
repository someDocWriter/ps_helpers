."C:\Users\nbenatma\Desktop\xml_scripts\include\start.ps1"

# Path to list of CERT C++ rules URL:
Set-Variable CERT_CPP_rule_url \\mathworks\Public\Nadjib_Benatmane\scripts\BugFinder_checker\CERT_CPP_rules_url.txt
$rule=Get-Content $CERT_CPP_rule_url
## Path to list of CERT recommendationss URL:
##Set-Variable CERT_recommendation_url \\mathworks\Public\Nadjib_Benatmane\scripts\BugFinder_checker\CERT_recommendations_url.txt
##$recommendation=Get-Content $CERT_recommendation_url

# Path to CERT C++ catalog
Set-Variable catalogs \\mathworks\devel\jobarchive\Bpolyspace_core\latest_pass\matlab\polyspace\src\shared\definitions\catalogs\;
#Set-Variable catalogs C:\Users\nbenatma\Desktop\polyspace_results_mapping

[xml]$cert_book=Get-Content $catalogs\cert_cpp_catalog.xml
$mapped_checks=$cert_book.SelectNodes("//check[mapping]")

#check out file for edits and create xml object
p4 edit $sandbox\matlab\doc\src\toolbox\bugfinder\ug\ch_configure_bug_finder_defect_checkers.xml
$table_xml = ( Select-Xml -Path $sandbox\matlab\doc\src\toolbox\bugfinder\ug\ch_configure_bug_finder_defect_checkers.xml -XPath / ).Node 

$rte_list=Get-Content C:\Users\nbenatma\Desktop\xml_scripts\rte_list.txt

$errors=@()
$additions=@()

foreach ($mapped_check in $mapped_checks){
    
    if($mapped_check.replaced_by.length -ne 0) { continue } #ignore mapped rules that were replaced
    $erase_count_defect=0
    $erase_count_misra=0
    $erase_count_rte=0
    $group=$mapped_check.parentnode.name

    $defects=@() #create list of mapped defect for each rule
    foreach ($defect in $mapped_check.mapping){
        if($defect.reference -eq 'defects') {
            foreach ($name in $defect.ids.split()){ $defects+=$name} 
        }
    }

    $misras=@()
    foreach ($misra in $mapped_check.mapping){
        if($misra.reference -eq "misra_cpp_2008"){
            foreach ($name in $misra.ids.split()) { 
                $name=$name.replace("-", "_")
                $name="misra_cpp_"+$name
                $misras+=$name
            }
        }
        
    }
   

    $rtes=@()
    foreach ($rte in $mapped_check.mapping){
        if($rte.reference -eq "rte"){
            foreach ($name in $rte.ids.split()) { 
                $rtes+=$name
            }
        }
        
    }

   # "//ns:section[@xml:id='mw_b465da7c-c251-4ca9-85e7-262d7b16c162']//ns:section[./ns:title[text()=
    
    $mapped_check_id=[string]$mapped_check.id 

    #check if it's a POS or WIN rule, as those are in their own table
    if(($mapped_check_id.Substring(0,3) -eq "WIN") -or ($mapped_check_id.Substring(0,3) -eq "POS")){ $group='Rule 49. Miscellaneous (MSC) (Unreviewed)'}
    
    #section xml:id is hardcoded!
    $table=$table_xml.Selectnodes("//ns:section[@xml:id='mw_b465da7c-c251-4ca9-85e7-262d7b16c162']//ns:section[./ns:title[text()='$group']]//ns:informaltable",$ns) #select a particular table
    $row=$table_xml.Selectnodes("//ns:section[@xml:id='mw_b465da7c-c251-4ca9-85e7-262d7b16c162']//ns:section[./ns:title[text()='$group']]//ns:row[.//ns:link[text()='$mapped_check_id']]",$ns) #select row in that the above table

    if($table.count){

        if($row.count){

             
            if($defects.count){
            foreach ($defect in $defects.tolower().trim()){
        
                if(Test-Path $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\check_$defect.xml){
            
                    [xml]$file_xml=get-content $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\check_$defect.xml
                    
                    $checker_href='bugfinder_ref#'+$file_xml.refentry.id
                    $checker_longname=$file_xml.refentry.refnamediv.refname
                    if($row.entry[2].para.runtimecheck.href -notcontains $checker_href){ #check if href link already exists
                        $para=new_elem 'para' $table_xml
                        $runtimecheck=new_elem 'runtimecheck' $table_xml
                        $runtimecheck.href=$checker_href;
                        $runtimecheck.innertext="$checker_longname";

                        $para.AppendChild($runtimecheck) | Out-Null
                        $para.appendchild($table_xml.createcomment("###CHECK THIS!!###")) | Out-Null

                        #$entry2=new_elem 'entry' $table_xml

                        $cell=$table_xml.Selectnodes("//ns:section[@xml:id='mw_b465da7c-c251-4ca9-85e7-262d7b16c162']//ns:section[./ns:title[text()='$group']]//ns:row[.//ns:link[text()='$mapped_check_id']]/ns:entry[3]",$ns)
                        write-host the cell is:
                        $cell
                        #must select cell corresponding to 3rd column of row to be able to manipulate it

                        if($cell.para.runtimecheck.count -eq 0) { #if cell doesn't have a runtimecheck, erase any existing content and append the link to the defect#> 
                            
                            if($erase_count_defect -eq 0) {$cell.removeall() ; $erase_count_defect++}
                            
                            $cell.AppendChild($para) | Out-Null
                            $additions+="Table: $group `n Row: $mapped_check_id `n Adding $checker_longname"
                           
                        }
                        else{
                           
                            $index=list_sort $cell.para.runtimecheck.innertext $checker_longname

                            if ($index -eq 0) { $cell.InsertBefore($para, $cell.firstchild) | Out-Null }
                            else{$cell.InsertBefore($para, $cell.para[$index]) | Out-Null}
                            
                            $additions+="Table: $group `n Row: $mapped_check_id `n Adding $checker_longname"
                          
                        }
                    
                        
                    }
        
                }
                else{ $errors+="Error: check_$defect.xml does not exist." }
        
            }
            }

             if($misras.count){
            foreach ($misra in $misras.tolower().trim()){
        
                if(Test-Path $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\coding_rules\misra_cpp_2008\$misra.xml){
            
                    [xml]$file_xml=get-content $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\coding_rules\misra_cpp_2008\$misra.xml
                    
                    $checker_href='bugfinder_ref#'+$file_xml.refentry.id
                    $checker_longname=$file_xml.refentry.refnamediv.refname
                    if($row.entry[3].para.runtimecheck.href -notcontains $checker_href){ #check if href link already exists
                        $para=new_elem 'para' $table_xml
                        $runtimecheck=new_elem 'runtimecheck' $table_xml
                        $runtimecheck.href=$checker_href;
                        $runtimecheck.innertext="$checker_longname";

                        $para.AppendChild($runtimecheck) | Out-Null
                        $para.appendchild($table_xml.createcomment("###CHECK THIS!!###")) | Out-Null

                        $cell=$table_xml.Selectnodes("//ns:section[@xml:id='mw_b465da7c-c251-4ca9-85e7-262d7b16c162']//ns:section[./ns:title[text()='$group']]//ns:row[.//ns:link[text()='$mapped_check_id']]/ns:entry[4]",$ns)
                        #must select cell corresponding to 3rd column of row to be able to manipulate it

                        if($cell.para.runtimecheck.count -eq 0) { #if cell doesn't have a runtimecheck, erase any existing content and append the link to the defect#> 
                            
                            if($erase_count_misra -eq 0) {$cell.removeall() ; $erase_count_misra++}
                            
                            $cell.AppendChild($para) | Out-Null
                            $additions+="Table: $group `n Row: $mapped_check_id `n Adding $checker_longname"
                           
                        }
                        else{
                            
                            $index=list_sort $cell.para.runtimecheck.innertext $checker_longname
                           
                            if ($index -eq 0) { $cell.InsertBefore($para, $cell.firstchild) | Out-Null }
                            else{$cell.InsertBefore($para, $cell.para[$index]) | Out-Null}
                            #Write-host Table: $group `n Row: $mapped_check_id `n Adding $checker_longname
                            $additions+="Table: $group `n Row: $mapped_check_id `n Adding $checker_longname"
                           
                          
                        }
                    
                        
                    }
        
                }
                else{ $errors+="Error: $misra.xml does not exist." }
        
            }
            }

            
            if($rtes.count){
            #$rtes
				foreach ($rte in $rtes.trim()){
				

					$path=$rte_list[$rte_list.IndexOf($rte)+1]
			
					if(Test-Path $sandbox\matlab\doc\src\toolbox\codeprover\ref\$path){
				
						[xml]$file_xml=get-content $sandbox\matlab\doc\src\toolbox\codeprover\ref\$path
						
						$checker_href='codeprover_ref#'+$file_xml.refentry.id
						$checker_longname=$file_xml.refentry.refnamediv.refname
						if($row.entry[4].para.runtimecheck.href -notcontains $checker_href){ #check if href link already exists
							$para=new_elem 'para' $table_xml
							$runtimecheck=new_elem 'runtimecheck' $table_xml
							$runtimecheck.href=$checker_href;
							$runtimecheck.innertext="$checker_longname";

							$para.AppendChild($runtimecheck) | Out-Null
							$para.appendchild($table_xml.createcomment("###CHECK THIS!!###")) | Out-Null

							#$entry2=new_elem 'entry' $table_xml

							$cell=$table_xml.Selectnodes("//ns:section[@xml:id='mw_b465da7c-c251-4ca9-85e7-262d7b16c162']//ns:section[./ns:title[text()='$group']]//ns:row[.//ns:link[text()='$mapped_check_id']]/ns:entry[5]",$ns)
							#must select cell corresponding to 3rd column of row to be able to manipulate it

							if($cell.para.runtimecheck.count -eq 0) { #if cell doesn't have a runtimecheck, erase any existing content and append the link to the defect#> 
								
								if($erase_count_rte -eq 0) {$cell.removeall() ; $erase_count_rte++}
								
								$cell.AppendChild($para) | Out-Null
								$additions+="Table: $group `n Row: $mapped_check_id `n Adding $checker_longname"
							   
							}
							else{                            
								$index=list_sort $cell.para.runtimecheck.innertext $checker_longname
							   
								if ($index -eq 0) { $cell.InsertBefore($para, $cell.firstchild) | Out-Null }
								else{$cell.InsertBefore($para, $cell.para[$index]) | Out-Null}
								#Write-host Table: $group `n Row: $mapped_check_id `n Adding $checker_longname
								$additions+="Table: $group `n Row: $mapped_check_id `n Adding $checker_longname"
							   
							  
							}
						
							
						}
			
					}
					else{ $errors+="Error: $path does not exist." }
			
				}
            }
       
        
        }
        else{ #create a populate new row for cert-c rule or rec. 
            $new_row=$table_xml.CreateElement('row',"http://docbook.org/ns/docbook" );
            $new_row=new_elem 'row' $table_xml 
            $entry0=new_elem 'entry' $table_xml #$table_xml.createelement('entry',"http://docbook.org/ns/docbook")
            
            $entry1=new_elem 'entry' $table_xml #$table_xml.createelement('entry',"http://docbook.org/ns/docbook")
            
            $entry2=new_elem 'entry' $table_xml #$table_xml.createelement('entry',"http://docbook.org/ns/docbook")
            
            $entry3=new_elem 'entry' $table_xml #$table_xml.createelement('entry',"http://docbook.org/ns/docbook")
            
            $entry4=new_elem 'entry' $table_xml #$table_xml.createelement('entry',"http://docbook.org/ns/docbook")
            
                       
            #write-host $mapped_check_id
            if($defects.count){
				foreach ($defect in $defects.tolower().trim()){
			
					if(Test-Path $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\check_$defect.xml){
				
						[xml]$file_xml=get-content $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\check_$defect.xml
						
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
            if($misras.count){
				foreach ($misra in $misras.tolower().trim()){
			
					if(Test-Path $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\coding_rules\misra_cpp_2008\$misra.xml){
				
						[xml]$file_xml=get-content $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\coding_rules\misra_cpp_2008\$misra.xml
						
						$checker_href='bugfinder_ref#'+$file_xml.refentry.id
						$checker_longname=$file_xml.refentry.refnamediv.refname
						
						$para=new_elem 'para' $table_xml
						$runtimecheck=new_elem 'runtimecheck' $table_xml
						$runtimecheck.href=$checker_href;
						$runtimecheck.innertext="$checker_longname";

						$para.AppendChild($runtimecheck) | Out-Null
						$para.appendchild($table_xml.createcomment("###CHECK THIS!!###")) | Out-Null

						#$cell=$table_xml.Selectnodes("//ns:section[@xml:id='mw_b465da7c-c251-4ca9-85e7-262d7b16c162']//ns:section[./ns:title[text()='$group']]//ns:row[.//ns:link[text()='$mapped_check_id']]/ns:entry[4]",$ns)
						
							if($entry3.para.count -eq 0) {
                                $entry3.AppendChild($para) | Out-Null
                                $additions+="Table: $group `n Row: $mapped_check_id `n Adding $checker_longname"
                            }
							else{
								$index=list_sort $entry3.para.runtimecheck.innertext $checker_longname
							  
								if ($index -eq 0) { $entry3.InsertBefore($para, $entry3.firstchild) | Out-Null}
								else{$entry3.InsertBefore($para, $entry3.para[$index]) | Out-Null}
								$additions+="Table: $group `n Row: $mapped_check_id `n Adding $checker_longname"
							}

					}
					else{ $errors+="Error: $misra.xml does not exist."}
				

			
				
				}
			}

            if($rtes.count){

            #$rtes
				foreach ($rte in $rtes.trim()){
					
					$path=$rte_list[$rte_list.IndexOf($rte)+1]
			
					if(Test-Path $sandbox\matlab\doc\src\toolbox\codeprover\ref\$path){
				
						[xml]$file_xml=get-content $sandbox\matlab\doc\src\toolbox\codeprover\ref\$path
						
						$checker_href='codeprover_ref#'+$file_xml.refentry.id
						$checker_longname=$file_xml.refentry.refnamediv.refname
						
						$para=new_elem 'para' $table_xml
						$runtimecheck=new_elem 'runtimecheck' $table_xml
						$runtimecheck.href=$checker_href;
						$runtimecheck.innertext="$checker_longname";

						$para.AppendChild($runtimecheck) | Out-Null
						$para.appendchild($table_xml.createcomment("###CHECK THIS!!###")) | Out-Null

						#$cell=$table_xml.Selectnodes("//ns:section[@xml:id='mw_b465da7c-c251-4ca9-85e7-262d7b16c162']//ns:section[./ns:title[text()='$group']]//ns:row[.//ns:link[text()='$mapped_check_id']]/ns:entry[5]",$ns)
						
							if($entry4.para.count -eq 0) {
                                $entry4.AppendChild($para) | Out-Null
                                $additions+="Table: $group `n Row: $mapped_check_id `n Adding $checker_longname"
                            }
							else{
								$index=list_sort $entry4.para.runtimecheck.innertext $checker_longname
							  
								if ($index -eq 0) { $entry4.InsertBefore($para, $entry4.firstchild) | Out-Null}
								else{$entry4.InsertBefore($para, $entry4.para[$index]) | Out-Null}
								$additions+="Table: $group `n Row: $mapped_check_id `n Adding $checker_longname"
							}

					}
					else{  $errors+="Error: $path does not exist." }
				

			
				
				}
			}
            $cert_link=new_elem 'link' $table_xml # $file_xml.SelectNodes("//ns:member//ns:link[text()='$mapped_check_id']", $ns)
            $cert_link.innertext="$mapped_check_id"
            if($mapped_check.parentnode.type -eq 'Rules'){
                $cert_link.href=[string]$rule[$rule.IndexOf($mapped_check_id)+1]
            }
            if($mapped_check.parentnode.type -eq 'Recommendations'){
                $cert_link.href=[string]$recommendation[$recommendation.IndexOf($mapped_check_id)+1]
            }
            $entry0.AppendChild($cert_link) | Out-Null
            
            
            $description=$mapped_check.description
            $entry1.innertext="$description"

            $new_row.AppendChild($entry0) | Out-Null
            $new_row.AppendChild($entry1) | Out-Null
            $new_row.AppendChild($entry2) | Out-Null
            $new_row.AppendChild($entry3) | Out-Null
            $new_row.AppendChild($entry4) | Out-Null

            $table_list=@()
            for($i=0; $i -lt $table.tgroup.tbody.row.count; $i++){
                $table_list+=$table.tgroup.tbody.row[$i].entry[0].innertext
            
            }
            
            $table_list+=$mapped_check_id
            $table_list=$table_list |  sort { $_.substring(0) }
            $table_index=$table_list.indexof($mapped_check_id)

            if(($entry2.HasChildNodes) -or ($entry3.HasChildNodes) -or ($entry4.HasChildNodes)){ #only append new row if defect cell is not empty
            
                $table.tgroup.tbody.InsertBefore($new_row, $table.tgroup.tbody.row[$table_index]) | Out-Null
                $additions+="new row $mapped_check_id in table $group"
                #write-host new row $mapped_check_id in table $group
            }

            

            

           
        
    
    
        }
    }
    else{ $errors+="Error: There is no table for $group `n You need to create one. `n" }

}
    
    
   



$utf8WithoutBom = New-Object System.Text.UTF8Encoding($false)
$saveParam = New-Object System.IO.StreamWriter("$sandbox\matlab\doc\src\toolbox\bugfinder\ug\ch_configure_bug_finder_defect_checkers.xml", $false, $utf8WithoutBom)
$table_xml.Save($saveParam)
$saveParam.Close()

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