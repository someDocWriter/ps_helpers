param ( 
    [Parameter(Mandatory = $true)]
    [string]$redirectto,
    [Parameter(Mandatory = $true)]
    [string]$redirectfrom
)
$include_path = Resolve-path "..\include\start.ps1"
."$include_path"

$rootPath = "$sandbox\matlab\doc\src\toolbox"
$pointedToBooks = Get-ChildItem "$rootPath\$redirectto\*book.xml" -recurse
$pointedToBooks+= Get-ChildItem "$rootPath\$redirectto\*doc_center.xml" -recurse
$pointedFromBooks = Get-ChildItem "$rootPath\$redirectfrom\*book.xml" -recurse
$pointedFromBooks += Get-ChildItem "$rootPath\$redirectfrom\*doc_center.xml" -recurse
function recursive_parser {
    param(
        $filepath,
        $hashtable,
        $book
    )
    
    #this function parses assembly files recursively. This is needed if the assembly files has xinclude categories
    $base = split-path -parent $filepath
    if (-not(test-path $filepath)) { continue }
    #$dir=split-path -parent $path
    $num=$hashtable.count
    $char="."*$num
    Write-host -NoNewline -ForegroundColor Black -BackgroundColor DarkGray "`rWorking $char..."
    
    #$hashtable.count++
    #$count=$filepath.Length
    #while($count+11){Write-Host -NoNewline `b; $count--}
    set-location $base
    $xml = get_xml $filepath
    
    $hashtable += $filepath
    
    
    $doc_center_xincludes = $xml.xml.SelectNodes(".//xi:include[not(contains(@href, 'urn:mathworks'))]", $ns)
    if ($doc_center_xincludes.count) {
        foreach ($doc_center_xinclude in $doc_center_xincludes) {
            #write-host $bar.href
            Set-Location $base
            $href = $doc_center_xinclude.href
            <# try{
                test-path (resolve-path $href)    
                
            }
            catch{
                write-host $file_path does not exist
                continue
            } #>
            $file_path = resolve-path $href
            if ($null -eq $file_path) { continue }
            #$filepath =
            recursive_parser -hashtable $hashtable -filepath $file_path
        
        }
    }
    return $hashtable
}

function getLInkInfo($link){
    $linkHash=@{}
    if ($link.href -notmatch '#') { 
        $linkHash.skip=1
    }
    else{
        $linkHash.skip=0
        
        $href_elems = $link.href -split "#"
        $prod_book = $href_elems[0]

        $link_prod = ($prod_book -split "(?!.+_)_")[0] #regex matches only the last underscore
        $link_book = $prod_book -replace ("$link_prod" + "_"), ""
        $linkID = $href_elems[1]

        $linkHash.link_book="$link_book"
        $linkHash.link_prod="$link_prod"
        $linkHash.linkID="$linkID"
    }

    return $linkHash
        
}
function checkLink($xml, $link) {

    $linkInfo=getLInkInfo $link
    if($linkInfo.skip){return}

    $destinationBook=""
    foreach($key in $destinationIDs.keys){
        if(($destinationIDs.$key.id -match $linkInfo.linkID).length){
            $destinationBook=$key
            break
        }
    }   
    if($destinationBook -eq "doc_center")
        {$destinationBook="doccenter"
        write-host "doc center link is  $($link.href)"
        }    #write-host $destinationBook
        #$destinationBook
    if ($destinationBook.length) {
        if($destinationBook -eq "doccenter"){
            #$link.href
        }
        if ($linkInfo.link_prod -ne $redirectto) {

                #$destinationBook
                $new_href = "$redirectto" + "_" + "$destinationBook" + "#" + "$($linkInfo.linkID)"
                $xml.isCheckedOut++
                write-host Redirecting $link.href to $new_href
                #
                $link.href = "$new_href"

        }

    }

}

$pointedToNodes = @{}
foreach ($pointedToBook in $pointedtoBooks.fullname) {
    if ($pointedToBook -match "rn_book.xml") { continue }

    $pointedToBook -match "\\(ug|ref|gs|csh|install|limitations|doc_center)\\" | Out-Null
    $book_name = $Matches[0] -replace "\\", ''
    if (-not($pointedToNodes.ContainsKey($book_name))) {
        $pointedToNodes.$book_name = @()
    }
    $pointedToNodes.$book_name = recursive_parser -filepath $pointedToBook -hashtable $pointedToNodes.$book_name
}

$pointedFromNodes = @{}
foreach ($pointedFromBook in $pointedFromBooks.fullname) {
    if ($pointedFromBook -match "rn_book.xml") { continue }

    $pointedFromBook -match "\\(ug|ref|gs|csh|install|limitations|doc_center)\\" | Out-Null
    $book_name = $Matches[0] -replace "\\", ''
    if (-not($pointedFromNodes.ContainsKey($book_name))) {
        $pointedFromNodes.$book_name = @()
    }
    $count=0
    $pointedFromNodes.$book_name = recursive_parser -filepath $pointedFromBook -hashtable $pointedFromNodes.$book_name
}

write-host `n
$filterNodes = "name()='section' or name()='refentry' or name()='refsect1' or name()='refsect2' or name()='refsect3' or name()=example or name()='module'"
$destinationIDs = @{}
Foreach ($key in $pointedToNodes.keys) {
    foreach ($filepath in $pointedToNodes.$key | sort -Unique) {
        $xml = get_xml $filepath
        if (-not($destinationIDs.ContainsKey($key))) {
            $destinationIDs.$key = @()
        }
        $destinationIDs.$key += $xml.xml.SelectNodes("//*[@xml:id and $filterNodes]", $ns)


    }
}


$filterLinks = "name()='link' or name()='runtimecheck' or name()='analysisopt' or name()='function'"
foreach ($key in $pointedFromNodes.Keys) {
    foreach ($filepath in $pointedFromNodes.$key | sort -unique) {
        $xml = get_xml $filepath
        foreach ($link in $xml.xml.SelectNodes("//*[@xlink:href and not(ancestor::ns:examplelinks) and $filterLinks]", $ns)) {
            #$link.href
            checkLink $xml $link
        }
        if($xml.isCheckedOut){
            #p4 edit $xml.path | out-null
            #save_noBOM $xml
        }
    }
}

Set-Location $PSScriptRoot



