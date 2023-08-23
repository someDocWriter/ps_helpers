<# Unlikely to need this script beyond 22b as CWE support will be native (no more table)
Parse cwe_catalog.xml and the checker files in shareddoc/polyspace/ref/bugfinder_ref
Create 2 hashtables:
1. List of cwe rules and their mapped checkers
2. list of checker gui names and their xml ids
 #>

."H:\xml_script\include\start.ps1"

$cwe_catalog_path = "//mathworks/devel/jobarchive/Bpolyspace_mbd/latest_pass/matlab/polyspace/src/shared/definitions/catalogs/cwe_catalog.xml"
$defects = "//mathworks/devel/jobarchive/Bpolyspace_mbd/latest_pass/matlab/polyspace/src/shared/definitions/catalogs/defects_catalog.xml"

[xml]$cwe_catalog = get-content $cwe_catalog_path
[xml]$def_catalog = get-content $defects
$checker_files=Get-ChildItem $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\checks\bugfinder\*.xml

#Exract list of CWE 658 and 659 rules from XML obtained on CWE website
# This will require some maintenance as the version will need to be updated.
[xml]$cwe_website_xml=get-content D:\R2022b\CWE\cwec_v4.6.xml\cwec_v4.6.xml

$ns=new-object System.Xml.XmlNamespaceManager($cwe_website_xml.NameTable)
$ns.AddNamespace("ns",$cwe_website_xml.DocumentElement.xmlns)

$cwe658=$xml.SelectNodes("//ns:Language[@Name='C']", $ns).parentnode.parentnode.ID
$cwe659=$xml.SelectNodes("//ns:Language[@Name='C++']", $ns).parentnode.parentnode.ID

$sorted658=@()
$cwe658 | ForEach-Object{$sorted658+=[int]$_}
$sorted658=($sorted658 | sort)

$sorted659=@()
$cwe659 | ForEach-Object{$sorted659+=[int]$_}
$sorted659=($sorted659 | sort)

#Create mapping between checker cmd name and checker GUI name and xml ref Id pair
$title_id_mapping = @{}


foreach ($checker_file in $checker_files) {
    $checker_xml = get_xml $checker_file.fullname
    #$checker_file.name
    $cmd=$checker_xml.xml.Selectsinglenode("//ns:member
        [contains(.,'Command-Line Syntax:')]", 
        $ns).literal.tolower()

    
    $link_id = $checker_xml.xml.refentry.id
    $title = $checker_xml.xml.refentry.refmeta.InnerText -replace "\n", " " -replace "\s+", " "
    $title_id_mapping += @{"$cmd" = @{
            "$link_id" = $title
        }
    }

}

#extract list of implemented CWE rules and the checkers they are mapped to
$cwe_rules = $cwe_catalog.SelectNodes("//check[./mapping]")
[hashtable]$cwe_mapping = @{}

foreach ($cwe_rule in $cwe_rules) {
    #write-host `n
    $cwe_id = $cwe_rule.id
    $mappings = $cwe_rule.selectnodes(".//mapping")
    #$mappings.count
    foreach ($mapping in $mappings) {
        $title=$mapping.ids.tolower()
          $cwe_mapping["$cwe_id"] += "$title%"
    }

}

#Load CWE mapping table from the doc
$cwe_doc=get_xml "$sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ug\configuration\shared\ch_configure_bug_finder_defect_checkers.xml"
$cwe_doc_table=$cwe_doc.xml.SelectSingleNode("//ns:section[@xml:id='bvk014h']//ns:tbody", $ns)

if($cwe_rules.count -ne ($cwe_doc_table.row.count - 2)){
    
    $idFromCatalog=$cwe_rules.id -replace "CWE-", ""
    $idFromTable=$cwe_doc_table.row.entry.link.innertext
    $diff=Compare-Object $idFromCatalog $idFromTable 
    foreach($line in $diff | ? {$_.inputObject -ne ""}){
        write-host $line.InputObject $line.SideIndicator
    }

    Write-Warning "Number of mapped CWE rules and number of rows in the table do not match"
    exit
}
foreach($row in $cwe_doc_table.row){

    $id=$row.entry[0].innertext
    if($id -match "(658)|(659)"){continue}
    $id=("CWE-"+$id).trim()
    $runtimechecks=$row.selectnodes(".//ns:runtimecheck", $ns)
    $titlesFromCatalog=@()
    $cmdsFromCatalog=$cwe_mapping["$id"] -split "%" | Where-Object {$_ -ne ""}
    foreach($cmd in $cmdsFromCatalog){
        $titlesFromCatalog+=$title_id_mapping.$cmd.Values.trim()
    }

    # if($runtimechecks.count -ne $titlesFromCatalog.count){
    #     write-host "Discrepancy in rule count for $id"
    # }
    $titlesFromDoc=$runtimechecks.innertext -replace "\n", " " -replace "\s+", " "
    if($titlesFromCatalog.count -ne $titlesFromDoc.count){

    }
        $id
    Compare-Object ($titlesFromCatalog | sort) ($titlesFromDoc | sort)

}