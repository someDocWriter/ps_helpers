."\\mathworks\Public\Nadjib_Benatmane\scripts\include\start.ps1"

$bf="polyspace-bug-finder"
$cp="polyspace-code-prover"

$savepath="$sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\analysis_options"

$files=dir $savepath\options\*.xml

$count=0
foreach($file in $files){
    $xml=(select-xml -Path $file -XPath / ).Node;
    $members=$xml.SelectNodes("//ns:member[./ns:emphasis[contains(.,'Example')]]",$ns)

    if($members.count){
        $test_case=[string]($members.innerxml -replace "\s+", " ")
        if($test_case -notmatch $bf -and $test_case -notmatch $cp){
            $file
            Write-Host Example does not mention binary `n
            continue;
            }
        p4 edit $file | out-null
        foreach($member in $members){
            $new_member=$member.clone()
            $innerxml=$new_member.innerxml -replace "\s+", " "
            if($innerxml -match "$bf-server" -or $innerxml -match "$cp-server") {continue}
            if ($innerxml -match $bf) {
                $innerxml=$innerxml -replace "$bf", "$bf-server"
                $shareproduct="$bf-server"
            }
            if ($innerxml -match $cp) {
                $innerxml=$innerxml -replace "$cp", "$cp-server"
                $shareproduct="$cp-server"
            }

            $new_member.SetAttribute("shareproduct","$shareproduct")
            $new_member.InnerXml=$innerxml
            if(-not($member.shareproduct)){
                $shareproduct=$shareproduct -replace "polyspace","" -replace "server", "" -replace "-", ""
                $member.SetAttribute('shareproduct', "$shareproduct")
            }
            $member.ParentNode.InsertAfter($new_member, $member) | Out-Null
        
        }
        save_noBOM $file $xml
    
    }
    else{
     Write-host $file.name has no code examples`n
     $count+=1
    }


}

$files=dir $savepath\options\command_line_*.xml

$count=0
foreach($file in $files){
    $xml=(select-xml -Path $file -XPath / ).Node;
    $members=$xml.SelectNodes("//ns:programlisting",$ns)

    if($members.count){
        $test_case=[string]($members.innerxml -replace "\s+", " ")
        if($test_case -notmatch $bf -and $test_case -notmatch $cp){
            $file
            Write-Host Example does not mention binary `n
            continue;
            }
        p4 edit $file | out-null
        foreach($member in $members){
            $new_member=$member.clone()
            $innerxml=$new_member.innerxml -replace "\s+", " "
            if($innerxml -match "$bf-server" -or $innerxml -match "$cp-server") {continue}
            if($innerxml -notmatch $bf -and $innerxml -notmatch $cp) {continue}
            if ($innerxml -match $bf) {
                $innerxml=$new_member.InnerXml
                $innerxml=$innerxml -replace "-finder", "-finder-server"
                $shareproduct="$bf-server"
            }
            if ($innerxml -match $cp) {
                $innerxml=$new_member.InnerXml
                $innerxml=$innerxml -replace "-prover", "-prover-server"
                $shareproduct="$cp-server"
            }

            $new_member.SetAttribute("shareproduct","$shareproduct")
            $new_member.InnerXml=$innerxml
            if(-not($member.shareproduct)){
                $shareproduct=$shareproduct -replace "polyspace","" -replace "server", "" -replace "-", ""
                $member.SetAttribute('shareproduct', "$shareproduct")
            }
            $member.ParentNode.InsertAfter($new_member, $member) | Out-Null
        
        }
        save_noBOM $file $xml
    
    }
    else{
     Write-host $file.name has no code examples`n
     $count+=1
    }


}

$count