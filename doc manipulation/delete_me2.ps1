."H:\xml_script\include\start.ps1"

$book = "$sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\coding_rules\ch_future_release_checkers.xml"

$book_xml = get_xml $book


foreach ($id in $list) {
    $test_id = ("cert_cpp_$id").tolower()
    
    $xinclude_href = "cert_cpp/$test_id.xml"
    if (-not(test-path $sandbox/matlab/doc/src/toolbox/shareddoc/polyspace/ref/coding_rules/$xinclude_href)) {
        write-host ERROR: $xinclude_href not found
        continue
    }

    $troubleshooting = new_elem "xi:include" $book_xml #.SelectSingleNode("//xi:include[contains(@href,'troubleshooting')]",$ns)
    $troubleshooting.href = "$xinclude_href"
    $troubleshooting.fallback."#comment" = "fallback for $xinclude_href"

    $book_xml.chapter.AppendChild($troubleshooting) | out-null




}
save_noBom $book $book_xml


$sources = Get-ChildItem $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\coding_rules\misra_c_2012\*.xml
$count = 0

foreach ($file in $sources) {


    $xml = get_xml $file
    if ($xml.refentry.info.releaseinfo.introduced -eq "R2021a") { continue }
    $rationale = $xml.SelectSingleNode("//ns:title[contains(.,'Rationale')]", $ns)

    if (-not($rationale.outerxml)) {
        $file.name
        $count++
    }
}
$count



[System.Reflection.Assembly]::LoadWithPartialName("System.windows.forms") | Out-Null

$foldername = New-Object System.Windows.Forms.FolderBrowserDialog
$foldername.Description = "Select a folder"
$foldername.rootfolder = "MyComputer"
$foldername.SelectedPath = $initialDirectory

if ($foldername.ShowDialog() -eq "OK") {
    $folder += $foldername.SelectedPath
}
return $folder

$sources = Get-ChildItem -File $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\coding_rules\ -exclude *.png -recurse
$count = 0
foreach ($file in $sources) {
    $checkout = 0
    $dir = $file.directory
    cd $dir #$file="$directory"+"\"+"$file"
    $xml = get_xml "$file"
    $inc = $xml.SelectNodes("//xi:include", $ns)
    if ($inc.outerxml) {
        foreach ($fallback in $inc) {
            if ($fallback.fallback.HasAttributes) {
                $insert = $xml.CreateElement('xi:fallback', "http://www.w3.org/2001/XInclude" )
                $insert.innerxml = $fallback.fallback.InnerXml
                $fallback.removechild($fallback.fallback)
                $fallback.appendchild($insert)
                #$fallback.fallback.RemoveAllAttributes()
                $checkout += 1
                # $checkout

            }
            
        }



        


    }
    if ($checkout) {
        p4 edit $file
        save_noBOM $file $xml

    }
    
}
$count



$catalog.selectnodes("//check[@implemented='true' and ./mapping[@coverage='Partial']]").id



