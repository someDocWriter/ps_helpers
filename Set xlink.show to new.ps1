#Select a sandbox for current user in \\mathworks\devel\sbs\21
#Read bugfinder_ref_book.xml to get namespace information
#For all ref/checkers files, find all <link> tags, if link:href="http*"
#insert xlink:show attribute, and set value to "new"

."C:\Users\nbenatma\Desktop\xml_scripts\start.ps1"


$files=(dir $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\check_*.xml)

foreach ($file in $files.name){

    

    $file_xml= ( Select-Xml -Path $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\$file -XPath / ).Node;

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
                    p4 edit $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\$file
                    $count++
                }
                $utf8WithoutBom = New-Object System.Text.UTF8Encoding($false)
                $saveParam = New-Object System.IO.StreamWriter("$sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\$file", $false, $utf8WithoutBom)
                $file_xml.Save($saveParam)
                $saveParam.Close()
            }
            
        }
    }

    
    
}






 