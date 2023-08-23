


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
    $catalogs=@('cert','cert_cpp','iso-17961', 'defects', 'cwe')
 

    foreach($catalog in $catalogs){
        Write-host Checking $catalog catalog `n
    
        #write-host $catalog    
        [xml]$first_xml=get-content $first\$catalog'_catalog.xml'
        [xml]$second_xml=Get-Content $second\$catalog'_catalog.xml'

        $first_checks=$first_xml.SelectNodes("//check[not(@deprecated)]")
        if($first_checks.attributes -contains 'implemented="true"'){
            $first_checks=$first_xml.SelectNodes("//check[@implemented='true' and not(@deprecated)]")
        }

        foreach($first_check in $first_checks){
            
            $skip=0 #if 
            $manual_check_list=@()
            $id=$first_check.id
            #$id
            $second_check=$second_xml.SelectSingleNode("//check[@id='$id' and not(@deprecated)]")
            if($second_checks.attributes -contains 'implemented="true"'){
                $second_checks=$second_xml.SelectNodes("//check[@id='$id' and @implemented='true' and not(@deprecated)]")
            }
           

            if($second_check){
                $first_mapping=$first_check.selectnodes("./mapping")
                if($first_mapping.mapping.reference -contains 'internal') {
                    $first_mapping=$first_check.selectnodes("./mapping[@reference='internal']")
                }
                if($first_mapping.innerxml.count -eq 0) {$skip++}
                $second_mapping=$second_check.Selectnodes("./mapping")
                if($second_mapping.mapping.reference -contains 'internal'){
                    $second_mapping=$second_check.Selectnodes("./mapping[@reference='internal']") 
                }
                if($second_mapping.innerxml.count -eq 0) {$skip++}
                if($skip){
                    $manual_check_list+="check diff for $id manually"
                    continue}
               

                $diff=diff ($first_mapping.ids.replace("PS_INTERNAL_","").trim().split(" ")) ($second_mapping.ids.replace("PS_INTERNAL_","").trim().split(" "))
                if($diff){
                    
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


