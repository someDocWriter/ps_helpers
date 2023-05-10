."H:\xml_script\include\start.ps1"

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


$chapter=get_xml $chapter_path


$files=( dir $file_path\*.xml)
<#
$files=@()
foreach($file1 in $files1){
    [xml]$xml=get-content $file1
    $text=$xml.selectsinglenode("//ns:emphasis[text()='Group:']", $ns).NextSibling.InnerText.trim().tolower()
    if($text -eq 'cryptography'){
        $files+=$file1
    }

}#>

cd $chapter_directory
$relative_path=relativepath $chapter_directory $file_path
$relative_path=$relative_path.replace("\","/")
#$relative_path="./"+$relative_path
$list=@()
$arr=@{}
foreach($file in $files) {
    [xml]$xml=get-content $file
    $refname=$xml.refentry.refnamediv.refname.trim()
    $arr["$refname"]="$relative_path"+$file.name
}
foreach($file in $files){
    $filename=$file.name
   if(-not($chapter.xml.SelectSingleNode("//xi:include[contains(@href,'/$filename')]",$ns))){
        #$file
        [xml]$xml=get-content $file
        $new_refname=$xml.refentry.refnamediv.refname.trim()
        #$group=$xml.SelectSingleNode("//ns:emphasis[text()='Group:']",$ns).NextSibling.innertext.trim()
       

        

        $xinclude=new_elem 'xi:include' $chapter.xml
                
        $xinclude.SetAttribute('xmlns:xi',$doc_center.DocumentElement.xi)
        $xinclude_path_href="$relative_path"+$file.name
        $xinclude.href=$xinclude_path_href

        $fallback=new_elem 'xi:fallback' $chapter.xml
        $fallback.AppendChild($chapter.xml.CreateComment("Fallback for $xinclude_path_href")) | Out-Null

        $xinclude.AppendChild($fallback) | out-null

        $xincludes=$chapter.xml.SelectNodes("//xi:include[contains(@href, 'autosar_cpp14/')]",$ns)

        $section=$chapter.xml.chapter #.SelectSingleNode("//ns:section[./ns:title[text()='$group']]", $ns)

        if (-not($xincludes.count)) {
            $section.appendchild($xinclude) | out-null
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

                $xincludes.parentnode.insertbefore($xinclude, $xincludes[$xinclude_index]) | Out-Null
            }
            else { $xincludes.parentnode.AppendChild($xinclude) | out-null }
        }

    }
   
}



save_noBOM $chapter_path $chapter.xml

<#
[hashtable]$category_num=@{};
$category_num["Declarations and Initialization (DCL)"]="01. Declarations and Initialization (DCL)";
$category_num["Expressions (EXP)"]="02. Expressions (EXP)";
$category_num["Integers (INT)"]="03. Integers (INT)";
$category_num["Containers (CTR)"]="04. Containers (CTR)";
$category_num["Characters and Strings (STR)"]="05. Characters and Strings (STR)";
$category_num["Memory Management (MEM)"]="06. Memory Management (MEM)";
$category_num["Input Output (FIO)"]="07. Input Output (FIO)";
$category_num["Exceptions and Error Handling (ERR)"]="08. Exceptions and Error Handling (ERR))";
$category_num["Object Oriented Programming (OOP)"]="09. Object Oriented Programming (OOP))";
$category_num["Concurrency (CON)"]="10. Concurrency (CON)";
$category_num["Miscellaneous (MSC)"]="49. Miscellaneous (MSC)";

$chapter=get_xml .\matlab\doc\src\toolbox\shareddoc\polyspace\ref\coding_rules\ch_cert_cpp.xml

    foreach($sec_title in $category_num.Values | sort){
            $sub_section=new_elem 'section' $chapter
            $title=new_elem 'title' $chapter
            $title.innertext="$sec_title"
            $sub_section.AppendChild($title) | out-null
            $chapter.chapter.AppendChild($sub_section) | out-null

            }
$sections=$chapter.selectnodes("//ns:section", $ns)

Foreach($section in $sections){

        if($section.title.innertext -match 'Rules'){
            $sub_section=new_elem 'section' $chapter
            $title=new_elem 'title' $chapter
            $title.innertext="Rule $sec_title"
            $sub_section.AppendChild($title) | out-null
            $section.AppendChild($sub_section) | out-null
            
        
        }
        else{
            $sub_section=new_elem 'section' $chapter
            $title=new_elem 'title' $chapter
            $title.innertext="Rec. $sec_title"
            $sub_section.AppendChild($title) | out-null
            $section.AppendChild($sub_section) | out-null        
        
        }
        


    }



save_noBOM W:\21\nbenatma.19a6\matlab\doc\src\toolbox\shareddoc\polyspace\ref\coding_rules\ch_cert_cpp.xml $chapter#>











