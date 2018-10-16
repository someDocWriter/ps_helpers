<# Go into CERT-C catalog, grab names of checkers. For each checker name, go to ref file,
verify that there is an CERT-C section, grab all the CERT-C ids in that section. Make a list of all
CERT-C ids mapped to that particular checker in the catalog. Compare the two lists. 
Edit file if there are discrepancies #>

."C:\Users\nbenatma\Desktop\xml_scripts\include\start.ps1"

# Path to CERT-C catalog
Set-Variable catalogs \\mathworks\devel\jobarchive\Bpolyspace_core\latest_pass\matlab\polyspace\src\shared\definitions\catalogs\;
[xml]$cert_book=Get-Content $catalogs\cert_catalog.xml
# Path to list of CERT rules URL:
Set-Variable CERT_rule_url \\mathworks\Public\Nadjib_Benatmane\scripts\BugFinder_checker\CERT_rules_url.txt
$rule=Get-Content $CERT_rule_url
# Path to list of CERT recommendationss URL:
Set-Variable CERT_recommendation_url \\mathworks\Public\Nadjib_Benatmane\scripts\BugFinder_checker\CERT_recommendations_url.txt
$recommendation=Get-Content $CERT_recommendation_url

# Get list of checkers nodes from catalog
$checkers_node=$cert_book.SelectNodes("//check[not(@replcaed_by)]//mapping[@reference='defects']")

$checker_names=$checkers_node.ids.split(" ")
$checker_names=$checker_names.tolower() | select -Unique 

$total=$checker_names.count

$missing_page=@()
$missing_section=@()
$added_cert=@()

 foreach($j in $checker_names){
    
    $current=$checker_names.IndexOf($j)+1
    
   # Write-host "`rChecking $current of $total`: " -NoNewline
        
        $j=$j.tolower().trim()
         if (Test-Path $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\check_$j.xml){ #test if file path is correct
            
            $file=(Select-Xml -path $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\check_$j.xml -XPath /).Node #create xml object
            $cert_text=$file.SelectSingleNode("//ns:member//ns:emphasis[text()='CERT C ID:']", $ns).parentnode

            if(-not($cert_text)){
                       
                $missing_section+="CERT-C section missing for check_$j.xml `n"
                continue
            }

            $cert_ids_long=@()
            if ($cert_text.link.innertext){
                $cert_ids_long+=$cert_text.link.innertext}

            if ($cert_text."#text"){ 
                  $cert_ids_long+=$cert_text."#text"}

            $cert_ids=@()
            foreach ($entry in $cert_ids_long.split(",").trim()){
                if($entry){
                    $cert_ids+=$entry}
                    }


            $cert_catalog_ids=@()
            $count=0
            foreach ($k in $checkers_node.ids){
                
                foreach($l in $k.split(" ")){
                    
                    if($l -eq $j){
                        if (-not( $checkers_node[$count].parentnode.replaced_by)){
                            $cert_catalog_ids+=$checkers_node[$count].ParentNode.id
                        }

                    }
                }
                $count++
             }    
        }

            else { $missing_page+=" ref page for $j is missing! `n" }
            #Write-Host $j, $cert_ids, $cert_catalog_ids
            $discrepancy=(Compare-Object $cert_ids $cert_catalog_ids).inputObject
            if ($discrepancy) {
                
                cd $sandbox
                p4 edit $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\check_$j.xml | Out-Null

                $cert_replace=$file.CreateElement('member', "http://docbook.org/ns/docbook")
                $emphasis=$file.Createelement('emphasis', "http://docbook.org/ns/docbook")
                $emphasis.Attributes.Append($file.CreateAttribute('role')) | Out-Null
                $emphasis.role='bold'
                $emphasis.innertext='CERT C ID:'
                $cert_replace.AppendChild($emphasis) | Out-Null

                $cert_catalog_ids=$cert_catalog_ids | sort

               for ($count=0; $count -lt $cert_catalog_ids.count; $count++){

                    $link_cert=$file.CreateElement('link', "http://docbook.org/ns/docbook" );
                    $link_cert.attributes.append($file.CreateAttribute('xlink','href',"http://www.w3.org/1999/xlink")) | Out-Null
                    $cert_replace.AppendChild($link_cert) | Out-Null
                    if($rule.IndexOf($cert_catalog_ids[$count]) -ge 0){
                        $link_href=$rule[$rule.IndexOf($cert_catalog_ids[$count])+1]
                    }
                    else{
                        $link_href=$recommendation[$recommendation.IndexOf($cert_catalog_ids[$count])+1]
                    }

                    if ($count -eq 0){
                        $cert_replace.link.href="$link_href";
                        $cert_replace.link.innertext=$cert_catalog_ids[$count];
                        $cert_replace.InsertBefore($file.CreateTextNode(" "), $link_cert) | Out-Null
                        $added_cert_rule=$cert_catalog_ids[$count];
                        $added_cert+="link to CWE $added_cert_rule added to check_$j.xml"
                    }
                    else {
                        $cert_replace.link[$count].href="$link_href";
                        $cert_replace.link[$count].innertext=$cert_catalog_ids[$count];
                        $cert_replace.Insertbefore($($file.CreateTextNode(", ")), $cert_replace.link[-1]) | Out-Null
                        $added_cert_rule=$cert_catalog_ids[$count];
                        $added_cert+="link to CWE $added_cert_rule added to check_$j.xml"
                
                    }    
                
                } 

                $cert_text.ParentNode.InsertAfter($cert_replace, $cert_text) | Out-Null
                $cert_text.ParentNode.RemoveChild($cert_text) | Out-Null

                $utf8WithoutBom = New-Object System.Text.UTF8Encoding($false)
                $saveParam = New-Object System.IO.StreamWriter("$sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\check_$j.xml", $false, $utf8WithoutBom)

                $file.Save($saveParam)

                $saveParam.Close()             
                
                }         
        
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

if($added_cert){
    Write-Host `n`################`n
    Write-Host "HERE IS WHAT WAS ADDED:`n"
    $added_cert 
}
  