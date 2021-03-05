."H:\xml_script\include\start.ps1"

Set-Variable catalog_path \\mathworks\devel\jobarchive\Bpolyspace\latest_pass\matlab\polyspace\src\shared\definitions\catalogs



[xml]$internal_catalog_xml=get-content "$catalog_path\internal_checkers_catalog.xml"

$fast_internal_checkers=$internal_catalog_xml.SelectNodes("//check[@component='Compile']")

$catalogs=@(
"autosar_cpp14_catalog.xml",
"cert_catalog.xml",
"cert_cpp_catalog.xml",
"custom_rules_catalog.xml",
"defects_catalog.xml",
"iso-17961_catalog.xml",
"misra_ac_agc_catalog.xml",
"misra_c_2004_catalog.xml",
"misra_c_2012_catalog.xml",
"misra_cpp_2008_catalog.xml"
)


foreach($catalog in $catalogs){

    [xml]$xml=get-content $catalog_path\$catalog
    Write-host $catalog
    $count=0
    foreach($id in $fast_internal_checkers.id){
    
        if($xml.SelectNodes("//check[./mapping[@reference='internal' and contains(@ids,'$id')]]").id){
            $count+=1
        
        }
        
    
    }

    
     $count
}

[xml]$foo=get-content "W:\21\nbenatma.20b5\matlab\doc\src\toolbox\shareddoc\polyspace\ref\checks\bugfinder\check_bad_equal_equal_use.xml"
$foo.SelectSingleNode("//ns:emphasis[contains(.,'Default')]",$ns).nextsibling.innertext.trim()

[xml]$catalog=get-content //mathworks/devel/jobarchive/BR2020bd/latest_pass/matlab/polyspace/src/shared/definitions/catalogs/defects_catalog.xml
$list=$catalog.selectnodes("//check[@default_selection='Hand-Code' and not(@feature_off='true')]")
foreach($checker in $list){
    $file="$sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\checks\bugfinder\check_"+$checker.id.tolower()+".xml"
    $xml=get_xml $file
    $default=$xml.SelectSingleNode("//ns:emphasis[contains(.,'Default')]",$ns)
    p4 edit $file
    $default.NextSibling.InnerText=" On for handwritten code, off for generated code"
    save_noBOM $file $xml
}
W:\21\nbenatma.20b5\matlab\doc\src\toolbox\shareddoc\polyspace\ref\coding_rules\autosar_cpp14\autosar_cpp14_a0-1-1.xml

[xml]$autosar_catalog=Get-Content //mathworks/devel/jobarchive/Bpolyspace/latest_pass/matlab/polyspace/src/shared/definitions/catalogs/autosar_cpp14_catalog.xml

$categories=$autosar_catalog.SelectNodes("//*[@category]")
$statics=$autosar_catalog.SelectNodes("//*[@static_analysis]")

$catso=@()
$stato=@()

foreach($category in $categories){
    $catso+=$category.category
}
foreach($static in $statics){
    $stato+=$static.static_analysis
}

$catso | sort -Unique
$stato | sort -Unique

$files=Get-ChildItem $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\coding_rules\cert_cpp\*.xml

$cert_rule=Get-Content .\CERT_rules_url.txt
$cert_rec=Get-Content .\CERT_recommendations_url.txt
$urls=get-content .\CERT_CPP_rules_url.txt


foreach($file in $files){
    $xml=get_xml $file

    $link=$xml.SelectSingleNode("//ns:externalgroup/ns:link", $ns)
    if($link.innertext){
        $rule=$link.InnerText
      <#   if($xml.refentry.refnamediv.refname -match "Rec."){
            $index=$cert_rec.indexof($rule)
            $longurl=$cert_rec[$index+1];
            #write-host $rule is a rec.
        }
        else{
            $index=$cert_rule.indexof($rule)
            $longurl=$cert_rule[$index+1];
        } #>
        $index=$urls.indexof($rule)
        $longurl=$urls[$index+1];
        if($index -eq -1){Write-Host WARNING: URL for $rule not found}
        
         else{
            p4 edit $file
            $link.href="$longurl"
            save_noBOM $file $xml
        } 
    }
    else{
        write-host $file has no external link
    }

}


