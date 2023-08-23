<#
This script got the through all the check_*.xml files in bugfinder/ref/checks
and for each one checks if it is already included under the right group module
in the assembly file. If its not, the link to the checker is inserted.

Not using this script now because some classifications in the assembly file are not
systematic. For example, the way Security defects are grouped. So not using this.


polyspace_bug_finder_access
#>


."H:\xml_script\include\start.ps1"

Set-Variable doc_center_path $sandbox\matlab\doc\src\toolbox\bugfinder\doc_center\bugfinder_doc_center.xml
Set-Variable access_doc_center_path $sandbox\matlab\doc\src\toolbox\polyspace_bug_finder_access\doc_center\polyspace_bug_finder_access_doc_center.xml
Set-Variable bf_checkers_dir $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\checks\bugfinder\


#p4 edit $doc_center_path
$file_xml = get_xml $doc_center_path 
$access_file_xml = get_xml $access_doc_center_path 

$checkout=0
$access_checkout=0

$files=(dir $bf_checkers_dir\*.xml)

$count=$files.count

foreach ($file in $files.name){

    [xml]$defect_xml=get-content $bf_checkers_dir\$file

    $defect_href="bugfinder_ref#"+$defect_xml.refentry.id
    $access_defect_href="polyspace_bug_finder_access_ref#"+$defect_xml.refentry.id
    $defect_longname=$defect_xml.refentry.refnamediv.refname


    $chunkname=$defect_xml.SelectSingleNode("//ns:emphasis[text()='Group:']", $ns).nextsibling.innertext.trim().tolower()
    $chunkname=$chunkname.replace(" ", "-")
    $doc_center_defect_section=$file_xml.xml.SelectNodes("//ns:module[contains(@chunkname,'$chunkname')]//ns:runtimecheck", $ns)
    $access_doc_center_defect_section=$access_file_xml.xml.SelectNodes("//ns:module[contains(@chunkname,'$chunkname')]//ns:runtimecheck", $ns)

    if($doc_center_defect_section.href -notcontains $defect_href){
        
        if($checkout -eq 0){
            p4 edit $doc_center_path
            $checkout+=1
        }

        $runtimecheck=new_elem 'runtimecheck' $file_xml.xml
        $runtimecheck.href=$defect_href
        $runtimecheck.InnerText=$defect_longname

        
        $index=list_sort $doc_center_defect_section.innertext $defect_longname

        if ($index -lt $doc_center_defect_section.innertext.count){
            
            $insert_name=$doc_center_defect_section.innertext[$index]
        
            $insert_location=$file_xml.xml.SelectSingleNode("//ns:module[contains(@chunkname,'$chunkname')]//ns:runtimecheck[text()='$insert_name']", $ns)

            $insert_location.parentnode.insertbefore($runtimecheck, $insert_location)
        }
        write-host Added $chunkname defect $defect_longname to BF assembly file
    
    }
    if($access_doc_center_defect_section.href -notcontains $access_defect_href){
        
        if($access_checkout -eq 0){
            p4 edit $access_doc_center_path
            $access_checkout+=1
        }

        $runtimecheck=new_elem 'runtimecheck' $access_file_xml.xml
        $runtimecheck.href=$access_defect_href
        $runtimecheck.InnerText=$defect_longname

        
        $index=list_sort $access_doc_center_defect_section.innertext $defect_longname

        if ($index -lt $access_doc_center_defect_section.innertext.count){
            
            $insert_name=$access_doc_center_defect_section.innertext[$index]
        
            $insert_location=$access_file_xml.xml.SelectSingleNode("//ns:module[contains(@chunkname,'$chunkname')]//ns:runtimecheck[text()='$insert_name']", $ns)

            $insert_location.parentnode.insertbefore($runtimecheck, $insert_location)
        }
        write-host Added $chunkname defect $defect_longname to BF Access assembly file
    
    }

}

if($checkout -ne 0) { save_noBOM $doc_center_path $file_xml.xml }
if($access_checkout -ne 0) { save_noBOM $access_doc_center_path $access_file_xml.xml }



