<# These scripts were written to parse specific files looking for a strings and changing them to upper case #>


### Go through every checker file in the bugfinder/ref/checks directory, and change the command line to upper case in the results information section at the bottom of the page.
# define path to sandbox

Set-Variable user $env:USERNAME
Set-Variable sandbox_path \\mathworks\devel\sbs\21\$user.sandbox\matlab\doc\src\toolbox

<#### Go through every checker file in the bugfinder/ref/checks directory, 
and change the command line to upper case in the results information section 
at the bottom of the page. ########>

#Directory where all files are located
$files=dir \\mathworks\devel\sbs\21\$user.sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks


#Loop over returned file names
Foreach ($i in $files.name){
    
    #check that this is actually a file and not a directory
    if ((get-item $sandbox_path\bugfinder\ref\checks\$i) -is [System.IO.FileInfo]){
        
        #Create xml object
        $file=(Select-Xml -path $sandbox_path\bugfinder\ref\checks\$i -XPath /).Node


        Write-Host $i
        #find relevant ssection
        $section=$file.SelectSingleNode('//*[@role="checkinformation"]')
        
        #find member in the section that matches 'Command-Line', and grab returned text
        #This is necessary because text with extra blank space is not recognzied by indexOF
        $text=$section.simplelist.member.emphasis.'#text' -match 'Command-Line'
        #find index of the member with command line
        $index_of_command=$section.simplelist.member.emphasis.'#text'.IndexOf($text[0])
        #change the text inside the literal tag to upper case
        $section.simplelist.member[$index_of_command].literal=$section.simplelist.member[$index_of_command].literal.ToUpper().trim()

        $file.Save("$sandbox_path\bugfinder\ref\checks\$i")
        }

    }


    <#Go to file bugfinder/ug/command_line.xml, find table of command lines,
    and change strings in second column to upper case #>

    #create xml object
    $file=(Select-Xml -path $sandbox_path\bugfinder\ug\command_line.xml -XPath /).Node
    #find relevant section
    $section=$file.SelectNodes('//*[@chunkname="command-line-syntax-to-enable-polyspace-defects"]')

    #determine how many entries are in the table
    $count=$section.para[1].informaltable.tgroup.tbody.row.count

    #loop over the number of entries. At each entry, change string inside literal tag in second column to upper case
    for ($i=0; $i -lt $count; $i++){
       $section.para[1].informaltable.tgroup.tbody.row[$i].entry[1].literal=$section.para[1].informaltable.tgroup.tbody.row[$i].entry[1].literal.toupper() 
       }
       $file.Save("$sandbox_path\bugfinder\ug\command_line.xml")




#######THis script grabs the names of all the checkers in the ISO catalog,
#######then it finds the corresponding ref file, and changes the ISO id
#######to lower case

#path to sandbox
Set-Variable user $env:USERNAME
Set-Variable sandbox_path \\mathworks\devel\sbs\21\$user.sandbox\matlab\doc\src\toolbox

# Path to ISO catalog
Set-Variable catalogs \\mathworks\devel\jobarchive\Bpolyspace_core\latest_pass\matlab\polyspace\src\shared\definitions\catalogs\;
[xml]$iso_book=Get-Content $catalogs\iso-17961_catalog.xml

# Get list of checkers nodes from catalog
$checkers_node=$iso_book.SelectNodes("//mapping[@reference='defects']")

#Get checker names, then remove duplicates

$checker_names=$checkers_node.ids.split(" ")
$checker_names=$checker_names.tolower() | select -Unique 

#get list of iso IDs
$iso_ids=$checkers.parentNode.id

