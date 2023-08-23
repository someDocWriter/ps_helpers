# This scripts asks you to select one of yoru sandboxes from the ones
# that exist in sbs\21, then goes through all the MISRA2012 files in
# shareddoc in that sandbox, checks out the file in perforce, and edits
# the file to add sections about ISO and CERT-C rules based on the mapping
# in the polyspace catalogs.

# Path to list of CERT rules URL:
Set-Variable CERT_rule_url \\mathworks\Public\Nadjib_Benatmane\scripts\BugFinder_checker\CERT_rules_url.txt
# Path to list of CERT recommendationss URL:
Set-Variable CERT_recommendation_url \\mathworks\Public\Nadjib_Benatmane\scripts\BugFinder_checker\CERT_recommendations_url.txt

$cert_url=Get-Content $CERT_rule_url
$recommendation=Get-Content $CERT_recommendation_url



# Path for Polyspace catalogs


Set-Variable catalogs \\mathworks\devel\jobarchive\Bpolyspace_core\latest_pass\matlab\polyspace\src\shared\definitions\catalogs\;
[xml]$iso_book=Get-Content $catalogs\iso-17961_catalog.xml;
[xml]$cert_book=Get-Content $catalogs\cert_catalog.xml;
$iso_rules=$iso_book.SelectNodes("//*[@reference='misra_c_2012']")
$cert_rules=$cert_book.SelectNodes("//*[@reference='misra_c_2012']")
$user=$env:USERNAME



# W: is the drive I have mapped to \\mathworks\devel\sbs
# This would be different to for different users.
$sandboxes=dir W:\21\$user*

######################################
#Look for $user sandboxes. If there are
#more than one, ask user to choose one.
#If none are found, tell user and exit.
######################################

if($sandboxes.count -eq 0){
    Write-Host No sandbox found for $user in \\mathworks\devel\sbs\21
    exit
    }

if($sandboxes.count -eq 1){
    $sandbox=$sandboxes
    }
else{

    Write-host Enter the number corresponding the sandbox you want to use:`n

    $count=0;
    while ($count -lt $sandboxes.count){
        Write-Host ($count+1)"--> "($sandboxes[$count].name)
        $count++
        }

    $sandbox=Read-host

    $sandbox=$sandboxes[$sandbox-1]

    write-host You selected $sandbox
    }

Set-Variable path_to_misra $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\coding_rules\misra_c_2012
$files=dir $path_to_misra\*.xml
cd $path_to_misra


  
foreach ($rule_xml in $files.name){
    

    $rule=$rule_xml.substring(0, $rule_xml.length-4).replace("_", ".")
    #$rule
    $href=@()
    $cert_map=@()      
    foreach ($cert_rule in $cert_rules){
        
        if($cert_rule.ids -match $rule){
            foreach($id in $cert_rule.ids.split(" ")){
                if($id -eq $rule){
                    
                    #$rule
                    #$id
                    #$foo+=$id
                    $cert_map+=$cert_rule.parentnode.id
                    if($cert_rule.parentnode.parentnode.type -eq "Rules"){
                        $href+=$cert_url[$cert_url.indexof($cert_rule.parentnode.id)+1]
                    }
                    else {
                        $href+=$recommendation[$recommendation.indexof($cert_rule.parentnode.id)+1]
                    
                    }
                 }
                
                }
                
            }
        }

        if($cert_map){

            p4 edit $path_to_misra\$rule_xml

            $content= ( Select-Xml -Path $path_to_misra\$rule_xml -XPath / ).Node;
            $node=$content.SelectNodes("//*[@role='checkinformation']")

            $rule

            


            if(-not($node.simplelist.member.innertext -cmatch "CERT")){
                $sectioncopy=$node.simplelist.member[0].clone()
                $sectioncopy.'#text'=""
                #$sectioncopy.AppendChild($content.CreateElement('literal', "http://docbook.org/ns/docbook"))
                $sectioncopy.emphasis."#text"="CERT C: "
                $node.simplelist.AppendChild($sectioncopy)
                    
            }
            #$literal=""
            for ($count=0; $count -lt $cert_map.count; $count++) {
                $link=$content.createelement('link',"http://docbook.org/ns/docbook" )
                $link.Attributes.append($content.CreateAttribute('xlink', 'href', "http://www.w3.org/1999/xlink"))
                $node.simplelist.lastchild.appendchild($link)
                $href_url=$href[$count]
                if ($count -eq 0){
        
            
            $node.simplelist.lastchild.link.href="$href_url"
            $node.simplelist.lastchild.link.innertext=$cert_map[$count]
            #$node.simplelist.lastchild.InsertAfter($($content.CreateTextNode(", ")), $node.simplelist.lastchild.link)
            }
        else {
            $node.simplelist.lastchild.link[$count].href="$href_url"
            $node.simplelist.lastchild.link[$count].innertext=$cert_map[$count]
            $node.simplelist.lastchild.InsertBefore($($content.CreateTextNode(", ")), $node.simplelist.lastchild.link[$count])
                
         } 
            
                
            
            }
            $content.save("$path_to_misra\$rule_xml")
            #$node=$content.SelectNodes("//*[@role='checkinformation']")

            #$node.simplelist.member[$node.simplelist.member.indexof('ISO')].literal=$listeral.substring(2)
            #Write-host $rule_xml $iso_map `n
            #Write-host $rule_xml $cert_map `n
        }


    $iso_map=@()      
    foreach ($iso_rule in $iso_rules){
        
        if($iso_rule.ids -match $rule){
            foreach($id in $iso_rule.ids.split(" ")){
                if($id -eq $rule){
                    
                    #$rule
                    #$id
                    #$foo+=$id
                    $iso_map+=$iso_rule.parentnode.id
                    }
                
                }
                
            }
        }
                        
        if($iso_map){

            p4 edit $path_to_misra\$rule_xml

            $content= ( Select-Xml -Path $path_to_misra\$rule_xml -XPath / ).Node;
            $node=$content.SelectNodes("//*[@role='checkinformation']")

            if(-not($node.simplelist.member.innertext -cmatch "ISO")){
                $sectioncopy=$node.simplelist.member[0].clone()
                $sectioncopy.'#text'=""
                $sectioncopy.AppendChild($content.CreateElement('literal', "http://docbook.org/ns/docbook"))
                $sectioncopy.emphasis."#text"="ISO/IEC TS 17961 ID: "
                $node.simplelist.AppendChild($sectioncopy)
                    
            }
            $literal=""
            foreach ($i in ($iso_map|sort)) {$literal=$literal+", "+$i}
           # $node=$content.SelectNodes("//*[@role='checkinformation']")

            $node.simplelist.lastchild.literal=$literal.substring(2)
            #Write-host $rule_xml $iso_map `n
            $content.save("$path_to_misra\$rule_xml")

         }



    
        
          
    }






        
     
     
   