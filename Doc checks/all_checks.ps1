


function catalog_diff ($a,$b) {

    set-variable first \\mathworks\devel\jobarchive\$a\latest_pass\matlab\polyspace\src\shared\definitions\catalogs
    set-variable second \\mathworks\devel\jobarchive\$b\latest_pass\matlab\polyspace\src\shared\definitions\catalogs

    if(-not(test-path $first)) {
        write-host $first `nis not a valid path, check spelling of `n$a
        return
    }
    if(-not(test-path $second)) {
        write-host $second `nis not a valid path, check spelling of `n$b
        return
    }
    $catalogs=@('cert','cert_cpp','iso-17961', 'defects')
 

    foreach($catalog in $catalogs){
    
        #write-host $catalog    
        [xml]$first_xml=get-content $first\$catalog'_catalog.xml'
        [xml]$second_xml=Get-Content $second\$catalog'_catalog.xml'

        $first_checks=$first_xml.SelectNodes("//check[@implemented='true']")
        if($catalog -eq "defects"){ $first_checks=$first_xml.SelectNodes("//check")}
        foreach($first_check in $first_checks){
            
        
            $id=$first_check.id
            #$id
            $second_check=$second_xml.SelectSingleNode("//check[@id='$id' and @implemented='true']")
            if($catalog -eq "defects"){$second_check=$second_xml.SelectSingleNode("//check[@id='$id']")}

            if($second_check){
                $first_mapping=$first_check.selectnodes("./mapping[@reference='internal']")
                $second_mapping=$second_check.Selectnodes("./mapping[@reference='internal']")
               

                $diff=diff ($first_mapping.ids.replace("PS_INTERNAL_","").trim().split(" ")) ($second_mapping.ids.replace("PS_INTERNAL_","").trim().split(" "))
                if($diff){
                    write-host `n
                    Write-host $id in $catalog catalog
                   
                    foreach($d in $diff){
                        write-host $d.inputobject 
                        write-host $a $d.sideindicator $b
                    }
               
               
               }
            
            
            
            }
            else{write-host $id is not implemented in version $b of $catalog catalog}
        
        
        }
    
    
    }



}