Foreach($i in $checker_names) {
    
    $i=$i.trim()
    if (Test-Path $sandbox_path\bugfinder\ref\checks\check_$i.xml){ #test if file path is correct
        $file=(Select-Xml -path $sandbox_path\bugfinder\ref\checks\check_$i.xml -XPath /).Node #create xml object
         $section=$file.SelectSingleNode('//*[@role="checkinformation"]') #go to relevant section
         $text=$section.simplelist.member.emphasis.'#text' -match 'ISO' #find member that contains ISO information
         if ($text.length -eq 0) {  
            Write-Host $i.toupper() #if no ISO member, go on to next checker name. This should not happen
             continue
             }
         $index_of_iso=$section.simplelist.member.emphasis.'#text'.IndexOf($text[0]) #get index of member in section
         $iso_ids=$section.simplelist.member[$index_of_iso].literal
         #Write-Host $i.ToUpper()
         if ($iso_ids.count -eq 1) { #if there is only one ISO id, change it to upper
            $section.simplelist.member[$index_of_iso].literal=$section.simplelist.member[$index_of_iso].literal.ToLower()
            #Write-Host $section.simplelist.member[$index_of_iso].literal
            }
        else { #if there are more than one ISO ids, change each one
            
            for($j=0; $j -lt $iso_ids.count; $j++){
                $section.simplelist.member[$index_of_iso].literal[$j]=$section.simplelist.member[$index_of_iso].literal[$j].tolower()
                #Write-Host $section.simplelist.member[$index_of_iso].literal[$j]
                }
            }
        $file.save("$sandbox_path\bugfinder\ref\checks\check_$i.xml") #save result
        

        }
        
    }



###############################
###############################
###############################
<# Ask the user to select a sandbox, grab relevant
namespace information from bugfinder assembly file in that sandbox.
For all checkers, select CWE section, if it exists and if there are
commas before the first link, check out file, replace commas by space,
and save. #> 


."C:\Users\nbenatma\Desktop\xml_scripts\start.ps1"

$files=(dir $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\*.xml)

$total=$files.count

foreach ($file in $files.name){

    $current_index=$files.name.IndexOf("$file")+1
    #Write-host "`rChecking file $current_index of $total" -NoNewline
    
    $file_xml=(Select-Xml -path $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\$file -XPath /).node
    $cwe_section=$file_xml.SelectSingleNode("//ns:member//ns:emphasis[text()='CWE ID:']", $ns)

    if($cwe_section){
        if($cwe_section.parentnode.link[0].PreviousSibling.value -match ","){
            p4 edit $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\$file

            $cwe_section.parentnode.ReplaceChild($file_xml.CreateTextNode(" "), $cwe_section.parentnode.link[0].PreviousSibling)



            $utf8WithoutBom = New-Object System.Text.UTF8Encoding($false)
            $saveParam = New-Object System.IO.StreamWriter("$sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\$file", $false, $utf8WithoutBom)
            $file_xml.Save($saveParam)
            $saveParam.Close()

            
        }
    }

}

###############################
###############################
###############################
<# This script is mostly for tables. Select a table, and in it select all <runtimecheck> elements
    If the parentnode of that element is not a para, create a <para> and append the <runtimecheck> 
    to it. This helps for scripting, and for compliance.#>


$table_xml = ( Select-Xml -Path $sandbox\matlab\doc\src\toolbox\bugfinder\ug\ch_configure_bug_finder_defect_checkers.xml -XPath / ).Node 

$bar=$table_xml.SelectNodes("//ns:section[@xml:id='bu4w2wi-1']//ns:runtimecheck", $ns)


foreach($result in $bar){




    if($result.parentnode.outerxml.substring(1,4) -ne 'para'){
    
        $para=$table_xml.createelement('para', "http://docbook.org/ns/docbook")
        $result.parentnode.insertbefore($para,$result)
        $para.AppendChild($result)
    
    }

}


$utf8WithoutBom = New-Object System.Text.UTF8Encoding($false)
$saveParam = New-Object System.IO.StreamWriter("$sandbox\matlab\doc\src\toolbox\bugfinder\ug\ch_configure_bug_finder_defect_checkers.xml", $false, $utf8WithoutBom)
$table_xml.Save($saveParam)
$saveParam.Close()


###############################
###############################
###############################
<# This script goes through all the checker ref pages 
and looks for two links in the related links section.
If the links are not there they are created and appended 
under the appropriate node. The ids of the links are 
hardcoded in the script
#>
."C:\Users\nbenatma\Desktop\xml_scripts\include\start.ps1"

