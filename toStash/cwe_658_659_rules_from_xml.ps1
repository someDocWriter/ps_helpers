<#
    Parse file downloaded from CWE website to extract number of 658 and 659 CWE rules.
    This number is listed on the website, but only for the latest version of the CWE standard.

#>

$file="D:\R2021b\CWE\cwec_v4.3.xml\cwec_v4.3.xml"
$catalog="//mathworks/devel/jobarchive/BR2021bd/latest_pass/matlab/polyspace/src/shared/definitions/catalogs/cwe_catalog.xml"

[xml]$xml=Get-Content $file



$ns1=New-Object System.Xml.XmlNamespaceManager($xml.NameTable)
$ns1.AddNamespace("Name", $xml.DocumentElement.Name)                                       
$ns1.AddNamespace("Version", $xml.DocumentElement.Version)                                 
$ns1.AddNamespace("Date", $xml.DocumentElement.Date)                                       
$ns1.AddNamespace("ns", $xml.DocumentElement.xmlns)                                        
$ns1.AddNamespace("xsi", $xml.DocumentElement.xsi)                                         
$ns1.AddNamespace("schemaLocation", $xml.DocumentElement.schemaLocation)                   
$ns1.AddNamespace("xhtml", $xml.DocumentElement.xhtml)                                     
$ns1.AddNamespace("Weaknesses", $xml.DocumentElement.Weaknesses)                           
$ns1.AddNamespace("Categories", $xml.DocumentElement.Categories)                           
$ns1.AddNamespace("Views", $xml.DocumentElement.Views)                                     
$ns1.AddNamespace("External_References", $xml.DocumentElement.External_References) 



$658_ids=$xml.SelectNodes("//ns:Weakness[.//ns:Language[@Name='C']]", $ns1).id
$659_ids=$xml.SelectNodes("//ns:Weakness[.//ns:Language[@Name='C++']]", $ns1).id

[xml]$xml_catalog=get-content $catalog
$count=0

foreach($id in $658_ids){
    $cwe_id="CWE-"+$id

    if($xml_catalog.SelectSingleNode("//check[@id='$cwe_id']").mapping.outerxml.length){
        $id
        $count++
        #$id
    }


}

write-host $count out of $658_ids.count


$count=0

foreach($id in $659_ids){
    $cwe_id="CWE-"+$id

    if($xml_catalog.SelectSingleNode("//check[@id='$cwe_id']").mapping.outerxml.length){
        $id
        $count++

    }


}

write-host $count out of $659_ids.count