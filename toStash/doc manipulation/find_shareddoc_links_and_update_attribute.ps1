[xml]$20a=get-content //mathworks/devel/jobarchive/BR2020ad/latest_pass/matlab/polyspace/src/shared/definitions/catalogs/autosar_cpp14_catalog.xml


[xml]$20b=get-content //mathworks/devel/jobarchive/BR2020bd/latest_pass/matlab/polyspace/src/shared/definitions/catalogs/autosar_cpp14_catalog.xml

[xml]$21a=get-content //mathworks/devel/jobarchive/BR2021ad/latest_pass/matlab/polyspace/src/shared/definitions/catalogs/autosar_cpp14_catalog.xml




[xml]$integ=get-content //mathworks/devel/jobarchive/Bpolyspace_integ/latest_pass/matlab/polyspace/src/shared/definitions/catalogs/autosar_cpp14_catalog.xml


."H:\xml_script\include\start.ps1"

$path="$sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\"

$files = Get-ChildItem -recurse "$path\*.xml"
$count=0

$access="polyspace_bug_finder_access"
foreach($file in $files){
    $checkout=0
    $xml=get_xml $file

    $links=$xml.SelectNodes("//*[@xlink:href and contains(@shareproduct, 'bugfinder') and not(ancestor::ns:conceptgroups)]",$ns)
    if($links.outerxml){
                
            
            #$links
            $count+=1

            
            foreach($link in $links){
                $ids=@()
                $shareproduct=@()
                $bf_link=$link
                $book=($bf_link.href -split "#")[0]
                $id=($bf_link.href -split "#")[1]
                $item=$link
                while($item.localname -eq $item.previoussibling.localname){
                    $item=$item.previoussibling
                    
                }
                $shareproduct+=$item.shareproduct
                while($item.localname -eq $item.NextSibling.LocalName){
                    $shareproduct+=$item.NextSibling.shareproduct
                    $item=$item.NextSibling
                }
                if($shareproduct -notcontains $access -and ($shareproduct -match $access).count -eq 0){
                    $to_insert=$bf_link.Clone()
                    if($checkout -eq 0){
                       p4 edit $file
                        $checkout+=1
                    
                    }

                    if($book -match "_ref"){
                        $book=$book.replace("bugfinder",$access)
                        $id="$book"+"#"+"$id"
                        $to_insert.href="$id"
                        $to_insert.shareproduct="$access"

                        $bf_link.ParentNode.InsertAfter($to_insert,$bf_link)

                    
                    }
                    else{
                        $foo=$bf_link.shareproduct
                        $foo="$foo"+";"+"$access"
                        $bf_link.shareproduct="$foo"
                    }
                    
                }
            }
            #$file
            #$shareproduct
#save_noBOM $file $xml

    }
    if($checkout){ save_noBom $file $xml }


}

$count