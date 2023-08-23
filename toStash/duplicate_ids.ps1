

."$PSScriptRoot\include\start.ps1"

$path1="$sandbox\matlab\doc\src\toolbox\bugfinder\ref\bugfinder_ref_book.xml"

[xml]$x=get-content $path1
$book=$x.SelectSingleNode("//ns:biblioid", $ns).innertext.trim()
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
#$doc_center.Keys
foreach($file in $doc_center.Keys){

    $xml=get_xml $file


    $links=$xml.xml.SelectNodes("//*[@xlink:href and not(.//ancestor::ns:relatedlinks)]", $ns)
    
    
    if($links.count -gt 1){
        foreach($link in $links){

            if( $link.href -eq "bugfinder_ug#mw_d4959023-d25e-430d-ac42-205965896719" -and
            (Next_sibling($link)).href -eq "bugfinder_ug#mw_b47a0325-1f35-40ab-ae10-ed6713572ce2" ){
                
                p4 edit $file
                $itemizedlist=new_elem itemizedlist $xml.xml
    
    
    
                $link1=$link.clone()
                $link2=(Next_sibling($link)).clone()
                
                $para1=new_elem para $xml.xml
                $para1.appendchild($link1) | Out-Null
                $para1.appendchild($xml.xml.CreateTextNode(" if you review results in the Polyspace user interface.")) | Out-Null
                
                $listitem1=new_elem listitem $xml.xml
                $listitem1.appendchild($para1) | Out-Null
                
                $para2=new_elem para $xml.xml
                $para2.appendchild($link2) | Out-Null
                $para2.appendchild($xml.xml.CreateTextNode(" if you review results in a web browser.")) | Out-Null
                
                $listitem2=new_elem listitem $xml.xml
                $listitem2.appendchild($para2) | Out-Null
                
                $link3=new_elem link $xml.xml
                $link3.href="bugfinder_ug#mw_d9137bdf-4b8e-48f0-8d28-e21c630d1c86"
                
                $para3=new_elem para $xml.xml
                $para3.appendchild($link3) | Out-Null
                $para3.appendchild($xml.xml.CreateTextNode(" if you review results in an IDE.")) | Out-Null
                
                $listitem3=new_elem listitem $xml.xml
                $listitem3.appendchild($para3) | Out-Null
                
                $itemizedlist.appendchild($listitem1) | Out-Null
                $itemizedlist.appendchild($listitem2) | Out-Null
                $itemizedlist.appendchild($listitem3) | Out-Null
                
                $text=$link.previoussibling
                if($text.nodetype -eq "Text"){
                    $text.innertext=$text.innertext.replace(". See", ". See:")
                }
                else{write-host "Could not add See: before itemizedlist in $file"}
                
                $link.parentnode.insertbefore($itemizedlist, $link) | Out-Null
                
                $link.parentnode.removechild((Next_sibling(Next_sibling($link)))) | Out-Null
                $link.parentnode.removechild((Next_sibling($link))) | Out-Null
                $link.parentnode.removechild($link) | Out-Null
                
                save_noBOM $file $xml.xml


            }
 


        }



    }



}

Set-Location $here
