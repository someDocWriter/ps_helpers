set-location $sandbox
$ref_dir="$sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\checks\bugfinder"

Get-Location

$files=Get-ChildItem $ref_dir\*.xml
$cwe_mapping=@{}
foreach($file in $files){

    $xml=Get-Content $file

    $cwe_member=$xml.SelectSingleNode("//ns:member[./ns:emphasis[contains(.,'CWE')]]",$ns)

    if($cwe_member.outerxml){
        foreach($link in $cwe_member.link){
            $id=$link.innertext
            $checker=$xml.refentry.info.anchor.id
            $cwe_mapping[$id]+="$checker "
            #$cwe_mapping[$id]+="<$>"
        }
        }

}

#$foo is an html file that was loaded as and XML to allow easier parsing

$codesonar=$foo.SelectNodes("//td[contains(.,'CWE:')]")

foreach($element in $codesonar){
    $bar=$element.innertext -match "cWE:\d+"
    $key=$Matches.values -replace "CWE:", ""
    $key=$key.trim()

    $description=$element.InnerText -split "CWE:\d+"
    $description=$description[1].trim()
    $codesonar_c_maps=$element.NextSibling.SelectNodes(".//a")
    $sonar_text=""

    if($codesonar_c_maps.href){
        foreach($codesonar_c_map in $codesonar_c_maps){
            $x=$codesonar_c_map.innertext
            $x='"'+$x+'"'
            $sonar_text+=$x
    
        }
        
    }
    else{ $sonar_text="-"}
    
    $poly_text=""
    if($cwe_mapping["$key"].length){
        $sorted=$cwe_mapping["$key"].split(" ") | sort -unique
        foreach($x in $sorted){
            $y=short2long $x
            $sorted=$sorted -replace "$x", "$y"
        }
        $sorted=$sorted | sort
        foreach($x in $sorted){
            if($x){
                $x='"'+$x+'"'
            $poly_text+=$x
            }
            
        }
    
    }
    else{
        $poly_text='-'
    }

    $out=$key+"$ "+$description+"$ "+$poly_text+"$ "+$sonar_text
    write-host $out 
    $out >> D:\R2021b\CWE\broad_cwe_map1.txt
}

$clean_mapping=@{}
foreach($key in $cwe_mapping.keys | sort){
    #$key
    $clean_mapping["$key"]=($cwe_mapping["$key"]).split(" ") | sort -Unique

    $key
    $text=$key+","+$clean_mapping["$key"]
    $text >> D:\R2021b\CWE\foobar.txt
    $text
}

$keys=@()
foreach($element in $codesonar){
    $bar=$element.innertext -match "cWE:\d+"
    $key=$Matches.values -replace "CWE:", ""
    $key=$key.trim()
    $keys+=$key
}


$sonar_text="-"
[xml]$catalog=get-content //mathworks/devel/jobarchive/Bpolyspace/latest_pass/matlab/polyspace/src/shared/definitions/catalogs/cwe_catalog.xml
foreach($i in $cwe_mapping.Keys | sort){
    if($keys -notcontains "$i"){
            $poly_text=""
    if($cwe_mapping["$i"].length){
        $sorted=$cwe_mapping["$i"].split(" ") | sort -unique
        foreach($x in $sorted){
            $y=short2long $x
            $sorted=$sorted -replace "$x", "$y"
        }
        $sorted=$sorted | sort
        foreach($x in $sorted){
            if($x){
                $x='"'+$x+'"'
            $poly_text+=$x
            }
            
        }
    
    }
    else{
        $poly_text='-'
    }

    $cwe_id="CWE-"+$i

    $description=$catalog.SelectSingleNode("//check[@id='$cwe_id']").summary

    $out=$i+"$ "+$description+"$ "+$poly_text+"$ "+$sonar_text
    write-host $out 
    $out >> D:\R2021b\CWE\out6.txt


    }



}


