<#
This script asks the user to input a cluster name, but really it should be a BR*****d cluster,
then it uses that to compare the doc mapping for that release to the current mapping on the 
CERT C website here:
https://wiki.sei.cmu.edu/confluence/display/c/Polyspace+Bug+Finder

#>

$release=Read-host "Specify a release a cluster (e.g. BR2018ad)"
set-variable root \\mathworks\devel\jobarchive\$release\latest_pass\matlab 

$doc_center= ( Select-Xml -Path $root\doc\src\toolbox\bugfinder\doc_center\bugfinder_doc_center.xml -XPath / ).Node

$ns= New-Object System.Xml.XmlNamespaceManager($doc_center.NameTable)
$ns.AddNamespace("ns",$doc_center.DocumentElement.xmlns)
$ns.AddNamespace("xlink",$doc_center.DocumentElement.xlink)
$ns.AddNamespace("xi", $doc_center.DocumentElement.xi)
$ns.AddNamespace("mw", $doc_center.DocumentElement.mw)
$ns.AddNamespace("version", $doc_center.DocumentElement.version)


Set-Variable catalogs \\mathworks\devel\jobarchive\BR2018ad\latest_pass\matlab\polyspace\src\shared\definitions\catalogs\;
[xml]$cert_book=Get-Content $catalogs\cert_catalog.xml



$web=Invoke-WebRequest https://wiki.sei.cmu.edu/confluence/display/c/Polyspace+Bug+Finder

$cells=$web.AllElements | where class -eq "confluenceTd"

$numRows=$cells.count/2

$webCheck=@()
$webCert=@()
$webRows=@()
While($numRows -ne 0){

    $text1=$cells[$numRows*2-2].innertext.tolower().trim().replace(" ","")
    $webCheck+=$text1
    $text2=$cells[$numRows*2-1].innertext.split(".")[0]
    $webCert+=$text2
    $webRows+="$text2, $text1"
    $numRows-=1
}

$webRows=$webRows | sort


$table_xml = ( Select-Xml -Path $root\doc\src\toolbox\bugfinder\ug\ch_configure_bug_finder_defect_checkers.xml -XPath / ).Node 

$tableRows=$table_xml.selectnodes("//ns:section[@xml:id='bu4w2wi-1']//ns:tbody/ns:row",$ns)
$docRows=@()
foreach ($tableRow in $tableRows){
$docChecks=@()
    if($tableRow.entry[2]){
        $text1=$tableRow.entry[2].para.runtimecheck.innertext.replace("`n","").replace(" ","").tolower()
        foreach ($x in $text1){
            $text2=$tableRow.entry[0].link.innertext
            $docRows+="$text2, $x"
    
    }


}
    if($tableRow.entry[3]){
        $text1=$tableRow.entry[3].para.runtimecheck.innertext.replace("`n","").replace(" ","").tolower()
        foreach ($x in $text1){
            $text2=$tableRow.entry[0].link.innertext
            $docRows+="$text2, $x"
        }
    } 
}
$docRows=$docRows | sort

$missing=@()

foreach($docRow in $docRows){

    if($webRows -notcontains $docRow){
        $missing+=$docRow}
}

if($missing){
    $missing
}
else{
    Write-host There are no discrepancies between the Polyspace doc `n
    Write-host and the auto-generated page on the CERT C website
}


#$docCheck=$table_xml.selectnodes("//ns:section[@xml:id='bu4w2wi-1']//ns:tbody/ns:row/ns:entry[1]/ns:link",$ns).innertext