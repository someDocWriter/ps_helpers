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

foreach($rule_xml in $files.name){
    
    $content= ( Select-Xml -Path $path_to_misra\$rule_xml -XPath / ).Node;
    $node=$content.SelectNodes("//*[@role='description']")

    if(-not($node.include.href -match "coding_rules_troubleshooting.xml")){
        
        p4 edit $path_to_misra\$rule_xml
        $troubleshooting=$content.CreateElement("xi","include", "http://www.w3.org/2001/XInclude")
        $troubleshooting.Attributes.append($content.CreateAttribute("href"))
        $node.appendchild($troubleshooting)
        $node.include.href="shared/coding_rules_troubleshooting.xml"
        $fallback=$content.createelement('xi','fallback', "http://www.w3.org/2001/XInclude")
        $fallback.AppendChild($content.CreateComment("fallback for shared/coding_rules_troubleshooting.xml"))

        $node.include.AppendChild($fallback)


        $content.save("$path_to_misra\$rule_xml")
    
    
    }
    else{Write-Host nothing to be done for $rule_xml}




}






