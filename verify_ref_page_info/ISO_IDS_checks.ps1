<# Go into ISO catalog, grab names of checkers. For each checker name, go to ref file,
verify that there is an ISO section, grab all the iso ids in that section. Make a list of all
iso ids mapped to that particular checker in the catalog. Compare the two lists. 
Write a message if there are discrepancies #>




."C:\Users\nbenatma\Desktop\xml_scripts\include\start.ps1"
# Path to ISO catalog
Set-Variable catalogs \\mathworks\devel\jobarchive\Bpolyspace_core\latest_pass\matlab\polyspace\src\shared\definitions\catalogs\;
[xml]$iso_book=Get-Content $catalogs\iso-17961_catalog.xml

# Get list of checkers nodes from catalog
$checkers_node=$iso_book.SelectNodes("//mapping[@reference='defects']")

$checker_names=$checkers_node.ids.split(" ")
$checker_names=$checker_names.tolower() | select -Unique 

$total=$checker_names.count 

$missing_page=@()
$missing_section=@()
$added_iso=@()


 foreach($j in $checker_names){
        
        $j=$j.tolower().trim()
        
         if (Test-Path $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\check_$j.xml){ #test if file path is correct
            
            $file=(Select-Xml -path $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\check_$j.xml -XPath /).Node #create xml object
            $iso_text=$file.SelectSingleNode("//ns:member//ns:emphasis[text()='ISO/IEC TS 17961 ID:']", $ns).parentnode
           # $section=$file.SelectSingleNode('//*[@role="checkinformation"]') #go to relevant section
           # $iso_text=$section.simplelist.member.emphasis.'#text' -match 'ISO'
           
            if(-not($iso_text)){
                
                Write-Host ISO section missing for $j 
                continue

                }

           # $index_of_iso=$section.simplelist.member.emphasis.'#text'.IndexOf($iso_text[0]) #get index of member in section
            $iso_ids=@()
            $iso_ids+=$iso_text.literal
            #$iso_ids+=$section.simplelist.member[$index_of_iso].literal

            $iso_catalog_ids=@()
            $count=0
            foreach ($k in $checkers_node.ids){
                
                foreach($l in $k.split(" ")){
                    
                    if($l -eq $j){
                        
                        $iso_catalog_ids+=$checkers_node[$count].ParentNode.id

                        }
                    }
                
               $count++
              #
                }

            
            }

            else { Write-Host ref page for $j is missing! }

            $discrepancy=(Compare-Object $iso_ids $iso_catalog_ids).inputObject
            if ($discrepancy) { Write-host check ISO rule $discrepancy in ref_$j }

        
        
        }
<#foreach($i in $checkers_node){
    
    $iso_name=$i.ParentNode.id

    $checker_names = @()

    $checker_names+=$i.ids.split()

   (Compare-Object $q $q1).inputObject.count


    } #>