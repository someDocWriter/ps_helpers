."H:\xml_script\include\start.ps1"

function update_version_number($book, $revision, $product_folder){

    $xml=get_xml $book
    $revhistory=$xml.SelectSingleNode("//ns:revhistory",$ns)
    if(-not($revhistory.innerxml)){return}

    #Clone last revhistory element
    if($revhistory.revision.count.length){
        $revision_to_add=$revhistory.revision[$revhistory.revision.count-1].clone()
    }
    else{
        $revision_to_add=$revhistory.revision.clone()
    }
    p4 edit $book | out-null

    #Update release date, e.g March 2022
    $date=$revision_to_add.date
    if($date -match "March"){ $date=$date -replace "March","September"}
    else{
        $date=$date -replace "September", "March"
        $date -match "\d{4}" |out-null
        $year=[string]$Matches.Values
        $year=([int]$year)+1
        $date=$date -replace "\d{4}", $year
    }
    #Update release version, e.g. R2022a
    $revremark=$revision_to_add.revremark
    $revremark=$revremark -replace "\n", "" -replace "\s+", " " #handle newlines and extra whitespaces
    [regex]$regex="\d{4}\w"
    $release_version=$regex.Matches($revremark)
    if($release_version.value){
        $release=[string]$release_version.value
        if($release.Substring(4) -eq "a") {$release=$release.Substring(0,4)+"b"}
        else{ $release=[string]([int]$release.substring(0,4)+1)+"a"}
        $revremark=$revremark -replace $release_version.value, $release
    }

    #Update product versions, e.g "Revised for version 3.21"
    foreach($product in ($products[$product_folder] -split ", ")){
        [regex]$regex="$product Version \d+\.\d+"
        if($product_folder -eq "polyspace") {[regex]$regex="\d+\.\d+"}

        $product_version=$regex.Matches($revremark)
        if($product_version.count){

            $version=[string]$product_version.value
            $version=$version -replace "$product Version ", ""
            
            if($revision["$product"] -eq 1){
                $minor_version=$version.Substring($version.IndexOf(".")+1)
                $minor_version=[int]$minor_version+1
                $new_product_version=$product_version.value -replace "\.\d+", ("."+$minor_version)
        
            }
            else{
                $major_version=[float]$version - ([float]$version % 1)
                $major_version+=1
                $major_version=[string]$major_version+".0"
                $new_product_version=$product_version.value -replace "\d+\.\d+", $major_version

            }
            $revremark=$revremark -replace $product_version.value, $new_product_version

        }


    }


    $revision_to_add.date=$date
    $revision_to_add.date
    $revision_to_add.revremark=$revremark
    $revision_to_add.revremark

    $revhistory.AppendChild($revision_to_add) | Out-Null

    #save_noBOM $book $xml


}

Set-Variable docroot $sandbox\matlab\doc\src\toolbox

$revision=@{}
 #Make hashtable of product name and corresponding folder in doc/src/toolbox
$products=@{}

$products["bugfinder"]="Polyspace Bug Finder"
$products["bugfinder"]+=", Polyspace Bug Finder Server"
$products["bugfinder"]+=", Polyspace Access"

$products["codeprover"]="Polyspace Code Prover"
$products["codeprover"]+=", Polyspace Code Prover Server"
$products["codeprover"]+=", Polyspace Access"

$products["polyspace"]="Polyspace for ADA"

$prods=@()
#For each product ask user whether revision is minor or major
foreach($product_folder in $products.Keys){
    $prods+=$products[$product_folder] -split ", "
}

foreach($prod in $prods | Sort-Object -Unique){

    write-host $prod`:`n Enter number then press ENTER
    write-host 1 --> Minor revision
    Write-Host 2 --> Major revision
    $revision["$prod"]=Read-Host
}    
    
    

foreach($product_folder in $products.Keys){
    $books=Get-ChildItem $docroot\$product_folder -Recurse -include *book.xml
    foreach($book in $books){
        update_version_number $book $revision $product_folder
    }
}
