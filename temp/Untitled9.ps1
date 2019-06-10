$misra_files=(dir $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\coding_rules\autosar_cpp14\*.xml)



foreach($misra_file in $misra_files){

    $xml=( Select-Xml -Path $misra_file -XPath / ).Node;

    $ids=$xml.SelectNodes("//ns:refsect1//*[@xml:id]",$ns)

    if($ids.count) {
        p4 edit $misra_file
        foreach($id in $ids){
            $id.removeattribute("xml:id")
        }
        save_noBOM $misra_file $xml
    
    }


}


set-location $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace
 
$path=Get-ChildItem -directory -recurse | Resolve-Path -Relative
$path=$path -replace "\.\\", ""

 foreach($bat in $path){
    if($bat -notmatch "internal") {
        $bat=$bat -replace "\\", "/"
        write-host `$`(wildcard `$`(MATLAB`)/doc/src/toolbox/shareddoc/polyspace/$bat/*`) \
    
    }
 
 }




 $misra_files=(dir $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\coding_rules\misra_cpp_2008\*.xml)

 foreach($misra_file in $misra_files){
 
    [xml]$xml=get-content $misra_file

    $ref1=$xml.SelectSingleNode("//ns:refsect1[@role='description']",$ns)

    if ($ref1.InnerText -match "MISRA | rule\s\d") {$misra_file.name} 

 
 }
