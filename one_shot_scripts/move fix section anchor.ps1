."H:\xml_script\include\start.ps1"

$savepath="$sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\checks\bugfinder"
$files=dir $savepath\*.xml

foreach($file in $files.name){

    $xml=get_xml $savepath\$file

    $title=$xml.SelectSingleNode("//ns:title[text()='Fix']", $ns)

    if($title.innerxml -notmatch "<anchor"){
        p4 edit $savepath\$file
        $anchor=$title.parentnode.SelectSingleNode("./ns:anchor",$ns)

        $title.InsertBefore($anchor, $title.FirstChild) | Out-Null
        save_noBOM $savepath\$file $xml
    
    }
    
    

}

#Check that every file has fix section anchor, and that there are
#only two anchors on each page 
foreach($file in $files.name){

    [xml]$xml=get-content $savepath\$file
    $title=$xml.SelectSingleNode("//ns:title[text()='Fix']", $ns)
    if($title.anchor.id.length -eq 0){
        write-host `Error
        $file
        write-host No anchor found!!!!
    
     if($xml.SelectNodes("//ns:anchor",$ns).count -ne 2){
        Write-host Error
        $file
        Write-Host check number of anchors in this file.
     
     }   
    
    }

}


foreach($file in $files){

    $xml=get_xml $file
   # p4 edit $file

    $anchor=$xml.SelectSingleNode("//ns:anchor[@xml:id[contains(.,'fix_section')]]",$ns)

    $previous=$xml.SelectSingleNode("//ns:refsect2[.//ns:anchor[@xml:id[contains(.,'fix_section')]]]",$ns).PreviousSibling

    if($previous.LocalName -eq '#whitespace'){ $previous=$previous.PreviousSibling}

   if($previous.LocalName -eq "refsect2"){
    
        $previous.InsertAfter($anchor,$previous.LastChild) | out-null}
    
    if($previous.LocalName -ne "refsect2"){
        $previous.parentnode.InsertAfter($anchor,$previous) | out-null
        write-host Check $file

}
#save_noBOM $file $xml

}



$bf="polyspace_bug_finder_access"
$cp="polyspace_code_prover_access"

$file_path="W:\21\nbenatma.19a7\matlab\doc\src\toolbox\shareddoc\polyspace\ug\review\ch_fix_or_comment_access_results.xml"

$section_id="mw_f283f426-4b12-49a0-b95e-353586c401b8"
$xml=get_xml $file_path

$links=$xml.SelectNodes("//ns:link[@xlink:href='bugfinder_ug#mw_d9137bdf-4b8e-48f0-8d28-e21c630d1c86']",$ns)


foreach($link in $links){

    $href=$link.href
        if($href -match "bugfinder") {
        $href="polyspace_bug_finder_access_ug#mw_fbf38702-4b38-42f6-a9e5-c04a24d5b06c"
        if($link.shareproduct -ne $null) {$link.shareproduct="$bf"}
    }
    $id=$href.split('#')[1]
    





    #$href=$href.Replace("codeprover", "$cp")
    $link.href="$href"

}

save_noBOM $file_path $xml




    if($href -match "bugfinder") {
        $href=$href.replace('bugfinder', "$bf")
        if($link.shareproduct -ne $null) {$link.shareproduct="$bf"}
    }
    if($href -match "codeprover") {
        $href=$href.replace('codeprover', "$cp")
        if($link.shareproduct -ne $null) {$link.shareproduct="$cp"}
    }



    if($results_ids1["$id"]){
        $runtimecheck=new_elem 'runtimecheck' $xml
        $text=$results_ids1["$id"]
        $href=$link.href
        $href=$href.Replace("codeprover","$cp")
        $runtimecheck.href="$href"
        $runtimecheck.InnerText=$text
        $link.ParentNode.InsertAfter($runtimecheck,$link) 
        $link.ParentNode.RemoveChild($link)
    
    }