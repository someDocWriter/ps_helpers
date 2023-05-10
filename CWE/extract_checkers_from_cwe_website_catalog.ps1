##."H:\xml_script\include\start.ps1"

#Load Polyspace XML catalogs
[xml]$cwe_catalog=Get-Content \\mathworks\devel\jobarchive\BR2022ad\latest_pass\matlab\polyspace\src\shared\definitions\catalogs\cwe_catalog.xml
[xml]$checkers=Get-Content \\mathworks\devel\jobarchive\BR2022bd\latest_pass\matlab\polyspace\src\shared\definitions\catalogs\defects_catalog.xml
[xml]$checker_gui=get-content \\mathworks\devel\jobarchive\BR2022bd\latest_pass\matlab\resources\polyspace\en\gui\checks.xml


# Loda version 4.6 of cwe standard to extract CWE658 and 659.ids
[xml]$cwe=get-content "D:\R2022b\CWE\cwec_v4.6.xml\cwec_v4.6.xml"
#need namespace to parse xm
$ns=new-object System.Xml.XmlNamespaceManager($cwe.NameTable)
$ns.AddNamespace("ns",$cwe.DocumentElement.xmlns)

$cwe_658=$cwe.SelectNodes("//ns:Weakness[.//ns:Language[@Name='C']]", $ns)
$cwe_659=$cwe.SelectNodes("//ns:Weakness[.//ns:Language[@Name='C++']]", $ns)
$count=0
$list=@()
foreach($weakness in $cwe_659){
    $id="CWE-"+$weakness.ID
    $ps_map=$cwe_catalog.SelectSingleNode("//check[@id='$id' and .//mapping]")
    $mapped_checkers=""
    
    if($ps_map.mapping){
        $count++
        $map_array=@()
        foreach($element in $ps_map.mapping){
            $mapping=$element.ids.tolower()
           $gui_name=$checker_gui.SelectSingleNode("//entry[@key='$mapping']").innertext
           $map_array+=$gui_name
           
        }
        Foreach($gui_name in ($map_array) | sort){
            $mapped_checkers+="$gui_name"+"batata"
        
        }
        
    }
    $id=$weakness.ID
    $name=$weakness.name
   # "$id"+"`t"+"$name"+"`t"+"$mapped_checkers" >> 659_cwe.txt
}
$count

$v=@()
foreach($x in $b){
    $y=$x -split "`t"
    $v+=$y[7]+" "+$y[8]
}
$v | sort
$cwe_implemented_658=$cwe_native.SelectNodes("//check[@implemented='true' and @view-658='true']")
$cwe_implemented_659=$cwe_native.SelectNodes("//check[@implemented='true' and @view-659='true']")

$hash_658=@{}
foreach($rule in $cwe_implemented_659){
    #write-host "`###############"
    $id=$rule.id
    $hash_658["$id"]=""
    #$out=$rule.id+";"
    $internal_checkers=$rule.mapping.ids
    foreach($internal_checker in $internal_checkers){
        $external_checker=$checkers.SelectNodes("//check[./mapping[@ids='$internal_checker']]").id
        if($external_checker.count -gt 1){
            write-host $internal_checker is mapped to more than one external checker
        }
        elseif($external_checker.count -eq 0){
            write-host $id mapping $internal_checker not mapped to anything in checkers catalog
        }
        else{

            $external_checker=$external_checker.tolower()
            $external_checker_gui=$checker_gui.SelectSingleNode("//entry[@key='$external_checker']").innertext
            $hash_658["$id"]+="$external_checker_gui"+"batata"
            #$out+=$external_checker_gui+"batata"
        }
        
    }
    #$out
}

foreach($x in $cwe_standard_ids | sort){
    $out=""
    $sorted_unique=$hash_658["$x"] -split "batata"
    $sorted_unique=$sorted_unique | sort -Unique
    $out+="$x"+";"
    foreach($y in $sorted_unique){
        $out+="$y"+"batata"
    }
    $out
}

