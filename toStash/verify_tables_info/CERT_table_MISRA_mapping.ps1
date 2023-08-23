#this script uses namespaces to select nodes in an xml, making life so much easier!
#slection using namespaces should be implemented in all XML parsing scripts
#note that certain xml files do not require the declaration of a namespace, however
# all mathworks files do.

# import cert-c catalog, and cert-c section of ug/pve_results.xml
# grab all cert-c rules from first column,
# for each one, find the rule in the catalog, check if it is mapped
# to misra 2012 rules. If it is count how many rules, and count how many rules 
# are in the fourth column of the cert-c table in the doc, if they are not equal
# output a message.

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

    $sandbox=Read-host `n

    $sandbox=$sandboxes[$sandbox-1]

    write-host You selected $sandbox
    }

[xml]$cert_book=Get-Content $catalogs\cert_catalog.xml

[xml]$cert_table = get-content $sandbox\matlab\doc\src\toolbox\bugfinder\ug\pve_results.xml

$ns= New-Object System.Xml.XmlNamespaceManager($cert_table.NameTable)
$ns.AddNamespace("ns",$cert_table.DocumentElement.xmlns)

 $rows=$cert_table.SelectNodes("//ns:section[@xml:id='bu4w2wi-1']//ns:tbody//ns:row", $ns)
 $misra_col=$cert_table.SelectNodes("//ns:section[@xml:id='bu4w2wi-1']//ns:tbody//ns:row/ns:entry[4]//ns:runtimecheck", $ns)

$count=$rows.count

for ($i=0; $i -lt $count; $i++){
    
    $rule=$rows[$i].entry[0].link."#text"
    #Write-Host $rule
    
    $catalog_rule=$cert_book.SelectSingleNode("//check[@id='$rule']")
    if($catalog_rule.mapping.reference -eq "misra_c_2012"){
        
        $index=$catalog_rule.mapping.reference.indexof("misra_c_2012")
        $mapped_misra=$catalog_rule.mapping[$index].ids
        if($mapped_misra) { if($mapped_misra.split(" ").count -eq $rows[$i].entry[3].ChildNodes.count){}
        else
        {Write-host check $rule for $mapped_misra}
        }
        
        }

    
    }

#$R2017b=$book.SelectNodes("//ns:chapter[contains(ns:title, 'R2017b')]", $ns)