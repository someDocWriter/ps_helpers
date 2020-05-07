."H:\xml_script\include\start.ps1"

$file_path="$sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\coding_rules"

$autosar_chapter=(Select-Xml -path $file_path\ch_autosar_cpp_14.xml -XPath /).Node

$files=( dir $file_path\autosar_cpp14\*.xml)

foreach($file in ($files.name |sort )){


    if(-not($autosar_chapter.SelectSingleNode("//xi:include[contains(@href, '$file')]",$ns))){
        $file
    
        $xinclude=new_elem 'xi:include' $autosar_chapter
                
        $xinclude.SetAttribute('xmlns:xi',$doc_center.DocumentElement.xi)
        $xinclude_path_href="autosar_cpp14/$file"
        $xinclude.href=$xinclude_path_href

        $fallback=new_elem 'xi:fallback' $autosar_chapter
        $fallback.AppendChild($autosar_chapter.CreateComment("Fallback for $xinclude_path_href")) | Out-Null

        $xinclude.AppendChild($fallback) | out-null

        $autosar_chapter.chapter.AppendChild($xinclude) | Out-Null
    }
   
}


p4 edit $file_path\ch_autosar_cpp_14.xml
save_noBOM $file_path\ch_autosar_cpp_14.xml $autosar_chapter







