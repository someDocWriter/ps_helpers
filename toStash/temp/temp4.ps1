<# Go into CERT-C catalog, grab names of checkers. For each checker name, go to ref file,
verify that there is an CERT-C section, grab all the CERT-C ids in that section. Make a list of all
CERT-C ids mapped to that particular checker in the catalog. Compare the two lists. 
Edit file if there are discrepancies #>

."C:\Users\nbenatma\Desktop\xml_scripts\include\start.ps1"

# Path to CERT-CPP catalog
Set-Variable catalogs \\mathworks\devel\jobarchive\Bpolyspace_core\latest_pass\matlab\polyspace\src\shared\definitions\catalogs\;
[xml]$cert_book=Get-Content $catalogs\cert_cpp_catalog.xml
# Path to list of CERT CPP rules URL:
Set-Variable CERT_rule_url \\mathworks\Public\Nadjib_Benatmane\scripts\BugFinder_checker\CERT_CPP_rules_url.txt
$rule=Get-Content $CERT_rule_url
# Path to list of CERT recommendationss URL:
#Set-Variable CERT_recommendation_url \\mathworks\Public\Nadjib_Benatmane\scripts\BugFinder_checker\CERT_recommendations_url.txt
#$recommendation=Get-Content $CERT_recommendation_url

# Get list of checkers nodes from catalog
$checkers_node=$cert_book.SelectNodes("//mapping[@reference='defects']")

$checker_names=$checkers_node.ids.split(" ")
$checker_names=$checker_names.tolower() | select -Unique 

$total=$checker_names.count

