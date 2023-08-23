<# TODO:
Keep working on this script to make it more user friendly.
Need to add start script and probably parameters  #>

[xml]$guiCatalog = get-content "//mathworks/devel/jobarchive/Bpolyspace_core/latest_pass/matlab/resources/polyspace/en/gui/checks.xml"
$entries = $guiCatalog.SelectNodes("//entry")
$checker_files = Get-ChildItem $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\checks\bugfinder\*.xml

#Skiplist: There is a good reason the refname or refentry
# does not match the GUI name

$skipList = @(
    "check_bad_equal_use.xml",
    "check_bad_equal_equal_use.xml",
    "check_useless_include.xml"
)

foreach ($checker_file in $checker_files) {
    if ($skipList -contains $checker_file.Name) { continue }
    $hasInnerXml = 0
    $isCheckedOut = 0

    $xml = get_xml $checker_file.fullname
    $cmd = $xml.xml.SelectNodes("//ns:member
    [contains(.,'Command-Line Syntax:')]", 
        $ns).literal.tolower()
    $entry = $guiCatalog.SelectSingleNode("//entry[@key='$cmd']")
    $catalog_title = $entry.InnerText -replace "\n", " " -replace "\s+", " "
    $doc_refentry = $xml.xml.refentry.refmeta.refentrytitle
    if ($doc_refentry.innerxml) {
        $hasInnerXml++
        $doc_refentry = $doc_refentry.innertext
    }
    $doc_refname = $xml.xml.refentry.refnamediv.refname
    if ($doc_refname.innerxml) {
        $hasInnerXml++
        $doc_refname = $doc_refname.innertext
    }

    $doc_refentry = $doc_refentry -replace "\n", " " -replace "\s+", " "
    $doc_refname = $doc_refname -replace "\n", " " -replace "\s+", " "

    #if($doc_refentry -ne $doc_refname){
    #    $checker_file.FullName
    #    write-host refentry and refname do not match}
    if ($catalog_title -ne $doc_refentry -or $catalog_title -ne $doc_refname) {
        #$checker_file.FullName
        #write-host refentry does not match GUI name
        if ($hasInnerXml) { write-host $checker_file.FullName mismatch, fix manually due to innerxml }
        else {
            if ($isCheckedOut -eq 0) {
                $isCheckedOut++
                p4 edit $checker_file.FullName
            }
            if ($xml.xml.refentry.refmeta.refentrytitle -ne $catalog_title) {
                $xml.xml.refentry.refmeta.refentrytitle = $catalog_title
            } 
            if ($xml.xml.refentry.refnamediv.refname -ne $catalog_title) {
                $xml.xml.refentry.refnamediv.refname = $catalog_title
                
            }
        
        }
    }
    if ($isCheckedOut) {
        save_noBOM $checker_file.FullName $xml.xml
    }

}