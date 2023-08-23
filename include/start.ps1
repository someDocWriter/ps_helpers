<#  Call this script at the start of every file.
    It asks user input to select the path to the sandbox.
    Then it uses the bugfinder assembly file to import 
    all the necessary namespace variables. #>


$user = $env:USERNAME
function new_elem ($elem_name, $master_file) {
    <# createelement method requires a valid master_file (xml object) 
                                                    xml elements created from different master_files cannot
                                                    interact with each other (append...) #>

    if ($elem_name -eq "xi:include") {
        $elem = $master_file.CreateElement($elem_name, "http://www.w3.org/2001/XInclude" );
        $fallback = $master_file.CreateElement("xi:fallback", "http://www.w3.org/2001/XInclude" );
        $fallback.appendchild($master_file.createcomment("fallback for ")) | out-null
        
        $elem.appendchild($fallback) | Out-Null
        $elem.Attributes.Append($master_file.CreateAttribute('href')) | Out-Null
    }
    else {
        $elem = $master_file.CreateElement($elem_name, "http://docbook.org/ns/docbook" );
    }
    
    if ($elem_name -eq 'runtimecheck' -or 
        $elem_name -eq 'analysisopt' -or 
        $elem_name -eq 'function' -or 
        $elem_name -eq 'class' -or 
        $elem_name -eq 'sysobj' -or 
        $elem_name -eq 'property' -or
        $elem_name -eq 'link' -or  
        $elem_name -eq 'object') {

        $elem.Attributes.Append($master_file.CreateAttribute('xlink', 'href', "http://www.w3.org/1999/xlink")) | Out-Null
        $elem.Attributes.Append($master_file.CreateAttribute('xlink', 'role', "http://www.w3.org/1999/xlink")) | Out-Null 
        $elem.role = "http://docbook.org/xlink/role/olink";       
    
    }

    return $elem

}

function titled_elem($elem_name, $title, $master_file){
    $elem=new_elem $elem_name $master_file
    $elem_title=new_elem 'title' $master_file
    $elem_title.innertext="$title"
    $elem.appendchild($elem_title) | Out-Null

    return $elem

}

function append_to_elem {
    param([System.Xml.XmlLinkedNode]$name, [System.Xml.XmlLinkedNode[]]$array)
    foreach($item in $array) {
    $name.appendchild($item) |out-null

    }
 
    }

function getText($element){

    $output=""
    if($element.gettype().name -eq 'String'){
        $output=$element
    
    }
    else{
        $output=$element.innertext
    
    }
    $output=$output.trim()

    #$output=$output.trim()
    #write-host $output

    $output=$output.replace("`n", " ") -replace "\s+", " "

    return $output
    

}

function xinclude_to_insert($book_xml,$book_path, $file_path){

    $here= Get-Location
    set-location (Get-Item $book_path).Directory
    $href=Resolve-Path -relative $file_path

    $xinclude=new_elem 'xi:include' $book_xml
    $href=$href.replace("\","/")
    $xinclude.href="$href"

    $fallback=new_elem "xi:fallback" $book_xml
    $fallback.appendchild($book_xml.CreateComment("fallback for $href")) | out-null

    $xinclude.AppendChild($fallback) | out-null

    set-location $here


    return $xinclude



}
function isListSorted( $a ){
#takes a list, and compares it element by element to that same list sorted
#if there is a mismatch function returns 1
#if the list was sorted there is no mismatch and function returns 0
#This is terribly innefficient for large lists
    $count=0
    $b=$a | sort
    while($count -lt $a.count){
        if($a[$count] -ne $b[$count]){
            return 1
        }
        $count++
    }
    return 0
}

function get_xml($path){
    $xmlObj=@{}
    $xml=( Select-Xml -Path $path -XPath / ).Node;
    $xml.PreserveWhitespace=$true

    $xmlObj.xml=$xml
    $xmlObj.path=$path
    $xmlObj.isCheckedOut=0
    return $xmlObj;

}
function checkout($xmlObj){
    if($xmlObj.isCheckedOut -eq 0){
        p4 edit $xmlObj.path | out-null
        $xml.isCheckedOut+=1
    }
}

function Previous_sibling ($node){
    $sibling=$node.PreviousSibling
    while($sibling.nodetype -eq 'Whitespace'){
        $sibling=$sibling.previoussibling
    }
    return $sibling

   } #Get previous sibling, if it's whitespace, get its previous sibling

function Next_sibling ($node){
    $sibling=$node.NextSibling
    while($sibling.nodetype -eq 'Whitespace'){
        $sibling=$sibling.nextsibling
    }
    return $sibling

   } #Get next sibling, if it's whitespace, get its next sibling

function list_sort($list, $new_entry){
    $sorted_list=@()

    foreach ($text in $list){$sorted_list+=$text}
    $sorted_list+=$new_entry
    $sorted_list= $sorted_list | Sort-Object { $_.substring(0) }
    $index=$sorted_list.indexof($new_entry)
    
    return $index
    }

function progress_bar($current, $total){
    [int]$percent=($current/$total)*100;
    Write-Progress -Activity "Working..." -Status "Progress: $percent%" -PercentComplete $percent
    return $current+=1;
}

function save_noBOM($filepath, $xml_object) {

    if ($PSBoundParameters.count -eq 1 -and 
        $PSBoundParameters.filepath.getType().Name -eq "Hashtable") {
        
        $filepath = $PSBoundParameters.filepath.path
        $xml_object = $PSBoundParameters.filepath.xml
        
    }
    $utf8WithoutBom = New-Object System.Text.UTF8Encoding($false)
    $saveParam = New-Object System.IO.StreamWriter("$filepath", $false, $utf8WithoutBom)
    $xml_object.Save($saveParam)
    $saveParam.Close() 
}

function relativepath($from, $to){
    

    $from=$from.split('\')
    $to=$to.split('\')

    $x=diff $from $to
    if($x -eq $null) { $path="./"; return $path}
    else{
        $y=$x.count
        if($y -eq $null) { $y=0}
        $path=""
        $go_up=""
        $go_down=""

        while($y -ge 0) {
            $inputobject=$x[$y].inputobject
            $sideindicator=$x[$y].sideindicator

            if($inputobject){
                if($sideindicator -eq "=>"){
                    $go_down=[string]$inputobject+"/"+$go_down
                }
                if($sideindicator -eq "<="){
                    $go_up="../"+$go_up
                }
        
            } 
            $path=$go_up+$go_down
            $path=$path.replace("//", "/")
            if($path[0] -eq "/") { $path="."+$path}
            $y--
        }
        return $path   
     }



}

function short2long($shortname){

    $path="//mathworks/devel/jobarchive/Bpolyspace_mbd/latest_pass/matlab/resources/polyspace/en/gui/checks.xml"
    $shortname=$shortname.tolower().trim()
    [xml]$xml=get-content $path
    return $xml.SelectSingleNode("//entry[@key='$shortname']").innertext


}
set-location $PSScriptRoot
$sandbox_script_path=resolve-path ".\sandbox_prompt.ps1"
# Call script that creates a select sandbox popup
."$sandbox_script_path"





