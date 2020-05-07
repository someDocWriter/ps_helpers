."H:\xml_script\include\start.ps1"

function update_version_number($book, $revision){

    $xml=get_xml $book
    $revhistory=$xml.SelectSingleNode("//ns:revhistory",$ns)
    if(-not($revhistory.innerxml)){return}

    $revision_to_add=$revhistory.revision[$revhistory.revision.count-1].clone()
    p4 edit $book | out-null
    $date=$revision_to_add.date
    if($date -match "March"){ $date=$date -replace "March","September"}
    else{
        $date=$date -replace "September", "March"
        $date -match "\d{4}" |out-null
        $year=[string]$Matches.Values
        $year=([int]$year)+1
        $date=$date -replace "\d{4}", $year
    }

    $revremark=$revision_to_add.revremark

    if($revremark -match "\d{4}\w"){
        $release=[string]$Matches.values
        if($release.Substring(4) -eq "a") {$release=$release.Substring(0,4)+"b"}
        else{ $release=[string]([int]$release.substring(0,4)+1)+"a"}
        $revremark=$revremark -replace "\d{4}\w", $release
    }

    if($revremark -match "\d+\.\d+"){
        $version=[string]$Matches.Values
        if($revision -eq 1){
            $minor_version=$version.Substring($version.IndexOf(".")+1)
            $minor_version=[int]$minor_version+1
            $version=$version -replace "\.\d+", ("."+$minor_version)
        
        }
        else{
            $major_version=[float]$version - ([float]$version % 1)
            $major_version+=1
            $version=[string]$major_version+".0"
    
        }

        $revremark=$revremark -replace "\d+\.\d+", $version
    }
    $revision_to_add.date=$date
    $revision_to_add.date
    $revision_to_add.revremark=$revremark
    $revision_to_add.revremark

    $revhistory.AppendChild($revision_to_add) | Out-Null

    save_noBOM $book $xml


}

Set-Variable docroot $sandbox\matlab\doc\src\toolbox
$products=@(
'bugfinder',
'codeprover',
'polyspace_bug_finder_access',
'polyspace_code_prover_access',
'polyspace_bug_finder_server',
'polyspace_code_prover_server',
'polyspace'
)
$revision=@{}

foreach($product in $products){
    $prod=$product
    if($product -eq "polyspace"){$prod+=" for ADA"}
    if($product -notmatch "_") {$prod+=" desktop"}


    write-host $prod`:`n Enter number then press ENTER
    write-host 1 --> Minor revision
    Write-Host 2 --> Major revision
    #$min_maj=Read-Host
    $revision["$product"]=Read-Host
}


foreach($product in $products){

    $books=Get-ChildItem $docroot\$product -Recurse -include *book.xml

    foreach($book in $books){
        
        update_version_number $book $revision["$product"]
    
    
    }


}