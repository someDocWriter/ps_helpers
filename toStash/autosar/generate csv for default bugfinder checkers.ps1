<#
For all bugfinder defect ref pages, if the "Default:" field
is "on", grab checker name, command line name, and write it to
a csv file (delimiter is @) with the name of the checker a link 
to the ref page html.
#>

."\\mathworks\Public\Nadjib_Benatmane\scripts\include\start.ps1"

$files=(dir \\mathworks\devel\jobarchive\BR2018bd\latest_pass\matlab\doc\src\toolbox\bugfinder\ref\checks\*.xml)
$count=0;
foreach($file in $files.name){

    [xml]$xml=Get-Content $sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\$file

    $default=$xml.SelectSingleNode("//ns:emphasis[text()='Default:']",$ns).parentnode
    $text=$default.'#text'.trim().tolower()
    
    if ($text -eq 'on'){
        
        $name=$xml.refentry.refnamediv.refname
        $link_name=$name.replace(" ","").tolower()
        $cl_name=$default.nextsibling.literal
        $count=$count+1
        $ref_link='"'+"https://www.mathworks.com/help/bugfinder/ref/$link_name.html"+'", "'+$name+'"'

        "$cl_name@=HYPERLINK($ref_link)">>C:\Users\nbenatma\Desktop\foo.csv
    }


}

$count