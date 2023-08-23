$bf_path="$sandbox\matlab\doc\src\toolbox\bugfinder"
$cp_path="$sandbox\matlab\doc\src\toolbox\codeprover"
$shared_path="$sandbox\matlab\doc\src\toolbox\shareddoc\polyspace"

foreach($file in (Get-ChildItem -path $cp_path -recurse *.xml)){
    $xml=get_xml $file.FullName

    $todelete=$xml.SelectNodes("//*[contains(@shareproduct,'_access') or contains(@shareproduct, '_server')]" , $ns)
    $checkout=0
    if($todelete.count){
        #$file.FullName
   
        foreach($tod in $todelete){
            $prods=$tod.shareproduct #-split ";"
            if($prods -notmatch "bugfinder|codeprover" -and $prods -match 'polyspace_.+'){
                if(-not($checkout)){
                    p4 edit $file.FullName
                    $checkout++
                }
                
                $tod.ParentNode.RemoveChild($tod) | Out-Null
                Write-Host "...deleting element with shareproduct $prods"
                #write-host "only one shareproduct, can delete"
                #$tod.shareproduct
                }

            else{
                write-host "#### multiple shareproducts ####"
                #$tod.shareproduct=$tod.shareproduct -replace ".+_access", "" -replace ".+_server", ""
                $tod.shareproduct
            }
        
        }
        if($checkout){
            save_noBOM $file.FullName $xml
        }
        
        #$todelete.name
        Write-Host `n
    }

}