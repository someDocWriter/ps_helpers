<#
For all autosa
#>


."\\mathworks\Public\Nadjib_Benatmane\scripts\include\start.ps1"


$path_to_parse="$sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\coding_rules\autosar_cpp14"
$files=(dir $path_to_parse\*.xml)


foreach($file in $files.name){


    $xml=( Select-Xml -Path $path_to_parse\$file -XPath / ).Node;
    p4 edit $path_to_parse\$file

    $refsect1s=$xml.SelectNodes("//ns:refsect1", $ns)
    #$xml.refentry.refnamediv.refname
    foreach($refsect1 in $refsect1s){
        $role=$refsect1.title.innertext
        if(-not($role)) { $role=$refsect1.title}
        $role=$role.replace(" ","").tolower()
        $refsect1.SetAttribute('role',$role)
    
    }
    save_noBom $path_to_parse\$file $xml
}