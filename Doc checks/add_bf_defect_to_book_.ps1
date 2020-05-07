."H:\xml_script\include\start.ps1"

Set-Variable shareddoc $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace

$checks=dir $shareddoc\ref\checks\bugfinder\*.xml

$list=@{}
$group=@{}
foreach($check in $checks){

    [xml]$xml=get-content $check
    $filename=$check.name
    $title=$xml.SelectSingleNode("//ns:refname",$ns)
    $check_group=$xml.SelectSingleNode("//ns:emphasis[contains(.,'Group')]",$ns).NextSibling.innertext.trim().ToLower()
    $group["$check_group"]+=" $filename"
    if($title.innerxml){
        $list["$filename"]=$title.innertext
        
    }
    else{
    $list["$filename"]=$title}



}

#$list=($list.GetEnumerator() | sort-object -Property value)

foreach($group_name in $group.keys){
    
    $checkout=0

    $book_name=$group_name.replace(" ","_")+"_defects.xml"
    $book_path="$shareddoc\ref\checks\bugfinder\books_defect_groups\$book_name"
    if(-not(Test-Path $book_path)){
        Write-Host $book_name not found!!
        return
    }
 
    $xml=get_xml $book_path
    $xincludes=$xml.SelectNodes("//xi:include[@href[contains(.,'check_')]]",$ns)
    if($xincludes.innerxml){
        foreach($path in $group[$group_name].split(" ")){
           
            if(-not($xincludes.href -match $path)){
                $checkout+=1
                write-host if loop
                $file_path="$shareddoc\ref\checks\bugfinder\$path" 
                $new_xinclude=xinclude_to_insert $xml $book_path $file_path
                $longname_list=@()
                $xincludes=$xml.SelectNodes("//xi:include[@href[contains(.,'check_')]]",$ns)
                foreach($xinclude in $xincludes){
                    $longname_list+=$list[$xinclude.href.substring($xinclude.href.LastIndexOf("/")+1)]
                
                }
                $index=list_sort $longname_list $list[$path]
                if($index -lt $longname_list.count){
                    $xincludes.parentnode.insertbefore($new_xinclude, $xincludes[$index]) | out-null
                }
                else{$xincludes.parentnode.appendchild($new_xinclude)|out-null}


                              
            }
            else{continue}
        
        }
    
        #$book_name
    }
    else{
        $sorted_list=($list.GetEnumerator() | sort-object -Property value)
        foreach($path in $sorted_list.key){
            if($group[$group_name] -match $path){
                $checkout=1
                write-host else loop
                $file_path="$shareddoc\ref\checks\bugfinder\$path" 
                $new_xinclude=xinclude_to_insert $xml $book_path $file_path
                $xml.section.appendchild($new_xinclude) | out-null

            
            }
        }

    

    
    }
   if($checkout){
        
        p4 edit $book_path
        save_noBOM $book_path $xml
       
   }



}





