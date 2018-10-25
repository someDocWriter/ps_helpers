."C:\Users\nbenatma\Desktop\xml_scripts\include\start.ps1"

$root="$sandbox\matlab\doc\src\toolbox"
$chapter_path=Read-Host -Prompt "Enter path of chapter file relative to $root\:`n"
$chapter_path="$root\$chapter_path".Replace("\\","\")
if(-not(Test-Path $chapter_path -PathType leaf)){
    Write-Host Path is not a file. Try again.
    return

}

p4 edit $chapter_path

$chapter_directory=$chapter_path.Substring(0,$chapter_path.LastIndexOf("\"))

$file_path=Read-Host -Prompt "Enter folder path of files to xinclude relative to $root\:`n"
$file_path="$root\$file_path".Replace("\\","\")


$chapter=(Select-Xml -path $chapter_path -XPath /).Node

$files=( dir $file_path\*.xml)
Set-Location $chapter_directory
$relative_path=Resolve-Path -path $file_path -relative
$relative_path=$relative_path.replace("\","/")

foreach($file in ($files.name |sort )){


    if(-not($chapter.SelectSingleNode("//xi:include[contains(@href,'/$file')]",$ns))){
        #$file
    
        $xinclude=new_elem 'xi:include' $chapter
                
        $xinclude.SetAttribute('xmlns:xi',$doc_center.DocumentElement.xi)
        $xinclude_path_href="$relative_path/$file"
        $xinclude.href=$xinclude_path_href

        $fallback=new_elem 'xi:fallback' $chapter
        $fallback.AppendChild($chapter.CreateComment("Fallback for $xinclude_path_href")) | Out-Null

        $xinclude.AppendChild($fallback) | out-null

        $xincludes=$chapter.SelectNodes("//xi:include[contains(@href, '$relative_path')]",$ns)
        $list=$xincludes.href
        $index=list_sort $list $xinclude_path_href

        $chapter.chapter.insertbefore($xinclude, $xincludes[$index]) | Out-Null
    }
   
}



save_noBOM $chapter_path $chapter











