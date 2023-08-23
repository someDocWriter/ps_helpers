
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


foreach($file in $doc_center.Keys){
    [xml]$xml=get-content $file
    $links=$xml.SelectNodes("//*[@xlink:href and not(.//ancestor::ns:relatedlinks)]", $ns)
    #$file
    foreach($link in $links){
        if((Next_sibling $link).href.length -ne 0){
            #$link
            $shareproduct=$link.shareproduct
            if((Next_sibling $link).shareproduct -eq $shareproduct){
                $file
                $link.href
                
            }
        }
    }



}

set-location $here