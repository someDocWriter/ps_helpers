."C:\Users\nbenatma\Desktop\xml_scripts\include\start.ps1"

$table_xml = ( Select-Xml -Path $sandbox\matlab\doc\src\toolbox\bugfinder\ug\ch_configure_bug_finder_defect_checkers.xml -XPath / ).Node 
 $table=$table_xml.Selectnodes("//ns:section[@xml:id='bu4w2wi-1']//ns:informaltable//ns:tbody/ns:row",$ns)

 $files=dir $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\*.xml


 foreach ($row in $table){
 
 if($row.entry[2]){
    $table_name=$row.entry[2].para.runtimecheck.innertext
    $table_name=$table_name.replace(" ", "").replace("`n", "")
    #$table_name
    $table_href=$row.entry[2].para.runtimecheck.href

    foreach($file in $files.name){

        [xml]$file_xml=get-content $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\$file
    
        $checker_href='bugfinder_ref#'+$file_xml.refentry.id
        $checker_longname=$file_xml.refentry.refnamediv.refname
        $checker_longname=$checker_longname.replace(" ", "")
        if($checker_href -eq $table_href){
        
            if($checker_longname -ne $table_name){
            
                write-host $checker_longname
                Write-Host $table_name
                write-host `n

            }
        
        }
    
    }
 }
 
 }