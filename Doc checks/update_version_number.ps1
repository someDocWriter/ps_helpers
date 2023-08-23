param(
    [Parameter(Mandatory=$true)]$version,
    $productFolder
)
write-host $PSScriptRoot
$currentDir=get-location
set-location $PSScriptRoot
$start_script_path=Resolve-Path "..\include\start.ps1"
."$start_script_path"
function update_version_number($book, $product_folder){
    write-host Editing $book...
    $xml=get_xml $book

    $revhistory=$xml.xml.SelectSingleNode("//ns:revhistory",$ns)
    if(-not($revhistory.innerxml)){write-host $xml.path has no revision history section;return}

    $revision= new_elem "revision" $xml.xml #

    $revnumber=new_elem "revnumber" $xml.xml# <revnumber>Online only</revnumber>
    $revnumber.innertext="Online Only"

    $date= new_elem "date" $xml.xml
    $date.innertext="MMMM YYYY"
    
    $revremark=new_elem "revremark" $xml.xml
    $revremark.innertext="Revised for Version VV.v (RRRR.r)"
    if($product_folder -eq "bugfinder"){
        $revremark.InnerText =$revremark.InnerText -replace "Version", "Polyspace Bug Finder and Polyspace Bug Finder Server Version"
    }
    if($product_folder -eq "codeprover"){
        $revremark.InnerText =$revremark.InnerText -replace "Version", "Polyspace Code Prover and Polyspace Code Prover Server Version"
    }

    checkout $xml
    
    $year=[int]($version -split "\.")[0]+ 2000   
    $date.innertext=$date.innertext -replace "YYYY","$year"
    switch(($version -split "\.")[1]){
        1 {
            $date.innertext=$date.innertext -replace "MMMM","March"
            $revremark.innertext=($revremark.innertext -replace "VV.v", "$version")  -replace "RRRR.r",("R"+"$year"+"a")
            break
                          
        }
        2 {
            $date.innertext=$date.innertext -replace "MMMM","September"
            $revremark.innertext=($revremark.innertext -replace "VV.v", "$version") -replace "RRRR.r",("R"+"$year"+"b")
            break
                          
        }
        
    
    }
    append_to_elem $revision @($revnumber, $date, $revremark)
    #$revision.date=$date
    #$revision.revremark=$reveremark

    $revhistory.appendchild($revision)| out-null

    $obj= New-Object System.IO.StringWriter
    $xmlWriter=new-object System.Xml.XmlTextWriter($obj)
    $xmlWriter.Formatting="Indented"
    $xmlWriter.Indentation=1
    $revision.WriteContentTo($xmlWriter)
    $formattedXML=$obj.ToString()

    $revision.innerxml=$formattedXML


    #save_noBOM $xml

}
$docroot = "$sandbox\matlab\doc\src\toolbox"

 #Make hashtable of product name and corresponding folder in doc/src/toolbox

$productFolderHash=@{}

$productFolderHash["bugfinder"]="Polyspace Bug Finder and Polyspace Bug Finder Server"
$productFolderHash["codeprover"]="Polyspace Code Prover and Polyspace Code Prover Server"
$productFolderHash["polyspace_test"]="Polyspace Test"
$productFolderHash["polyspace_access"]="Polyspace Access"
$productFolderHash["polyspace"]="Polyspace for ADA"


if($null -eq $productFolder){
    $productToUpdate=$productFolderHash.Keys
}
else{
    $productToUpdate=$productFolder
}
foreach($productFolder in $productToUpdate){
    $books=Get-ChildItem $docroot\$productFolder -Recurse -include *book.xml
    foreach($book in $books.fullname){
        update_version_number $book $productFolder

        
    }
}

set-location $currentDir