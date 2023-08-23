."C:\Users\nbenatma\Desktop\xml_scripts\include\start.ps1"

Set-Variable savepath $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\internal
Set-Variable file_path $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks


$files=dir $file_path\*.xml

foreach($file in $files.name){

    $file_xml=(Select-Xml -path $file_path\$file -XPath /).Node
    

    
   # $examples=$file_xml.selectsinglenode("//ns:refsect1[ns:title[text()='Examples']]", $ns)
    $examples=$file_xml.SelectNodes("//ns:refsect1[ns:title[text()='Examples']]", $ns).refsect2
    
    
    $xinclude_path= $file.substring(6,$file.length-10).toupper()

    if($examples){

        $checkout=0
        $ex_count=1
        
        foreach($example in $examples){
            if(-not($checkout)){
                p4 edit $file_path\$file | Out-Null
                $checkout+=1;            
        
            }

            
            $xinclude_file=$xinclude_path+"_"+$ex_count
            $xinclude_file=$xinclude_file.tolower()
            $xinclude_file="$xinclude_file.xml"
            $ex_count+=1
            if(test-path $savepath\$xinclude_path\$xinclude_file){
                write-host $savepath\$xinclude_path\$xinclude_file already exists
                continue
            }
            $xinclude_file=$xinclude_file.replace(" ","_")

            [xml]$doc=New-Object System.Xml.XmlDocument
            $declaration=$doc.CreateXmlDeclaration("1.0","UTF-8",$null)
            $doc.AppendChild($declaration) | Out-Null
        

            $refsect2=new_elem "refsect2" $doc

            $refsect2.SetAttribute('xmlns:xi',$doc_center.DocumentElement.xi)
            $refsect2.SetAttribute('xmlns:xlink',$doc_center.DocumentElement.xlink)
            $refsect2.SetAttribute('xmlns:mw',$doc_center.DocumentElement.mw)
            $refsect2.SetAttribute('version',$doc_center.DocumentElement.version)
            $refsect2.SetAttribute('role','examples')

            $refsect2.innerxml=$example.innerxml
        
            $doc.AppendChild($refsect2) | Out-Null

            if (-not(test-path $savepath\$xinclude_path)){ mkdir $savepath\$xinclude_path} 
        #$xinclude_file=$file.replace("check_", "")
            save_noBOM $savepath\$xinclude_path\$xinclude_file $doc

            $xinclude=new_elem 'xi:include' $file_xml
                
            $xinclude.SetAttribute('xmlns:xi',$doc_center.DocumentElement.xi)
            $xinclude_path_href="../../../shareddoc/polyspace/ref/internal/$xinclude_path/$xinclude_file"
            $xinclude.href=$xinclude_path_href

            $fallback=new_elem 'xi:fallback' $file_xml
            $fallback.AppendChild($file_xml.CreateComment("Fallback for $xinclude_path_href")) | Out-Null

            $xinclude.AppendChild($fallback) | out-null


            $example.parentnode.InsertBefore($xinclude, $example)
            $example.ParentNode.RemoveChild($example)

            save_noBOM $file_path\$file $file_xml
                    
        }
           
    }
    else{
    
    write-host $file has no Examples section
    }






}