function new_elem ($elem_name, $master_file) { <# createelement method requires a valid master_file (xml object) 
                                                    xml elements created from different master_files cannot
                                                    interact with each other (append...) #>

    
    $elem=$master_file.CreateElement($elem_name,"http://docbook.org/ns/docbook" );
    
    if($elem_name -eq 'runtimecheck'){

        $elem.Attributes.Append($master_file.CreateAttribute('xlink','href',"http://www.w3.org/1999/xlink")) | Out-Null
        $elem.Attributes.Append($master_file.CreateAttribute('xlink','role',"http://www.w3.org/1999/xlink")) | Out-Null 
        $elem.role="http://docbook.org/xlink/role/olink";       
    
    }
   
    if($elem_name -eq 'link'){
        $elem.Attributes.Append($master_file.CreateAttribute('xlink','href',"http://www.w3.org/1999/xlink")) | Out-Null
               
    }

    return $elem

}

$link_ids=@("bugfinder_ug#mw_020368fa-ea24-44c9-8b5d-77d3f5054446", "bugfinder_ug#mw_d4959023-d25e-430d-ac42-205965896719")

$files=(dir $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\check_*.xml)

foreach ($file in $files.name){

    $file_xml= ( Select-Xml -Path $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\$file -XPath / ).Node;

    foreach ($link_id in $link_ids){
    
        $link=$file_xml.SelectSingleNode("//ns:conceptsgroup/ns:link[@xlink:href='$link_id']", $ns)
        if($link.name.Length -eq 0){
            
            $perm_link=new_elem 'link' $file_xml 
            $perm_link.Attributes.Append($file_xml.CreateAttribute('xlink','role',"http://www.w3.org/1999/xlink")) | Out-Null 
            $perm_link.role="http://docbook.org/xlink/role/olink";  
            $perm_link.href="$link_id"

            $conceptsgroup=$file_xml.SelectSingleNode("//ns:conceptsgroup", $ns)

            if($conceptsgroup.name.Length -eq 0){

                $conceptsgroup=new_elem 'conceptsgroup' $file_xml
            
                }
            $conceptsgroup.AppendChild($perm_link) | Out-Null 

            $relatedlinks=$file_xml.SelectSingleNode("//ns:relatedlinks", $ns)
            if($relatedlinks.name.Length -eq 0) {
            
                $relatedlinks=new_elem 'relatedlinks' $file_xml
                $relatedlinks.appendchild($conceptsgroup) | Out-Null 
                $file_xml.refentry.appendchild($relatedlinks) | Out-Null 
            }

            if($relatedlinks.conceptsgroup.name.length -eq 0){
            
                $relatedlinks.AppendChild($conceptsgroup)
            }
                        
            p4 edit $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\$file
            $utf8WithoutBom = New-Object System.Text.UTF8Encoding($false)
            $saveParam = New-Object System.IO.StreamWriter("$sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\$file", $false, $utf8WithoutBom)
            $file_xml.Save($saveParam)
            $saveParam.Close()
        }
    } 
}



###############################
###############################
###############################
<# This script finds all the <link> elements in a table
and replaces them with <runtimecheck> elements
the innertext of the runtimecheck comes from the role
attribute of the <link>
 
#>

."C:\Users\nbenatma\Desktop\xml_scripts\start.ps1"


$table_xml= ( Select-Xml -Path w:\37\nbenatma.BR2018ad.j796199\matlab\doc\src\toolbox\shareddoc\polyspace\ug\review\ch_fix_or_comment_results.xml -XPath / ).Node

function new_elem ($elem_name, $master_file) { <# createelement method requires a valid master_file (xml object) 
                                                    xml elements created from different master_files cannot
                                                    interact with each other (append...) #>

    
    $elem=$master_file.CreateElement($elem_name,"http://docbook.org/ns/docbook" );
    
    if($elem_name -eq 'runtimecheck'){

        $elem.Attributes.Append($master_file.CreateAttribute('xlink','href',"http://www.w3.org/1999/xlink")) | Out-Null
        $elem.Attributes.Append($master_file.CreateAttribute('xlink','role',"http://www.w3.org/1999/xlink")) | Out-Null 
        $elem.role="http://docbook.org/xlink/role/olink";       
    
    }
   
    if($elem_name -eq 'link'){
        $elem.Attributes.Append($master_file.CreateAttribute('xlink','href',"http://www.w3.org/1999/xlink")) | Out-Null
               
    }

    return $elem

}

