."H:\xml_script\include\start.ps1"

$doc_center="W:\21\nbenatma.infra\matlab\doc\src\toolbox\bugfinder\doc_center\bugfinder_doc_center.xml"

$doc_center_xml=get_xml $doc_center
$module=$doc_center_xml.selectsinglenode("//ns:module[@xml:id='mw_219151e2-0a65-4921-a475-d0f7a2d07478']", $ns)

$root="$sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\coding_rules\cert_cpp"

foreach($id in $list | sort){

    $test_id=("cert_cpp_$id").tolower()

    $test_path="$root\$test_id.xml"
    $test_path
    
    if(test-path $test_path){
        [xml]$xml=Get-Content $test_path
        
        $autosar_title="CERT C++: $id"
        $desktop_link=new_elem 'runtimecheck' $doc_center_xml
        $link_path=$xml.refentry.id
        $link_path="bugfinder_ref#"+$link_path
        $desktop_link.href=$link_path
        $desktop_link.innertext=$autosar_title
    
        $module.AppendChild($desktop_link) | out-null
    }
    else{
        write-host ERROR: $id not found
    }

}

save_noBOM $doc_center $doc_center_xml

<# cd w:\21\nbenatma.infra\matlab\doc\src\toolbox\shareddoc\polyspace\ref\coding_rules\autosar_cpp14\deferred\

$files=dir *

foreach($file in $files){

    $xml=get_xml $file
    $introduced=$xml.selectsinglenode("//ns:releaseinfo", $ns)
    p4 edit $file
    $introduced.SetAttribute("introduced", "R2021a")
    save_noBOM $file $xml
}
 #>


#$module_id="mw_219151e2-0a65-4921-a475-d0f7a2d07478"