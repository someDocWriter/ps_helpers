
."$PSScriptRoot\include\start.ps1"

$path1="w:\21\nbenatma.merge1\matlab\doc\src\toolbox\bugfinder\ref\bugfinder_ref_book.xml"

[xml]$x=get-content $path1
$book=$x.SelectSingleNode("//ns:biblioid", $ns).innertext.trim()
$book
$log="log_"+$book+".log"
$path2="w:\21\nbenatma.merge1\matlab\doc\src\toolbox\bugfinder\ug\bugfinder_ug_book.xml"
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
$doc_center=parse_doc_center $path1 $elem

#write-host checking links in $path2
foreach($file in $doc_center.Keys){
    $checkout=0
    $foo=get_xml $file

    #p4 edit $file
    $links=$foo.SelectNodes("//*[@xlink:href]", $ns)

    $file 
    $file | out-file D:\$log -append
    $number=$links.count
    write-host Total number of links in file: $links.count
    "Total number of links in file: $number" | out-file -filepath D:\$log -append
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
    $isFirst=0
    $temp=new_elem 'para' $foo 
    :labelA foreach($value in ($group[$key] -split ", ") -match "\d+"){
        if($isFirst -eq 0){
            $isFirst++
            #$temp.outerxml
            $tokeep=$links[$value].clone()
            $temp.appendchild($tokeep) |out-null
            #$temp.childnodes
            }
    
        else{
            foreach($item in $temp.ChildNodes){
                if(($links[$value].shareproduct -eq $item.shareproduct) -and
                ($links[$value].href -eq $item.href)){
                    $toDeleteIndex+=[int]$value
                    continue labelA
                    
                }
            }
            $tokeep=$links[$value].clone()
            $temp.appendchild($tokeep) |out-null
    
        }
        
    }
    
    #write-host `n
    }
    
    write-host Duplicate links: $toDeleteIndex.count
    $number=$toDeleteIndex.count
    "Duplicate links: $number" | out-file -FilePath D:\$log -append
    if($toDeleteIndex.count -eq 0){
        write-host no duplicates
        continue
    }
    else{
        p4 edit $file | out-null
        $checkout++
    }
    
    foreach($index in $toDeleteIndex | sort){
        #$index+=1;
        #$index
        #$node=$foo.SelectNodes("(//*[@xlink:href])[$index]",$ns)
        #$node.outerxml
        $node=$links[$index]
        $node.parentnode.removechild($node) | out-null
        #write-host index is $index
        }
    
       if($checkout){
           save_noBom $file $foo
       }

       [xml]$foo=get-content $file
       $links=$foo.SelectNodes("//*[@xlink:href]", $ns)
       write-host Remaining links: $links.count
       $number=$links.count
       "Remaining links: $number" | out-file -FilePath D:\$log -append

}
write-host done

set-location $here


foreach($key in $pointedFromNodes.Keys){
    foreach($filepath in $pointedFromNodes.$key |sort -unique){
        $xml = get_xml $filepath
        foreach ($link in $xml.xml.SelectNodes("//*[@xlink:href and $filterLinks]", $ns)) {
            #$link.href
            $linkInfo = getLInkInfo $link
                if($linkInfo.skip){continue}

            $destinationBook=""
            $matchingFilter="bugfinder|codeprover|polyspace_access"
            foreach($key in $destinationIDs.keys){
                #$linkInfo.href
                if(($destinationIDs.$key.id -match $linkInfo.linkID).length -and 
                ($linkInfo.link_prod -match "bugfinder|codeprover") -and
                ($linkInfo.link_book -eq "ug")){
                    $filepath
                    $link.href
                    
                    break
                }
            } 
        }
    }
}