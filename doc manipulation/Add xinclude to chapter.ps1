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
$list=@()
$arr=@{}
foreach($file in $files.name) {
    [xml]$xml=get-content $relative_path\$file
    $refname=$xml.refentry.refnamediv.refname.trim()
    $arr["$refname"]="$relative_path/$file"
}
foreach($file in $files.name){
    
   if(-not($chapter.SelectSingleNode("//xi:include[contains(@href,'/$file')]",$ns))){
        #$file
        [xml]$xml=get-content $relative_path\$file
        $new_refname=$xml.refentry.refnamediv.refname.trim()

        $xinclude=new_elem 'xi:include' $chapter
                
        $xinclude.SetAttribute('xmlns:xi',$doc_center.DocumentElement.xi)
        $xinclude_path_href="$relative_path/$file"
        $xinclude.href=$xinclude_path_href

        $fallback=new_elem 'xi:fallback' $chapter
        $fallback.AppendChild($chapter.CreateComment("Fallback for $xinclude_path_href")) | Out-Null

        $xinclude.AppendChild($fallback) | out-null

        $xincludes=$chapter.SelectNodes("//xi:include[contains(@href, '$relative_path')]",$ns)

        if (-not($xincludes.count)) {
            $chapter.chapter.appendchild($xinclude) | out-null
        }
        else{
            $list=@()
            foreach($path in $xincludes.href){
                [xml]$xml=Get-Content $path
                $list+=$xml.refentry.refnamediv.refname.trim()
            
            }
            $list=$list | sort { $_.substring(0) }
            $new_list=@()
            $new_list+=$list
            $new_list+=$new_refname
            $new_list=$new_list | sort { $_.substring(0) }
            $index=$new_list.IndexOf($new_refname)
            if($index -lt $list.count){
                $refname=$list[$index]
                if($list.count -eq 1) {$refname=$list}
                $xinclude_index=$xincludes.href.indexof($arr.$refname)
                $chapter.chapter.insertbefore($xinclude, $xincludes[$xinclude_index]) | Out-Null
            }
            else {$chapter.chapter.AppendChild($xinclude) }
        }

    }
   
}



save_noBOM $chapter_path $chapter











