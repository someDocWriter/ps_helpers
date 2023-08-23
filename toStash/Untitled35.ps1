."H:\xml_script\include\start.ps1"

function parse_doc_center ($path){
    #this function parses assembly files recursively. This is needed if the assembly files has xinclude categories
    $dir=split-path -parent $path

    $nodes=@()
    $res=@{}
    [xml]$foo=Get-Content $path
    $nodes+=$foo.SelectNodes("//*[not(@shareproduct) and contains(@xlink:href,'bugfinder_ref')]", $ns)
    foreach($node in $nodes){
        $xlink_href=$node.href
        $res["$path"]+=" $xlink_href"
    }

    #$nodes+=$path
    $doc_center_xincludes=$foo.SelectNodes(".//xi:include[not(contains(@href, 'urn:mathworks'))]", $ns)
    if($doc_center_xincludes.count -ne 0){
        foreach($bar in $doc_center_xincludes){
            #write-host $bar.href
            $href=$bar.href
            $file_path="$dir\$href"
            parse_doc_center $file_path
        
        }
    }
    return $res
}

$path="W:\38\nbenatma.18b\matlab\doc\src\toolbox\codeprover\ref\codeprover_ref_book.xml"

$links1=parse_doc_center($path)

#$links.count


foreach($link in $Links.keys){

    $link.replace("$sandbox\matlab\doc\src\toolbox\bugfinder", "")
}