$foo=get-content .\anssi-list.txt -encoding utf8
rm bar.txt
foreach($line in $foo){
$line=$line -replace "\s+", " "
$line=$line.trim()
#$line
if($line -ne "" -and $line -ne "."){
$line >> bar.txt
}
#$line >> bar.txt
}

$count=0
for($i=0; $i -lt $bar.count; $i++){
$current=$bar[$i]
$next=$bar[$i+1]
$line=$current
if($next -notmatch "^\d"){
$line=$current+" "+$next}
if($line -match "^\d"){
$x=$line -split "\d+"
$x=$x[1].trim()
$count++
$line="$count"+"`t`t"+"$x"
$line >> bar5.txt
}
}


[xml]$xml=get-content .\anssi-guide-regles_de_programmation_pour_le_developpement_securise_de_logiciels_en_langage_c-v1.2.xml



$foo=get-content D:\R2021b\foo.txt

$current=""
foreach($x in $foo | sort -unique){

    $x=$x.substring(1)

    $y=($x.split("/"))[0]
    
    #write-host $y `n
    if($y -ne $current){
        $current=$y
        write-host `n $current
          
    } 
    $x

}




$file="D:\R2021b\parsing\sec_polyspace_coverage.xml"

[xml]$xml=get-content $file

$node=$xml.section.section[0].para.informaltable.tgroup.tbody.row[0].entry
$section=$xml.SelectSingleNode("//ns:section[@xml:id='mw_9aec0e6f-4f79-49e3-aa48-401ef5f736b5']",$ns)
$entry=$node.selectsinglenode(".//ns:entry/ns:comment",$ns)
$node

$node1=$xml.SelectSingleNode("//section[1]")



$entry=$section.SelectSingleNode(".//ns:tbody//ns:row[1]//ns:entry[2]", $ns)

$node=$xml.Selectnodes("//ns:entry[.//comment()]",$ns)

foreach($x in $node){
    $x.LastChild.innertext
    write-host new line
}
$entry.InnerText="potato"
save_noBOM $file $xml





$filterLinks = "name()='link' or name()='runtimecheck' or name()='analysisopt' or name()='function'"

foreach($key in $pointedToNodes.Keys){
    $key
    foreach ($filepath in $pointedToNodes.$key | sort -unique){
        $xml = get_xml $filepath
        write-host `n$filepath
        foreach ($link in $xml.xml.SelectNodes("//*[@xlink:href and not(ancestor::ns:examplelinks) and $filterLinks]", $ns)) {
            #$link.href
            
            if($link.shareproduct.length -and $link.href -match "polyspace_access"){
                $xml.isCheckedOut++
                $link.RemoveAttribute('shareproduct'
            }
        }
    }

}