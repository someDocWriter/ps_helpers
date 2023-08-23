
."$PSScriptRoot\include\start.ps1"

$path1="$sandbox\matlab\doc\src\toolbox\bugfinder\ref\bugfinder_ref_book.xml"

[xml]$x=get-content $path1
$book=$x.SelectSingleNode("//ns:biblioid", $ns).innertext.trim()
$book
$paths2=("$sandbox\matlab\doc\src\toolbox\bugfinder\doc_center\bugfinder_doc_center.xml",
"$sandbox\matlab\doc\src\toolbox\bugfinder\gs\bugfinder_gs_book.xml",
"$sandbox\matlab\doc\src\toolbox\bugfinder\ug\bugfinder_ug_book.xml",
"$sandbox\matlab\doc\src\toolbox\bugfinder\install\bugfinder_install_book.xml",
"$sandbox\matlab\doc\src\toolbox\bugfinder\ref\bugfinder_ref_book.xml")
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

write-host parsing $path1
$sections=parse_doc_center $path1 $elem
#$sections=$nodes
write-host collecting ids from $path1
$book1_ids=@()
foreach($file in $sections.keys){
    foreach($section in $sections["$file"]){
        $book1_ids+=$section.id
    }
}

#$book1_ids
#parse recursively for all file paths


#$install_ids

#look into all files from the second parse:
# iterate through all links
# look at their id and see if the match any id from $book1_ids
# if yes, handle link
#$doc_center.Keys
foreach($path2 in $paths2){
    write-host `n
    $nodes=@{}
    write-host recursively parsing $path2
    $doc_center=parse_doc_center $path2 $elem
    write-host checking links in $path2
    foreach($file in $doc_center.Keys){
        $checkout=0
        
        $xml=get_xml $file
        
        $links=$xml.selectnodes("//*[@xlink:href]", $ns)
        foreach($link in $links){
            #$link.href
            $id=($link.href -split "#")
            #$id

            
            $shareproduct=$link.shareproduct
            #if($shareproduct -match "bugfinder|polyspace_code_prover_access|polyspace_code_prover_server"){continue}    
            #if($shareproduct -match "bugfinder|polyspace_bug_finder_access|polyspace_bug_finder_server"){continue} 
            #$file
            if($book1_ids -contains $id[1]){
                if($id[0] -eq "$book" ){continue}
                else{
                    $id=$id[1]
                }
                #write-host replacing $link.href in $file
                #$new_href="$book"+"#"+"$id"
                #$new_href="#"+"$id"
                #write-host replacing $link.href in $file
                
                #$link.href="$new_href"
                if(($shareproduct -match "bugfinder|polyspace_bug_finder_access|polyspace_bug_finder_server") -or
                ($link.href -match "polyspace_bug_finder_access|polyspace_bug_finder_server")){
                #if(($shareproduct -match "codeprover|polyspace_code_prover_access|polyspace_code_prover_server") -or
                #($link.href -match "polyspace_code_prover_access|polyspace_code_prover_server")){
                    if($checkout -eq 0){
                        p4 edit $file |Out-Null
                        $checkout+=1
        
                    }

                    write-host replacing $link.href in $file
                    $new_href="$book"+"#"+"$id"
                    $link.href="$new_href"
                    
                    if($shareproduct){ $link.shareproduct="bugfinder" }
                    
                    
                }
    
                #$new_href
            }
        }
        if($checkout){
            save_noBom $file $xml
        }
    
    }


}


write-host done

set-location $here


