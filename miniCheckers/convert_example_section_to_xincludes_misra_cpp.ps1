."C:\Users\nbenatma\Desktop\xml_scripts\include\start.ps1"

Set-Variable savepath $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\internal
Set-Variable file_path $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\coding_rules\misra_cpp_2008

$files=dir $file_path\*.xml

foreach($file in $files.name){

    $file_xml=(Select-Xml -path $file_path\$file -XPath /).Node
    

    
   # $examples=$file_xml.selectsinglenode("//ns:refsect1[ns:title[text()='Examples']]", $ns)
    $examples=$file_xml.SelectNodes("//ns:refsect1[ns:title[text()='Examples']]", $ns).refsect2
    
    
    $xinclude_path= $file.substring(0,$file.length-4).toupper()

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
                write-host $savepath\$xinclude_file already exists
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
            $xinclude_path_href="../../internal/$xinclude_path/$xinclude_file"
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

<#
$files=dir $file_path\*.xml

foreach($file in $files.name){

    $file_xml=(Select-Xml -path $file_path\$file -XPath /).Node
    

    $xinclude_file="intern_$file"
        if(test-path $savepath\$xinclude_file){
            write-host $savepath\$xinclude_file already exists
            continue
        }
    $examples=$file_xml.selectsinglenode("//ns:refsect1[ns:title[text()='Examples']]", $ns)

    if($examples){

        p4 edit $file_path\$file | Out-Null
        
        $xinclude_file="intern_$file"       

        [xml]$doc=New-Object System.Xml.XmlDocument
        $declaration=$doc.CreateXmlDeclaration("1.0","UTF-8",$null)
        $doc.AppendChild($declaration) | Out-Null
        

        $refsect1=new_elem "refsect1" $doc

        $refsect1.SetAttribute('xmlns:xi',$doc_center.DocumentElement.xi)
        $refsect1.SetAttribute('xmlns:xlink',$doc_center.DocumentElement.xlink)
        $refsect1.SetAttribute('xmlns:mw',$doc_center.DocumentElement.mw)
        $refsect1.SetAttribute('version',$doc_center.DocumentElement.version)
        $refsect1.SetAttribute('role','examples')

        $refsect1.innerxml=$examples.innerxml
        
        $doc.AppendChild($refsect1) | Out-Null

        if (-not(test-path $savepath)){ mkdir $savepath} 
        #$xinclude_file=$file.replace("check_", "")
        save_noBOM $savepath\$xinclude_file $doc

        $xinclude=new_elem 'xi:include' $file_xml
        
        $xinclude.SetAttribute('xmlns:xi',$doc_center.DocumentElement.xi)
        $xinclude_path="../../internal/$xinclude_file"
        $xinclude.href=$xinclude_path

        $fallback=new_elem 'xi:fallback' $file_xml
        $fallback.AppendChild($file_xml.CreateComment("Fallback for $xinclude_path")) | Out-Null

        $xinclude.AppendChild($fallback) | out-null


        $examples.parentnode.InsertBefore($xinclude, $examples)
        $examples.ParentNode.RemoveChild($examples)

        save_noBOM $file_path\$file $file_xml

        
    
    
    
    
    }
    else{
    
    write-host $file has no Examples section
    }






}
#>

<#

$file=(Select-Xml -path $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\check_alignment_change.xml -XPath /).Node

p4 edit $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\check_alignment_change.xml | Out-Null


$examples=$file.selectsinglenode("//ns:refsect1[ns:title[text()='Examples']]", $ns)

$refsect1=new_elem "refsect1" $doc

$refsect1.SetAttribute('xmlns:xi',$doc_center.DocumentElement.xi)
$refsect1.SetAttribute('xmlns:xlink',$doc_center.DocumentElement.xlink)
$refsect1.SetAttribute('xmlns:mw',$doc_center.DocumentElement.mw)
$refsect1.SetAttribute('version',$doc_center.DocumentElement.version)
$refsect1.SetAttribute('role','examples')

$refsect1.innerxml=$examples.innerxml





$doc.AppendChild($refsect1) | Out-Null


if (-not(test-path $savepath)){ mkdir $savepath} 

$utf8WithoutBom = New-Object System.Text.UTF8Encoding($false)
$saveParam = New-Object System.IO.StreamWriter("$savepath\trial.xml", $false, $utf8WithoutBom)
$doc.Save($saveParam)
$saveParam.Close()

$xinclude=new_elem 'xi:include' $file

$xinclude.SetAttribute('xmlns:xi',$doc_center.DocumentElement.xi)
$xinclude_path="../../../shareddoc/polyspace/ref/internal/trial.xml"
$xinclude.href=$xinclude_path
$xinclude.AppendChild($file.CreateComment("Fallback for $xinclude_path")) | Out-Null

$examples.parentnode.InsertBefore($xinclude, $examples)
$examples.ParentNode.RemoveChild($examples)


$utf8WithoutBom = New-Object System.Text.UTF8Encoding($false)
$saveParam = New-Object System.IO.StreamWriter("$sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\check_alignment_change.xml", $false, $utf8WithoutBom)
$file.Save($saveParam)
$saveParam.Close()


save_noBOM $savepath\trial3.xml $doc

#>