<#
This script got the through all the check_*.xml files in bugfinder/ref/checks
and for each one checks if it is already included under the right group module
in the assembly file. If its not, the link to the checker is inserted.

Not using this script now because some classifications in the assembly file are not
systematic. For example, the way Security defects are grouped. So not using this.



#>


."C:\Users\nbenatma\Desktop\xml_scripts\include\start.ps1"

p4 edit $sandbox\matlab\doc\src\toolbox\bugfinder\doc_center\bugfinder_doc_center.xml
$file_xml = ( Select-Xml -Path $sandbox\matlab\doc\src\toolbox\bugfinder\doc_center\bugfinder_doc_center.xml -XPath / ).Node 



$files=(dir $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\check_*.xml)

foreach ($file in $files.name){

    [xml]$defect_xml=get-content $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\$file

    $defect_href="bugfinder_ref#"+$defect_xml.refentry.id
    $defect_longname=$defect_xml.refentry.refnamediv.refname


    $chunkname=$defect_xml.SelectSingleNode("//ns:emphasis[text()='Group:']", $ns).nextsibling.innertext.trim().tolower()
    $chunkname=$chunkname.replace(" ", "-")
    $doc_center_defect_section=$file_xml.SelectNodes("//ns:module[contains(@chunkname,'$chunkname')]//ns:runtimecheck", $ns)

    if($doc_center_defect_section.href -notcontains $defect_href){
        write-host `n
        $chunkname
        $defect_longname
        $file
        write-host `n

        $runtimecheck=new_elem 'runtimecheck' $file_xml
        $runtimecheck.href=$defect_href
        $runtimecheck.InnerText=$defect_longname

        
        $index=list_sort $doc_center_defect_section.innertext $defect_longname

        if ($index -lt $doc_center_defect_section.innertext.count){
            
            $insert_name=$doc_center_defect_section.innertext[$index]
        
            $insert_location=$file_xml.SelectSingleNode("//ns:module[contains(@chunkname,'$chunkname')]//ns:runtimecheck[text()='$insert_name']", $ns)

            $insert_location.parentnode.insertbefore($runtimecheck, $insert_location)
        }
    
    }

}



$utf8WithoutBom = New-Object System.Text.UTF8Encoding($false)
$saveParam = New-Object System.IO.StreamWriter("$sandbox\matlab\doc\src\toolbox\bugfinder\doc_center\bugfinder_doc_center.xml ", $false, $utf8WithoutBom)
$file_xml.Save($saveParam)
$saveParam.Close()