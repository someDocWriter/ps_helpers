$user=$env:USERNAME

# W: is the drive I have mapped to \\mathworks\devel\sbs
# This would be different to for different users.
$sandboxes=dir W:\21\$user*

######################################
#Look for $user sandboxes. If there are
#more than one, ask user to choose one.
#If none are found, tell user and exit.
######################################

if($sandboxes.count -eq 0){
    Write-Host No sandbox found for $user in \\mathworks\devel\sbs\21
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

    $sandbox=Read-host `n
    $sandbox=$sandboxes[$sandbox-1]
    write-host You selected $sandbox
    }

$template_path="C:\Users\nbenatma\Desktop\xml_scripts\compiler_template.xml"
$template_xml = ( Select-Xml -Path $template_path -XPath / ).Node;

$ns= New-Object System.Xml.XmlNamespaceManager($template_xml.NameTable)
$ns.AddNamespace("ns",$template_xml.DocumentElement.xmlns)
$ns.AddNamespace("xlink",$template_xml.DocumentElement.xlink)


$compiler_ui=Read-Host -Prompt "Enter UI name of compiler inside double quotes, e.g. `"Compiler UI name`" `n"
$compiler_ui=$compiler_ui.Substring(1,$compiler_ui.length-2)

$compiler_cmd=Read-Host -Prompt "Enter command line name of compiler `n"
$compiler_cmd=$compiler_cmd.trim().tolower()



$anchor=$template_xml.CreateElement("anchor", "http://docbook.org/ns/docbook");
$anchor.Attributes.Append($template_xml.CreateAttribute("xml:id"));
$template_xml.refentry.info.AppendChild($anchor);
$template_xml.refentry.info.anchor.id="target_$compiler_cmd`_compiler"

Set-Variable compiler_xml_path \\mathworks\devel\jobarchive\Bpolyspace_core\latest_pass\matlab\polyspace\verifier\extensions\$compiler_cmd.xml 

if (Test-Path $compiler_xml_path ){
    [xml] $compiler_xml =get-content $compiler_xml_path
}
else {
    Write-host $compiler_xml_path does not exits `n
    Write-host check spelling and file path and try again `n
    exit
}


$list_of_targets=@()

if ($compiler_xml.compiler.target.count -eq 0){
    Write-host "Error: no targets found! Check $compiler_cmd.xml content."
    exit
}

for ($i=0; $i -lt $compiler_xml.compiler.target.count; $i++){
    if (-not $compiler_xml.compiler.target[$i].supportedby){
        $list_of_targets+=$compiler_xml.compiler.target[$i].name
    }
}

foreach ($target in $list_of_targets){
    if ($list_of_targets.IndexOf($target) -ne 0){
        $new_row=$template_xml.SelectSingleNode("//ns:tbody//ns:row", $ns).Clone()
        $template_xml.SelectSingleNode("//ns:tbody", $ns).AppendChild($new_row)
        
    }
}

foreach ($target in $list_of_targets){
    $index=$list_of_targets.IndexOf("$target")
    $row=$template_xml.SelectNodes("//ns:row[$index+1]//ns:replaceable", $ns)
    #$target_node=$template_xml.SelectSingleNode("//target[@name='$target']")
    foreach ($entry in $row){
        
        if($entry.innertext -eq "target"){
            $entry.ParentNode.InsertAfter($template_xml.CreateTextNode("$target"), $entry)
            $entry.ParentNode.RemoveChild($entry)
        
        }

        if($entry.innertext -eq "char_size"){
            $char_size=[int]($compiler_xml.SelectSingleNode("//target[@name='$target']//options/option[@name='--char_bit']").value)
            $entry.ParentNode.InsertAfter($template_xml.CreateTextNode("$char_size"), $entry)
            $entry.ParentNode.RemoveChild($entry)
        
        }

        if($entry.innertext -eq "short_size"){
            $short_size=[int]($compiler_xml.SelectSingleNode("//target[@name='$target']//options/option[@name='--sizeof_short']").value)*8
            $entry.ParentNode.InsertAfter($template_xml.CreateTextNode("$short_size"), $entry)
            $entry.ParentNode.RemoveChild($entry)
        
        }

        if($entry.innertext -eq "int_size"){
            $int_size=[int]($compiler_xml.SelectSingleNode("//target[@name='$target']//options/option[@name='--sizeof_int']").value)*8
            $entry.ParentNode.InsertAfter($template_xml.CreateTextNode("$int_size"), $entry)
            $entry.ParentNode.RemoveChild($entry)
        
        }

        if($entry.innertext -eq "long_size"){
            $long_size=[int]($compiler_xml.SelectSingleNode("//target[@name='$target']//options/option[@name='--sizeof_long']").value)*8
            $entry.ParentNode.InsertAfter($template_xml.CreateTextNode("$long_size"), $entry)
            $entry.ParentNode.RemoveChild($entry)
        
        }

        if($entry.innertext -eq "long_long_size"){
            $long_long_size=[int]($compiler_xml.SelectSingleNode("//target[@name='$target']//options/option[@name='--sizeof_long_long']").value)*8
            $entry.ParentNode.InsertAfter($template_xml.CreateTextNode("$long_long_size"), $entry)
            $entry.ParentNode.RemoveChild($entry)
        
        }

        if($entry.innertext -eq "float_size"){
            $float_size=[int]($compiler_xml.SelectSingleNode("//target[@name='$target']//options/option[@name='--sizeof_float']").value)*8
            $entry.ParentNode.InsertAfter($template_xml.CreateTextNode("$float_size"), $entry)
            $entry.ParentNode.RemoveChild($entry)
        
        }

        if($entry.innertext -eq "double_size"){
            $double_size=[int]($compiler_xml.SelectSingleNode("//target[@name='$target']//options/option[@name='--sizeof_double']").value)*8
            $entry.ParentNode.InsertAfter($template_xml.CreateTextNode("$double_size"), $entry)
            $entry.ParentNode.RemoveChild($entry)
        
        }

        if($entry.innertext -eq "long_double_size"){
            $long_double_size=[int]($compiler_xml.SelectSingleNode("//target[@name='$target']//options/option[@name='--sizeof_long_double']").value)*8
            $entry.ParentNode.InsertAfter($template_xml.CreateTextNode("$long_double_size"), $entry)
            $entry.ParentNode.RemoveChild($entry)
        
        }

        if($entry.innertext -eq "ptr_size"){
            $pointer_size=[int]($compiler_xml.SelectSingleNode("//target[@name='$target']//options/option[@name='--sizeof_pointer']").value)*8
            $entry.ParentNode.InsertAfter($template_xml.CreateTextNode("$pointer_size"), $entry)
            $entry.ParentNode.RemoveChild($entry)
        
        }

        if($entry.innertext -eq "alignment"){
            $alignment=[int]($compiler_xml.SelectSingleNode("//target[@name='$target']//options/option[@name='--max_alignment']").value)*8
            $entry.ParentNode.InsertAfter($template_xml.CreateTextNode("$alignment"), $entry)
            $entry.ParentNode.RemoveChild($entry)
        
        }

        if($entry.innertext -eq "wchar_t"){
            $wchar_t=$compiler_xml.SelectSingleNode("//target[@name='$target']//options/option[contains(@name,'--wchar_t_is_')]").name
            $wchar_t=$wchar_t.ToLower()
            $wchar_t=$wchar_t.replace("--wchar_t_is_", "")
            $wchar_t=$wchar_t.replace("_", " ")
            $entry.ParentNode.InsertAfter($template_xml.CreateTextNode("$wchar_t"), $entry)
            $entry.ParentNode.RemoveChild($entry)
        
        }

        if($entry.innertext -eq "size_t"){
            $size_t=$compiler_xml.SelectSingleNode("//target[@name='$target']//options/option[contains(@name,'--size_t_is_')]").name
            $size_t=$size_t.ToLower()
            $size_t=$size_t.replace("--size_t_is_", "")
            $size_t=$size_t.replace("_", " ")
            $entry.ParentNode.InsertAfter($template_xml.CreateTextNode("$size_t"), $entry)
            $entry.ParentNode.RemoveChild($entry)
        
        }

        if($entry.innertext -eq "endianness"){
            $endianness=$compiler_xml.SelectSingleNode("//target[@name='$target']//option[contains(@name, 'endian')]")
            if($endianness){
                $endianness=$endianness.name.ToLower()
                $endianness=$endianness.replace("_endian","").replace("--","")
                $endianness=$endianness.substring(0,1).toupper()+$endianness.substring(1)
                
            }
            else{
                $endianness=$compiler_xml.SelectSingleNode("//target[@name='$target']//define[contains(@name,'endian')]")
                $endianness=$endianness.name.tolower()
                $endianness=$endianness.replace("_endian__","").replace("__","")
                $endianness=$endianness.substring(0,1).toupper()+$endianness.substring(1)
            }
            
            $entry.ParentNode.InsertAfter($template_xml.CreateTextNode("$endianness"), $entry)
            $entry.ParentNode.RemoveChild($entry)
        
        }

        if($entry.innertext -eq "char_sign"){
            $char_sign=$compiler_xml.SelectSingleNode("//target[@name='$target']//option[contains(@name,'_chars')]")
            if(-not($char_sign)){
                $char_sign=$compiler_xml.SelectSingleNode("//default//option[contains(@name,'_chars')]")
            }
            
            $char_sign=$char_sign.name.ToLower()
            $char_sign=$char_sign.replace("_chars","").replace("--","")
            $entry.ParentNode.InsertAfter($template_xml.CreateTextNode("$char_sign"), $entry)
            $entry.ParentNode.RemoveChild($entry)
        
        }

        <#if($entry.innertext -eq "short_size"){
            $short_size=[int]($target_node.SelectSingleNode("//options/option[@name='--sizeof_short']"))*8
            $entry.ParentNode.InsertAfter($template_xml.CreateTextNode("$short_size"), $entry)
            $entry.ParentNode.RemoveChild($entry)
        
        } #>
}
}

