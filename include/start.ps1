<#  Call this script at the start of every file.
    It asks user input to select the path to the sandbox.
    Then it uses the bugfinder assembly file to import 
    all the necessary namespace variables. #>


$user = $env:USERNAME
function new_elem ($elem_name, $master_file) { <# createelement method requires a valid master_file (xml object) 
                                                    xml elements created from different master_files cannot
                                                    interact with each other (append...) #>

    if($elem_name -eq "xi:include"){
        $elem=$master_file.CreateElement($elem_name,"http://www.w3.org/2001/XInclude" );
        $elem.Attributes.Append($master_file.CreateAttribute('href')) | Out-Null
    }
    else{
        $elem=$master_file.CreateElement($elem_name,"http://docbook.org/ns/docbook" );
    }
    
    if($elem_name -eq 'runtimecheck' -or 
        $elem_name -eq 'analysisopt' -or 
        $elem_name -eq 'function' -or 
        $elem_name -eq 'class' -or 
        $elem_name -eq 'sysobj' -or 
        $elem_name -eq 'property' -or
        $elem_name -eq 'link' -or  
        $elem_name -eq 'object'){

        $elem.Attributes.Append($master_file.CreateAttribute('xlink','href',"http://www.w3.org/1999/xlink")) | Out-Null
        $elem.Attributes.Append($master_file.CreateAttribute('xlink','role',"http://www.w3.org/1999/xlink")) | Out-Null 
        $elem.role="http://docbook.org/xlink/role/olink";       
    
    }



 
    return $elem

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

function get_xml($path){

    $xml=( Select-Xml -Path $path -XPath / ).Node;
    return $xml;

}

function Previous_sibling ($node){
    $node.previoussibling
    if ($node.previoussibling.nodetype -eq 'Whitespace'){
    
        $node.previoussibling.previoussibling
    }
   } #Get previous sibling, if it's whitespace, get its previous sibling

function Next_sibling ($node){
    $node.nextsibling
    if ($node.nextsibling.nodetype -eq 'Whitespace'){
    
        $node.nextsibling.nextsibling
    }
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

function save_noBOM($path, $xml_object){

    $utf8WithoutBom = New-Object System.Text.UTF8Encoding($false)
    $saveParam = New-Object System.IO.StreamWriter("$path", $false, $utf8WithoutBom)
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

    $path="//mathworks/devel/jobarchive/Bpolyspace_core/latest_pass/matlab/resources/polyspace/en/gui/checks.xml"
    $shortname=$shortname.tolower().trim()
    [xml]$xml=get-content $path
    return $xml.SelectSingleNode("//entry[@key='$shortname']").innertext


}

# Select sandbox to use.

#(cmd /c "p4 clients -u $user >> C:\Windows\Temp\temp.txt") | out-null
#$roots=get-content C:\Windows\Temp\temp.txt
#rm C:\Windows\Temp\temp.txt

$roots=(p4 clients -u $user)
if($roots.count -eq 0){
    write-host No sandbox found for $user
    write-host Create a sandbox or check that
    Write-host logged in to perforce
    exit
}

$sandboxes=@()

for($i=1; $i -lt $roots.count; $i++){
    $root=($roots[$i]-split "(root )")[2]
    $root=($root -split "( 'Created)")[0].trim()
    $sandboxes+=$root
}
if($sandboxes.count -eq 1) {$sandbox=$sandboxes}
else{
    Write-host Enter the number corresponding the sandbox you want to use:`n
    for($i=1; $i -le $sandboxes.count; $i++){
        write-host $i --> $sandboxes[$i-1]
    
    }
    $sandbox=Read-host
    $sandbox=$sandboxes[$sandbox-1]
}

$sandbox=[string]$sandbox
Write-host You are using sandbox $sandbox

#Import xml namespace

$doc_center= ( Select-Xml -Path $sandbox\matlab\doc\tools\Oxygen\frameworks\tmwbook.framework\templates\tmwbook\Release_Notes_Book.xml -XPath / ).Node

$ns= New-Object System.Xml.XmlNamespaceManager($doc_center.NameTable)
$ns.AddNamespace("ns",$doc_center.DocumentElement.xmlns)
$ns.AddNamespace("xlink",$doc_center.DocumentElement.xlink)
$ns.AddNamespace("xi", $doc_center.DocumentElement.xi)
$ns.AddNamespace("mw", $doc_center.DocumentElement.mw)
$ns.AddNamespace("version", $doc_center.DocumentElement.version)

$here=$pwd.path

Set-Location $sandbox