$missing_page=@()
$missing_section=@()
$added_cert_cpp=@()

 foreach($j in $checker_names){
    
    $current=$checker_names.IndexOf($j)+1
    
   # Write-host "`rChecking $current of $total`: " -NoNewline
        
        $j=$j.tolower().trim()
         if (Test-Path $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\check_$j.xml){ #test if file path is correct
            
            $file=(Select-Xml -path $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\check_$j.xml -XPath /).Node #create xml object
            $cert_text_cpp=$file.SelectSingleNode("//ns:member//ns:emphasis[text()='CERT C++ ID:']", $ns).parentnode

            if(-not($cert_text_cpp)){
                       
                #$missing_section+="CERT-CPP section missing for check_$j.xml `n"

                $cert_catalog_ids_cpp=@()
                $count=0
                foreach ($k in $checkers_node.ids){
                
                foreach($l in $k.split(" ")){
                    
                    if($l -eq $j){
                        if (-not( $checkers_node[$count].parentnode.replaced_by)){
                            $cert_catalog_ids_cpp+=$checkers_node[$count].ParentNode.id
                        }

                    }
                }
                $count++
             }

                cd $sandbox
                p4 edit $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\check_$j.xml | Out-Null

                


                $cert_cpp_replace=$file.CreateElement('member', "http://docbook.org/ns/docbook")
                $emphasis=$file.Createelement('emphasis', "http://docbook.org/ns/docbook")
                $emphasis.Attributes.Append($file.CreateAttribute('role')) | Out-Null
                $emphasis.role='bold'
                $emphasis.innertext='CERT C++ ID:'
                $cert_cpp_replace.AppendChild($emphasis) | Out-Null

                $cert_catalog_ids_cpp=$cert_catalog_ids_cpp | sort
                Write-host `n
                $cert_catalog_ids_cpp
                $cert_catalog_ids_cpp.count

               for ($count=0; $count -lt $cert_catalog_ids_cpp.count; $count++){
                    
                    if($cert_catalog_ids_cpp.count -eq 1){ $name=$cert_catalog_ids_cpp}
                    else{ $name=$cert_catalog_ids_cpp[$count]}

                    $link_cert_cpp=$file.CreateElement('link', "http://docbook.org/ns/docbook" );
                    $link_cert_cpp.attributes.append($file.CreateAttribute('xlink','href',"http://www.w3.org/1999/xlink")) | Out-Null
                    $cert_cpp_replace.AppendChild($link_cert_cpp) | Out-Null
                    if($rule.IndexOf($name) -ge 0){
                        $link_href=$rule[$rule.IndexOf($name)+1]
                    }
                   # else{
                   #     $link_href=$recommendation[$recommendation.IndexOf($cert_catalog_ids_cpp[$count])+1]
                   # }

                    if ($count -eq 0){
                        $cert_cpp_replace.link.href="$link_href";
                        $cert_cpp_replace.link.innertext=$name;
                        $cert_cpp_replace.InsertBefore($file.CreateTextNode(" "), $link_cert_cpp) | Out-Null
                        $added_cert_cpp_rule=$name;
                        $added_cert_cpp+="link to CERT CPP $added_cert_cpp_rule added to check_$j.xml"
                    }
                    else {
                        $cert_cpp_replace.link[$count].href="$link_href";
                        $cert_cpp_replace.link[$count].innertext=$cert_catalog_ids_cpp[$count];
                        $cert_cpp_replace.Insertbefore($($file.CreateTextNode(", ")), $cert_cpp_replace.link[-1]) | Out-Null
                        $added_cert_cpp_rule=$cert_catalog_ids_cpp[$count];
                        $added_cert_cpp+="link CERT CPP $added_cert_cpp_rule added to check_$j.xml"
                
                    }    
                
                } 

                $last_member=$file.SelectSingleNode("//ns:member//ns:emphasis[text()='ISO/IEC TS 17961 ID:']", $ns).parentnode
                if($last_member){
                    $last_member.ParentNode.Insertbefore($cert_cpp_replace, $last_member) | Out-Null
                    
                }
                else{
                    $file.SelectSingleNode("//ns:member//ns:emphasis[text()='Group:']", $ns).parentnode.parentnode.AppendChild($cert_cpp_replace) | out-null
                
                }

                #$cert_text_cpp.ParentNode.InsertAfter($cert_cpp_replace, $cert_text_cpp) | Out-Null
                #$cert_text_cpp.ParentNode.RemoveChild($cert_text_cpp) | Out-Null

                $utf8WithoutBom = New-Object System.Text.UTF8Encoding($false)
                $saveParam = New-Object System.IO.StreamWriter("$sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\check_$j.xml", $false, $utf8WithoutBom)

                $file.Save($saveParam)

                $saveParam.Close()             
                
                }   
             
                
                #continue
            }

            <#$cert_ids_cpp_long_cpp=@()
            if ($cert_text_cpp.link.innertext){
                $cert_ids_cpp_long_cpp+=$cert_text_cpp.link.innertext}

            if ($cert_text_cpp."#text"){ 
                  $cert_ids_cpp_long_cpp+=$cert_text_cpp."#text"}

            $cert_ids_cpp=@()
            foreach ($entry in $cert_ids_cpp_long_cpp.split(",").trim()){
                if($entry){
                    $cert_ids_cpp+=$entry}
                    }


            $cert_catalog_ids_cpp=@()
            $count=0
            foreach ($k in $checkers_node.ids){
                
                foreach($l in $k.split(" ")){
                    
                    if($l -eq $j){
                        if (-not( $checkers_node[$count].parentnode.replaced_by)){
                            $cert_catalog_ids_cpp+=$checkers_node[$count].ParentNode.id
                        }

                    }
                }
                $count++
             }   #> 
        

            else { $missing_page+=" ref page for $j is missing! `n" }
            #Write-Host $j, $cert_ids_cpp, $cert_catalog_ids_cpp
            #$discrepancy=(Compare-Object $cert_ids_cpp $cert_catalog_ids_cpp).inputObject
           <# if ($discrepancy) {
                
                cd $sandbox
                p4 edit $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\check_$j.xml | Out-Null

                $cert_cpp_replace=$file.CreateElement('member', "http://docbook.org/ns/docbook")
                $emphasis=$file.Createelement('emphasis', "http://docbook.org/ns/docbook")
                $emphasis.Attributes.Append($file.CreateAttribute('role')) | Out-Null
                $emphasis.role='bold'
                $emphasis.innertext='CERT C ID:'
                $cert_cpp_replace.AppendChild($emphasis) | Out-Null

                $cert_catalog_ids_cpp=$cert_catalog_ids_cpp | sort

               for ($count=0; $count -lt $cert_catalog_ids_cpp.count; $count++){

                    $link_cert_cpp=$file.CreateElement('link', "http://docbook.org/ns/docbook" );
                    $link_cert_cpp.attributes.append($file.CreateAttribute('xlink','href',"http://www.w3.org/1999/xlink")) | Out-Null
                    $cert_cpp_replace.AppendChild($link_cert_cpp) | Out-Null
                    if($rule.IndexOf($cert_catalog_ids_cpp[$count]) -ge 0){
                        $link_href=$rule[$rule.IndexOf($cert_catalog_ids_cpp[$count])+1]
                    }
                    else{
                        $link_href=$recommendation[$recommendation.IndexOf($cert_catalog_ids_cpp[$count])+1]
                    }

                    if ($count -eq 0){
                        $cert_cpp_replace.link.href="$link_href";
                        $cert_cpp_replace.link.innertext=$cert_catalog_ids_cpp[$count];
                        $cert_cpp_replace.InsertBefore($file.CreateTextNode(" "), $link_cert_cpp) | Out-Null
                        $added_cert_cpp_rule=$cert_catalog_ids_cpp[$count];
                        $added_cert_cpp+="link to CWE $added_cert_cpp_rule added to check_$j.xml"
                    }
                    else {
                        $cert_cpp_replace.link[$count].href="$link_href";
                        $cert_cpp_replace.link[$count].innertext=$cert_catalog_ids_cpp[$count];
                        $cert_cpp_replace.Insertbefore($($file.CreateTextNode(", ")), $cert_cpp_replace.link[-1]) | Out-Null
                        $added_cert_cpp_rule=$cert_catalog_ids_cpp[$count];
                        $added_cert_cpp+="link to CWE $added_cert_cpp_rule added to check_$j.xml"
                
                    }    
                
                } 

                $cert_text_cpp.ParentNode.InsertAfter($cert_cpp_replace, $cert_text_cpp) | Out-Null
                $cert_text_cpp.ParentNode.RemoveChild($cert_text_cpp) | Out-Null

                $utf8WithoutBom = New-Object System.Text.UTF8Encoding($false)
                $saveParam = New-Object System.IO.StreamWriter("$sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\check_$j.xml", $false, $utf8WithoutBom)

                $file.Save($saveParam)

                $saveParam.Close()             
                
                } #>        
        
        }

if($missing_page){
    Write-Host `n `################`n
    Write-Host "THESE PAGES ARE MISSING:`n"
    $missing_page
}

if($missing_section){
    Write-Host `n`################`n
    Write-Host "THESE PAGES DO NOT HAVE A CERT SECTION:`n"  
    $missing_section
}

if($added_cert_cpp){
    Write-Host `n`################`n
    Write-Host "HERE IS WHAT WAS ADDED:`n"
    $added_cert_cpp 
}
  