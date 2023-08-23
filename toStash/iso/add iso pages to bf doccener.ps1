."H:\xml_script\include\start.ps1"


$iso_module=$doc_center.SelectSingleNode("//ns:module[@xml:id='mw_9a7a0dcc-00f5-4bae-8de1-f6b8b371e2b8']",$ns)
$path_to_parse="$sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\coding_rules\iso_17961"
$files=(dir $path_to_parse\*.xml)

foreach($file in $files.name){

    [xml]$xml=Get-Content $path_to_parse\$file

    #$group=$xml.SelectSingleNode("//ns:member",$ns).LastChild.InnerText.trim()
    $rule_name=$xml.refentry.refnamediv.refname
    $id=$xml.refentry.id

    $xml_id="bugfinder_ref#"+$id
    if($iso_module.SelectSingleNode("//ns:runtimecheck[@xlink:href='$xml_id']",$ns)){continue}

    #$group_module=$doc_center.SelectSingleNode("//ns:module[@xml:id='mw_33eca642-abcc-498c-86a4-aa65d0da2e8f']//ns:module[./ns:info/ns:title[contains(.,'$group')]]",$ns)
    $group_module=1
    if(-not($group_module)){
    
        $group_module=new_elem 'module' $doc_center
        $group_module.setattribute('type','subgroup')
        $info=new_elem 'info'$doc_center
        $title=new_elem 'title' $doc_center
        $title.InnerText="$group"
        $info.appendchild($title) | out-null
        $group_module.appendchild($info) | out-null
        $autosar_module.AppendChild($group_module) | out-null

    }

    $runtimecheck=new_elem 'runtimecheck' $doc_center
    $runtimecheck.href="$xml_id"
    $runtimecheck.InnerText="$rule_name"

    $iso_module.appendchild($runtimecheck) |out-null


}

save_noBOM $sandbox\matlab\doc\src\toolbox\bugfinder\doc_center\bugfinder_doc_center.xml $doc_center