$last_target=$list_of_targets[-1]

$default_target=$compiler_xml.compiler.default

$nodes=$template_xml.SelectNodes("//ns:replaceable", $ns)

foreach ($node in $nodes){
    if($node.innertext -eq "compiler_ui"){
        $node.ParentNode.InsertAfter($template_xml.CreateTextNode("$compiler_ui"), $node)
        $node.ParentNode.RemoveChild($node)
    }

    if($node.InnerText -eq "compiler_cmd"){
        $node.ParentNode.InsertAfter($template_xml.CreateTextNode("$compiler_cmd"), $node)
        $node.ParentNode.RemoveChild($node)
    }
    
    if($node.InnerText -eq "last_target"){
        $node.ParentNode.InsertAfter($template_xml.CreateTextNode("$last_target"), $node)
        $node.ParentNode.RemoveChild($node)
    }
    
    if($node.InnerText -eq "default_target"){
        $node.ParentNode.InsertAfter($template_xml.CreateTextNode("$default_target"), $node)
        $node.ParentNode.RemoveChild($node)
    }
    
    if($node.InnerText -eq "list_of_targets"){
        $string_list=""
        foreach($target in $list_of_targets){ $string_list=$string_list+$target+" | "}
        $string_list=$string_list.Substring(0,$string_list.length-3)
        $node.ParentNode.InsertAfter($template_xml.CreateTextNode("$string_list"), $node)
        $node.ParentNode.RemoveChild($node)
    }    
    

}



$comment1=$template_xml.CreateComment("`n ### Make sure to generate an ID and to rebuild targetdb!`n ### Make sure to set value of 'Introduced' inside <releaseinfo>")
$template_xml.refentry.insertbefore($comment1, $template_xml.refentry.refnamediv)



$utf8WithoutBom = New-Object System.Text.UTF8Encoding($false)
$saveParam = New-Object System.IO.StreamWriter("C:\users\$user\Desktop\target_compiler_target_processor_type_$compiler_cmd.xml", $false, $utf8WithoutBom)
$template_xml.Save($saveParam)
$saveParam.Close()




#$template_xml.save("C:\users\nbenatma\desktop\$compiler_cmd.xml")