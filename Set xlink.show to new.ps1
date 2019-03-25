#Select a sandbox for current user in \\mathworks\devel\sbs\21
#Read bugfinder_ref_book.xml to get namespace information
#For all ref/checkers files, find all <link> tags, if link:href="http*"
#insert xlink:show attribute, and set value to "new"

."H:\xml_script\include\start.ps1"


$files=(dir $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\checks\bugfinder\check_*.xml)

foreach ($file in $files.name){

    

    $file_xml= get_xml $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\checks\bugfinder\$file

    $links=$file_xml.SelectNodes("//ns:link", $ns)
    $count=0
    for ($i=0; $i -lt $links.count; $i++){
    
        if ($links[$i].href -match "http*"){
           
            
            if (-not ($links[$i].show)){

                
            
                $links[$i].attributes.append($file_xml.CreateAttribute('xlink','show',"http://www.w3.org/1999/xlink"))
            }
            if ($links[$i].show -ne "new"){
                $links[$i].show="new"

                if($count -eq 0){ 
                    p4 edit $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\checks\bugfinder\$file
                    $count++
                }
                save_noBOM $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\checks\bugfinder\$file $file_xml

            }
            
        }
    }

    
    
}






 