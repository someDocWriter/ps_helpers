<#
Automated refactoring of xml files. ADA options file had all the options listed as <section>s
Script reads each section and creates a new <refentry> with the content mapped accordingly. The 
script preserves the xml IDs. Anirban did this transformation manually, but this is good to have.

#>


."C:\Users\nbenatma\Desktop\xml_scripts\include\start.ps1"

$file_xml= ( Select-Xml -Path $sandbox\matlab\doc\src\toolbox\polyspace\ada_ref\options.xml -XPath / ).Node;

$sections=$file_xml.SelectNodes("ns:chapter/ns:section", $ns);

foreach($section in $sections){

    #$chunkname=$section.chunckname
    $id=$section.id
    if($section.title.haschildnodes -eq "True"){
        $title=$section.title.innertext
    }
    else{
        $title=$section.title        
    }
    
    $anchor=$section.anchor.clone()

    $refentry=new_elem 'refentry' $file_xml
    #$refentry.Attributes.Append($file_xml.CreateAttribute('chunkname'))
    $refentry.Attributes.Append($file_xml.CreateAttribute('role'))
    $refentry.Attributes.Append($file_xml.CreateAttribute('xml:id'))
    #$refentry.chunkname="$chunkname"
    $refentry.id=$id
    $refentry.role="analysisopt"

    $info=new_elem 'info' $file_xml
    $info.appendchild($anchor)
    $refentry.AppendChild($info)

    $refmeta=new_elem 'refmeta' $file_xml
    $refentrytitle=new_elem 'refentrytitle' $file_xml
    $refentrytitle.innertext="$title"
    $refmeta.appendchild($refentrytitle)
    $refentry.appendchild($refmeta)

    $refnamediv=new_elem 'refnamediv' $file_xml
    $refname=new_elem 'refname' $file_xml
    $refname.innertext="$title"
    $refnamediv.appendchild($refname)
    $refpurpose=new_elem 'refpurpose' $file_xml
    $refnamediv.appendchild($refpurpose)
    $refentry.AppendChild($refnamediv)

    if($section.para.count -ne 0){
        $description=new_elem 'refsect1' $file_xml
        $description_title=new_elem 'title' $file_xml
        $description_title.innertext="Description"
        $description.appendchild($description_title) 
        foreach($para in $section.para){
            $para_copy=new_elem 'para' $file_xml
            if ($para.HasChildNodes -eq "True"){
                $para_copy.innerxml=$para.InnerXml                
            }
            else{
                $para_copy.innertext=$para 
            }
            #$para_copy=$para.clone()
            $description.appendchild($para_copy)
        }

        $refentry.AppendChild($description)
    
    }
    if($section.section.count -ne 0){
    
        foreach($subsection in $section.section){
        
            $subsection_title=$subsection.title
            $subsection_copy=new_elem 'refsect1' $file_xml
            
            $subsection_copy.innerxml=$subsection.innerxml
            $refentry.AppendChild($subsection_copy)

        }    
    }
    if(-not($section.relatedlinks.IsEmpty)){
        $relatedlinks=$section.relatedlinks.clone()
        $refentry.AppendChild($relatedlinks)
    }

    $section.parentnode.insertbefore($refentry, $section)
    $section.parentnode.RemoveChild($section)

}

$utf8WithoutBom = New-Object System.Text.UTF8Encoding($false)
$saveParam = New-Object System.IO.StreamWriter("C:\users\nbenatma\Desktop\test xml\options.xml", $false, $utf8WithoutBom)
$file_xml.Save($saveParam)
$saveParam.Close()