$table=$table_xml.SelectNodes("//ns:section[@xml:id='bt_89pk']//ns:row//ns:link", $ns)

foreach ($link in $table){

    $href=$link.href
    $name=$link.role[1]
    $runtimecheck=new_elem runtimecheck $table_xml

    $runtimecheck.href=$href
    $runtimecheck.innertext=$name

    $link.ParentNode.InsertBefore($runtimecheck, $link)
    $link.ParentNode.RemoveChild($link)

}

p4 edit w:\37\nbenatma.BR2018ad.j796199\matlab\doc\src\toolbox\shareddoc\polyspace\ug\review\ch_fix_or_comment_results.xml


$utf8WithoutBom = New-Object System.Text.UTF8Encoding($false)
$saveParam = New-Object System.IO.StreamWriter("w:\37\nbenatma.BR2018ad.j796199\matlab\doc\src\toolbox\shareddoc\polyspace\ug\review\ch_fix_or_comment_results.xml", $false, $utf8WithoutBom)
$table_xml.Save($saveParam)
$saveParam.Close()



###############################
###############################
###############################
<# This loop grabs all check* files in codeprover/ref,
creates xml object, and selects the acronym of the rte check.
then writes it to a text file along with the path of the ref page.
This is because unlike bugfinder pages, the name of the ref page does not 
match the rte acronym.
 
#>



foreach ($path in (dir check*).name){ [xml]$foo=get-content $path
$acronym=$foo.SelectSingleNode("//ns:emphasis[text()='Acronym:']", $ns).NextSibling.InnerText
$acronym >> C:\users\nbenatma\Desktop\rte_list.txt
$path >> C:\Users\nbenatma\Desktop\rte_list.txt
 Write-Host $acronym maps to $path
}



[xml]$cwe = get-content //mathworks/devel/jobarchive/Bpolyspace_mbd/latest_pass/matlab/polyspace/src/shared/definitions/catalogs/cwe_catalog.xml
[xml]$cwe_native = Get-Content //mathworks/devel/jobarchive/Bpolyspace_mbd/latest_pass/matlab/polyspace/src/shared/definitions/catalogs/cwe_native_catalog.xml

$total_mapped=$cwe.SelectNodes("//check[.//mapping]").count
$total_native_mapped=$cwe_native.SelectNodes("//check[.//mapping]").count
$native_658_mapped=$cwe_native.SelectNodes("//check[@view-658 and .//mapping]").id
$native_659_mapped=$cwe_native.SelectNodes("//check[@view-659 and .//mapping]").id

write-host Total mapped cwe rules $total_mapped `(R2022b`)
Write-Host Total native cwe rules supported $total_native_mapped `(R2023a`)

Write-host `nnumber of natively supported 658 rules is $native_658_mapped.count `(R2023a`)
Write-host number of natively supported 659 rules is $native_659_mapped.count `(R2023a`)

$count_659=0
foreach ($id in $native_659_mapped) { 
    $id = "CWE-" + $id
    
    if ($cwe.SelectSingleNode("//check[@id='$id' and .//mapping]").outerxml.length) { 
        $count_659++ 
    } 
}

$count_658=0
foreach ($id in $native_658_mapped) { 
    $id = "CWE-" + $id
    
    if ($cwe.SelectSingleNode("//check[@id='$id' and .//mapping]").outerxml.length) { 
        $count_658++ 
    } 
}

write-host Total mapped cwe rules $total_mapped `(R2022b`)
Write-Host Total native cwe rules supported $total_native_mapped `(R2023a`)
Write-host `nnumber of mapped 658 rules is $count_658 `(R2022b`)
Write-host number of natively supported 658 rules is $native_658_mapped.count `(R2023a`)
Write-host `nnumber of mapped 659 rules is $count_659 `(R2022b`)
Write-host number of natively supported 659 rules is $native_659_mapped.count `(R2023a`)

