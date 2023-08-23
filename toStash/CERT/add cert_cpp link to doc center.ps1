."H:\xml_script\include\start.ps1"


Set-Variable doc_center_path $sandbox\matlab\doc\src\toolbox\bugfinder\doc_center\bugfinder_doc_center.xml
Set-Variable doc_center_path_access $sandbox\matlab\doc\src\toolbox\polyspace_bug_finder_access\doc_center\polyspace_bug_finder_access_doc_center.xml

$doc_center=get_xml $doc_center_path
$doc_center_access=get_xml $doc_center_path_access

$cert_module=$doc_center.SelectSingleNode("//ns:module[@xml:id='mw_10874d95-8fd0-47ca-8378-55b659645b4a']",$ns)
$cert_module_access=$doc_center_access.SelectSingleNode("//ns:module[@xml:id='mw_ff46a24c-5731-4c75-ad60-c32f86f55784']",$ns)

$path_to_parse="$sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\coding_rules\cert_cpp"
$files=(dir $path_to_parse\*.xml)

$checkout=$checkout_access=0

$total=$files.count
$count=1
foreach($file in $files.name){

    $count=progress_bar $count $total

    [xml]$xml=Get-Content $path_to_parse\$file

    $group=$xml.SelectSingleNode("//ns:member",$ns).LastChild.InnerText.trim()
    $group=$group.Substring(5) -replace "\n", "" -replace "\s+", " "
    $rule_name=$xml.refentry.refnamediv.refname
    $id=$xml.refentry.id

    $xml_id="bugfinder_ref#"+$id
    $xml_id_access="polyspace_bug_finder_access_ref#"+$id

    if(-not($cert_module.SelectSingleNode(".//ns:runtimecheck[@xlink:href='$xml_id']",$ns))){

        if($checkout -eq 0){
            p4 edit $doc_center_path
            $checkout+=1
        }
        $group_module=$cert_module.SelectSingleNode(".//ns:module[./ns:info/ns:title[contains(.,'$group')]]",$ns)
        if(-not($group_module.innerxml)){
    
            $group_module=new_elem 'module' $doc_center
            $group_module.setattribute('type','subgroup')
            $info=new_elem 'info'$doc_center
            $title=new_elem 'title' $doc_center
            $title.InnerText="$group"
            $info.appendchild($title) | out-null
            $group_module.appendchild($info) | out-null
            $cert_module.AppendChild($group_module) | out-null

        }
        $index=list_sort ($group_module.runtimecheck.innertext -replace "\n", "" -replace "\s+", " ") ($rule_name -replace "\s+", " ")
        $index
        $runtimecheck=new_elem 'runtimecheck' $doc_center
        $runtimecheck.href="$xml_id"
        $runtimecheck.InnerText="$rule_name"

        if ($index -eq 0) { $group_module.insertbefore($runtimecheck, $group_module.firstchild) | Out-Null}
        else{$group_module.insertbefore($runtimecheck, $group_module.runtimecheck[$index])| Out-Null}

        
        write-host Bug Finder: Adding $rule_name to $group module
    
    
    }
    if(-not($cert_module_access.SelectSingleNode(".//ns:runtimecheck[@xlink:href='$xml_id_access']",$ns))){

        if($checkout_access -eq 0){
            p4 edit $doc_center_path_access
            $checkout_access+=1
        }
        $group_module_access=$cert_module_access.SelectSingleNode(".//ns:module[./ns:info/ns:title[contains(.,'$group')]]",$ns)
        if(-not($group_module_access.innerxml)){
    
            $group_module_access=new_elem 'module' $doc_center_access
            $group_module_access.setattribute('type','subgroup')
            $info=new_elem 'info'$doc_center_access
            $title=new_elem 'title' $doc_center_access
            $title.InnerText="$group"
            $info.appendchild($title) | out-null
            $group_module_access.appendchild($info) | out-null
            $cert_module_access.AppendChild($group_module_access) | out-null

        }
        $index=list_sort ($group_module_access.runtimecheck.innertext -replace "\n", "" -replace " ", "") ($rule_name -replace " ", "")
        $index
        $runtimecheck=new_elem 'runtimecheck' $doc_center_access
        $runtimecheck.href="$xml_id_access"
        $runtimecheck.InnerText="$rule_name"

        if ($index -eq 0) { $group_module_access.insertbefore($runtimecheck, $group_module_access.firstchild) | Out-Null}
        else{$group_module_access.insertbefore($runtimecheck, $group_module_access.runtimecheck[$index])| Out-Null}

        write-host Bug Finder Access: Adding $rule_name to $group module
    
    
    }





}

if($checkout) { save_noBOM $doc_center_path $doc_center}
if($checkout_access) { save_noBOM $doc_center_path_access $doc_center_access}