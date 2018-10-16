<# Go into CWE catalog, grab names of checkers. For each checker name, go to ref file,
verify that there is an CWE section, grab all the CWE ids in that section. Make a list of all
CWE ids mapped to that particular checker in the catalog. Compare the two lists. 
Write a message if there are discrepancies #>


."C:\Users\nbenatma\Desktop\xml_scripts\include\start.ps1"

# Path to CWE catalog
Set-Variable catalogs \\mathworks\devel\jobarchive\Bpolyspace_core\latest_pass\matlab\polyspace\src\shared\definitions\catalogs\;
[xml]$cwe_book=Get-Content $catalogs\cwe_catalog.xml

# Get list of checkers nodes from catalog
$checkers_node=$cwe_book.SelectNodes("//mapping[@reference='defects']")

$checker_names=$checkers_node.ids.split(" ")
$checker_names=$checker_names.tolower() | select -Unique

$total=$checker_names.count 

$missing_page=@()
$missing_section=@()
$added_cwe=@()

 foreach($j in $checker_names){

    $current=$checker_names.IndexOf($j)+1
    
    #Write-host "`rChecking $current of $total`: " -NoNewline
        
        $j=$j.tolower().trim()
         if (Test-Path $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\check_$j.xml){ #test if file path is correct
            
            $file=(Select-Xml -path $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\check_$j.xml -XPath /).Node #create xml object
            $cwe_text=$file.SelectSingleNode("//ns:member//ns:emphasis[text()='CWE ID:']", $ns).parentnode

            if(-not($cwe_text)){
                
                $missing_section+="check_$j.xml"
                #Write-Host CWE section missing for $j 
                continue

                }
           
            $cwe_ids=@()
           
           $cwe_ids+=$cwe_text.link.innertext
            $cwe_catalog_ids=@()
            $count=0
             foreach ($k in $checkers_node.ids){
                foreach($l in $k.split(" ")){
                    if($l -eq $j){
                        $cwe_catalog_ids+=$checkers_node[$count].ParentNode.id.remove(0,4)

                        }
                    }               
               $count++
                }
            
            }

            else { $missing_page+="check_$j.xml"<# Write-Host ref page for $j is missing!#>; continue }
            #$j
            $discrepancy=(Compare-Object $cwe_ids $cwe_catalog_ids).inputObject
            if ($discrepancy) { 
                cd $sandbox
                p4 edit $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\check_$j.xml

                $cwe_replace=$file.CreateElement('member', "http://docbook.org/ns/docbook")
                $emphasis=$file.Createelement('emphasis', "http://docbook.org/ns/docbook")
                $emphasis.Attributes.Append($file.CreateAttribute('role')) | Out-Null
                $emphasis.role='bold'
                $emphasis.innertext='CWE ID:'
                $cwe_replace.AppendChild($emphasis) | Out-Null
                
                for ($count=0; $count -lt $cwe_catalog_ids.count; $count++){

                    $link_cwe=$file.CreateElement('link', "http://docbook.org/ns/docbook" );
                    $link_cwe.attributes.append($file.CreateAttribute('xlink','href',"http://www.w3.org/1999/xlink")) | Out-Null
                    $cwe_replace.AppendChild($link_cwe) | Out-Null
                    if ($count -eq 0){
                        $cwe_replace.link.href="https://cwe.mitre.org/data/definitions/"+$cwe_catalog_ids[$count]+".html";
                        $cwe_replace.link.innertext=$cwe_catalog_ids[$count];
                        $cwe_replace.InsertBefore($file.CreateTextNode(" "), $link_cwe) | Out-Null
                        $added_cwe_rule=$cwe_catalog_ids[$count];
                        $added_cwe+="link to CWE $added_cwe_rule added to check_$j.xml"
                    }
                    else {
                        $cwe_replace.link[$count].href="https://cwe.mitre.org/data/definitions/"+$cwe_catalog_ids[$count]+".html";
                        $cwe_replace.link[$count].innertext=$cwe_catalog_ids[$count];
                        $cwe_replace.Insertbefore($($file.CreateTextNode(", ")), $cwe_replace.link[-1]) | Out-Null
                        $added_cwe_rule=$cwe_catalog_ids[$count];
                        $added_cwe+="link to CWE $added_cwe_rule added to check_$j.xml"
                
                    }    
                
                } 

                $cwe_text.parentnode.InsertAfter($cwe_replace, $cwe_text) | Out-Null
                $cwe_text.ParentNode.RemoveChild($cwe_text) | Out-Null

                $utf8WithoutBom = New-Object System.Text.UTF8Encoding($false)
                $saveParam = New-Object System.IO.StreamWriter("$sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\check_$j.xml", $false, $utf8WithoutBom)

                $file.Save($saveParam)

                $saveParam.Close()             
                $added_cwe+=" "
                }
               
        }
    
if($missing_page){
    Write-Host `n `################`n
    Write-Host "THESE PAGES ARE MISSING:`n"
    $missing_page
}

if($missing_section){
    Write-Host `n`################`n
    Write-Host "THESE PAGES DO NOT HAVE A CWE SECTION:`n"  
    $missing_section
}

if($added_cwe){
    Write-Host `n`################`n
    Write-Host "HERE IS WHAT WAS ADDED:`n"
    $added_cwe 
}
  
