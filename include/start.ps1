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
        $elem_name -eq 'object'){

        $elem.Attributes.Append($master_file.CreateAttribute('xlink','href',"http://www.w3.org/1999/xlink")) | Out-Null
        $elem.Attributes.Append($master_file.CreateAttribute('xlink','role',"http://www.w3.org/1999/xlink")) | Out-Null 
        $elem.role="http://docbook.org/xlink/role/olink";       
    
    }

    if($elem_name -eq 'link'){
        $elem.Attributes.Append($master_file.CreateAttribute('xlink','href',"http://www.w3.org/1999/xlink")) | Out-Null
    
        
    }

 
    return $elem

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
                                $sorted_list= $sorted_list | sort { $_.substring(0) }
                                $index=$sorted_list.indexof($new_entry)
                               
                                return $index
                             }

function save_noBOM($path, $xml_object){

    $utf8WithoutBom = New-Object System.Text.UTF8Encoding($false)
    $saveParam = New-Object System.IO.StreamWriter("$path", $false, $utf8WithoutBom)
    $xml_object.Save($saveParam)
    $saveParam.Close()


}

$mapped_drives = Get-WmiObject -Class Win32_MappedLogicalDisk 
$root=$mapped_drives.providername -match 'devel\\sbs'

$root=$mapped_drives.name[$mapped_drives.providername.indexof("$root")]
#Write-host $root
# W: is the drive I have mapped to \\mathworks\devel\sbs
# This would be different to for different users.
$sandboxes=dir $root\21\$user*

if($sandboxes.count -eq 0){
    Write-Host No sandbox found for $user in $root\21
    exit
    }

if($sandboxes.count -eq 1){
    $sandbox=$sandboxes
    }
else{

    Write-host Enter the number corresponding the sandbox you want to use:`n

    $count=0;
    while ($count -lt $sandboxes.count){
        Write-Host ($count+1)"--> "($sandboxes[$count].name)
        $count++
        }

    $sandbox=Read-host

    $sandbox=$sandboxes[$sandbox-1]

    write-host You selected $sandbox
    }
#Set-Variable user $env:USERNAME
#Set-Variable sandbox_path \\mathworks\devel\sbs\21\$user.sandbox\matlab\doc\src\toolbox

$doc_center= ( Select-Xml -Path $sandbox\matlab\doc\tools\Oxygen\frameworks\tmwbook.framework\templates\tmwbook\Release_Notes_Book.xml -XPath / ).Node

$ns= New-Object System.Xml.XmlNamespaceManager($doc_center.NameTable)
$ns.AddNamespace("ns",$doc_center.DocumentElement.xmlns)
$ns.AddNamespace("xlink",$doc_center.DocumentElement.xlink)
$ns.AddNamespace("xi", $doc_center.DocumentElement.xi)
$ns.AddNamespace("mw", $doc_center.DocumentElement.mw)
$ns.AddNamespace("version", $doc_center.DocumentElement.version)

$here=$pwd.path

cd $sandbox