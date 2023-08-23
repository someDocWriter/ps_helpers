 #$file="W:\21\nbenatma.22a1\matlab\doc\src\toolbox\shareddoc\polyspace\ref\functions\function_polyspacesetup.xml"


 
."$PSScriptRoot\include\start.ps1"

$path1="$sandbox\matlab\doc\src\toolbox\bugfinder\ref\bugfinder_ref_book.xml"

[xml]$x=get-content $path1
$book=$x.SelectSingleNode("//ns:biblioid", $ns).innertext.trim()
$book
function parse_doc_center ($path, $elem){
    #this function parses assembly files recursively. This is needed if the assembly files has xinclude categories
    $base=split-path -parent $path
    #$dir=split-path -parent $path
    set-location $base
    [xml]$foo=Get-Content $path
    $xquery="//ns:"+"$elem"+"[@xml:id]"
    $nodes["$path"]+=$foo.SelectNodes($xquery, $ns)

    
    $doc_center_xincludes=$foo.SelectNodes(".//xi:include[not(contains(@href, 'urn:mathworks'))]", $ns)
    if($doc_center_xincludes.count -ne 0){
        foreach($bar in $doc_center_xincludes){
            #write-host $bar.href
            $href=$bar.href
            $dir=split-path -parent $href
            $file=split-path -leaf $href
            set-location $base
            set-location $dir
            $dir=get-location
            $file_path="$dir\$file"
            $file_path=
            parse_doc_center $file_path $elem
        
        }
    }
    return $nodes
}

#parse path1 recursively for all sections and store their IDs in $book1_ids
$nodes=@{} 
if(($book -split "_")[1] -eq 'ref'){
    $elem="refentry"
}
else{$elem="section"}

write-host parsing $path1 `n
$doc_center=parse_doc_center $path1 $elem

#write-host checking links in $path2
$files=@()
foreach($file in $doc_center.Keys){
    $checkout=0
    $foo=get_xml $file
    #p4 edit $file
    $links=$foo.SelectNodes("//*[@xlink:href and not(.//ancestor::ns:relatedlinks)]", $ns)

    #create group of links
    $group=@{}
    
    $count=0
    $key=0
    
    $toDeleteIndex=@()
    while($count -lt $links.count){
    $var="links_group"+$key
        $group["$var"]+="$count"+", "
        #while($links[$count].NextSibling.href.length -ne 0){
        while((Next_sibling $links[$count]).href.length -ne 0){
        $count++;
        $group["$var"]+="$count"+", "
        
        }
        $count++
        #write-host exiting inner while loop, $count
        $key++
    }

    foreach($key in $group.Keys){

    $indexes=$group[$key] -split ", "
    $indexes=$indexes -match "\d+"
    if($indexes.count -gt 1){
        $prod=@()
        foreach($index in $indexes){
            $prod+=$links[$index].shareproduct
                    
        }
        $prod_unique=$prod | select -Unique

        if($prod.count -ne $prod_unique.count){
            $files+=$file
            $file
            $links[$index].href
        }

     }


}

}

Write-host look in these files `n
$files | Sort-Object -Unique
write-host done

set-location $here


