

."$PSScriptRoot\include\start.ps1"
if($sandbox -eq -1) {exit}
$user=$env:USERNAME



$template_path="H:\xml_script\compiler_template.xml"
$template_xml = ( Select-Xml -Path $template_path -XPath / ).Node;

$compiler_ui=Read-Host -Prompt "Enter UI name of compiler inside double quotes, e.g. `"Compiler UI name`" `n"
$compiler_ui=$compiler_ui.Substring(1,$compiler_ui.length-2)

$compiler_cmd=Read-Host -Prompt "Enter command line name of compiler `n"
$compiler_cmd=$compiler_cmd.trim().tolower()



$anchor=$template_xml.CreateElement("anchor", "http://docbook.org/ns/docbook");
$anchor.Attributes.Append($template_xml.CreateAttribute("xml:id"));
$template_xml.refentry.info.AppendChild($anchor);
$template_xml.refentry.info.anchor.id="target_$compiler_cmd`_compiler"

Set-Variable compiler_xml_path \\mathworks\devel\jobarchive\Bpolyspace_lang\latest_pass\matlab\polyspace\verifier\extensions\$compiler_cmd.xml 

if (Test-Path $compiler_xml_path ){
    [xml] $compiler_xml =get-content $compiler_xml_path
}
else {
    Write-host $compiler_xml_path does not exits `n
    Write-host check spelling and file path and try again `n
    exit
}


$list_of_targets=@()

if($compiler_xml.compiler.target){
    foreach($target_name in $compiler_xml.compiler.target){
        if(-not $target_name.supportedby){
            $list_of_targets+=$target_name.name
        }
        
    
    }
}
else{
    Write-host "Error: no targets found! Check $compiler_cmd.xml content."
    return
}
$count=$list_of_targets.count-1
while($count){
        $new_row=$template_xml.SelectSingleNode("//ns:tbody//ns:row", $ns).Clone()
        $template_xml.SelectSingleNode("//ns:tbody", $ns).AppendChild($new_row) | out-null
        $count-=1

}


#Table content
foreach ($target in $list_of_targets){
    $index=$list_of_targets.IndexOf("$target")
    $row=$template_xml.SelectNodes("//ns:row[$index+1]//ns:replaceable", $ns)
    #$target_node=$template_xml.SelectSingleNode("//target[@name='$target']")
    foreach ($entry in $row){
        
        if($entry.innertext -eq "target"){
            $entry.ParentNode.InsertAfter($template_xml.CreateTextNode("$target"), $entry) | out-null
            $entry.ParentNode.RemoveChild($entry)
        
        }

        if($entry.innertext -eq "char_size"){
            $char_size=[int]($compiler_xml.SelectSingleNode("//target[@name='$target']//options/option[@name='--char_bit']").value)
            $entry.ParentNode.InsertAfter($template_xml.CreateTextNode("$char_size"), $entry) | out-null
            $entry.ParentNode.RemoveChild($entry)
        
        }

        if($entry.innertext -eq "short_size"){
            $short_size=[int]($compiler_xml.SelectSingleNode("//target[@name='$target']//options/option[@name='--sizeof_short']").value)*$char_size
            $entry.ParentNode.InsertAfter($template_xml.CreateTextNode("$short_size"), $entry) | out-null
            $entry.ParentNode.RemoveChild($entry)
        
        }

        if($entry.innertext -eq "int_size"){
            $int_size=[int]($compiler_xml.SelectSingleNode("//target[@name='$target']//options/option[@name='--sizeof_int']").value)*$char_size
            $entry.ParentNode.InsertAfter($template_xml.CreateTextNode("$int_size"), $entry) | out-null
            $entry.ParentNode.RemoveChild($entry) 
        
        }

        if($entry.innertext -eq "long_size"){
            $long_size=[int]($compiler_xml.SelectSingleNode("//target[@name='$target']//options/option[@name='--sizeof_long']").value)*$char_size
            $entry.ParentNode.InsertAfter($template_xml.CreateTextNode("$long_size"), $entry) | out-null
            $entry.ParentNode.RemoveChild($entry)
        
        }

        if($entry.innertext -eq "long_long_size"){
            $long_long_size=[int]($compiler_xml.SelectSingleNode("//target[@name='$target']//options/option[@name='--sizeof_long_long']").value)*$char_size
            $entry.ParentNode.InsertAfter($template_xml.CreateTextNode("$long_long_size"), $entry) | out-null
            $entry.ParentNode.RemoveChild($entry)
        
        }

        if($entry.innertext -eq "float_size"){
            $float_size=[int]($compiler_xml.SelectSingleNode("//target[@name='$target']//options/option[@name='--sizeof_float']").value)*$char_size
            $entry.ParentNode.InsertAfter($template_xml.CreateTextNode("$float_size"), $entry) | out-null
            $entry.ParentNode.RemoveChild($entry)
        
        }

        if($entry.innertext -eq "double_size"){
            $double_size=[int]($compiler_xml.SelectSingleNode("//target[@name='$target']//options/option[@name='--sizeof_double']").value)*$char_size
            $entry.ParentNode.InsertAfter($template_xml.CreateTextNode("$double_size"), $entry) | out-null
            $entry.ParentNode.RemoveChild($entry)
        
        }

        if($entry.innertext -eq "long_double_size"){
            $long_double_size=[int]($compiler_xml.SelectSingleNode("//target[@name='$target']//options/option[@name='--sizeof_long_double']").value)*$char_size
            $entry.ParentNode.InsertAfter($template_xml.CreateTextNode("$long_double_size"), $entry) | out-null
            $entry.ParentNode.RemoveChild($entry)
        
        }

        if($entry.innertext -eq "ptr_size"){
            $pointer_size=[int]($compiler_xml.SelectSingleNode("//target[@name='$target']//options/option[@name='--sizeof_pointer']").value)*$char_size
            $entry.ParentNode.InsertAfter($template_xml.CreateTextNode("$pointer_size"), $entry) | out-null
            $entry.ParentNode.RemoveChild($entry)
        
        }

        if($entry.innertext -eq "alignment"){
            $alignment=[int]($compiler_xml.SelectSingleNode("//target[@name='$target']//options/option[@name='--max_alignment']").value)*$char_size
            $entry.ParentNode.InsertAfter($template_xml.CreateTextNode("$alignment"), $entry) | out-null
            $entry.ParentNode.RemoveChild($entry)
        
        }

        if($entry.innertext -eq "wchar_t"){
            $wchar_t=$compiler_xml.SelectSingleNode("//target[@name='$target']//options/option[contains(@name,'--wchar_t_is_')]").name
            $wchar_t=$wchar_t.ToLower()
            $wchar_t=$wchar_t.replace("--wchar_t_is_", "")
            $wchar_t=$wchar_t.replace("_", " ")
            $entry.ParentNode.InsertAfter($template_xml.CreateTextNode("$wchar_t"), $entry) | out-null
            $entry.ParentNode.RemoveChild($entry)
        
        }

        if($entry.innertext -eq "size_t"){
            $size_t=$compiler_xml.SelectSingleNode("//target[@name='$target']//options/option[contains(@name,'--size_t_is_')]").name
            $size_t=$size_t.ToLower()
            $size_t=$size_t.replace("--size_t_is_", "")
            $size_t=$size_t.replace("_", " ")
            $entry.ParentNode.InsertAfter($template_xml.CreateTextNode("$size_t"), $entry) | out-null
            $entry.ParentNode.RemoveChild($entry)
        
        }

        if($entry.innertext -eq "endianness"){
            $endianness=$compiler_xml.SelectSingleNode("//target[@name='$target']//option[contains(@name, 'endian') or contains(@name, 'ENDIAN')]")
            if($endianness){
                $endianness=$endianness.name.ToLower()
                $endianness=$endianness.replace("_endian","").replace("--","")
                $endianness=$endianness.substring(0,1).toupper()+$endianness.substring(1)
                
            }
            else{ # TODO: Investigate patterns to detect endianness, last else statement might not be needed
                $endianness=$compiler_xml.SelectSingleNode("//target[@name='$target']//default/define[contains(@name, 'endian') or contains(@name, 'ENDIAN')]")
                if($endianness){
                    $endianness=$endianness.name.tolower()
                    $endianness=$endianness.replace("_endian__","").replace("__","")
                    $endianness=$endianness.substring(0,1).toupper()+$endianness.substring(1)
                }
                else{
                    $endianness=$compiler_xml.SelectSingleNode("//target[@name='$target']//define[contains(@name, 'endian') or contains(@name, 'ENDIAN')]")
                    $endianness=$endianness.name.tolower()
                    $endianness=$endianness.replace("_endian__","").replace("__","")
                    $endianness=$endianness.substring(0,1).toupper()+$endianness.substring(1)
                }

            }
           
            
            $entry.ParentNode.InsertAfter($template_xml.CreateTextNode("$endianness"), $entry) | out-null
            $entry.ParentNode.RemoveChild($entry)
        
        }

        if($entry.innertext -eq "char_sign"){
            $char_sign=$compiler_xml.SelectSingleNode("//target[@name='$target']//option[contains(@name,'_chars')]")
            if(-not($char_sign)){
                $char_sign=$compiler_xml.SelectSingleNode("//default//option[contains(@name,'_chars')]")
            }
            
            $char_sign=$char_sign.name.ToLower()
            $char_sign=$char_sign.replace("_chars","").replace("--","")
            $entry.ParentNode.InsertAfter($template_xml.CreateTextNode("$char_sign"), $entry) | out-null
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
        $node.ParentNode.InsertAfter($template_xml.CreateTextNode("$compiler_ui"), $node) | out-null
        $node.ParentNode.RemoveChild($node)
    }

    if($node.InnerText -eq "compiler_cmd"){
        $node.ParentNode.InsertAfter($template_xml.CreateTextNode("$compiler_cmd"), $node) | out-null
        $node.ParentNode.RemoveChild($node)
    }
    
    if($node.InnerText -eq "last_target"){
        $node.ParentNode.InsertAfter($template_xml.CreateTextNode("$last_target"), $node) | out-null
        $node.ParentNode.RemoveChild($node)
    }
    
    if($node.InnerText -eq "default_target"){
        $node.ParentNode.InsertAfter($template_xml.CreateTextNode("$default_target"), $node) | out-null
        $node.ParentNode.RemoveChild($node)
    }
    
    if($node.InnerText -eq "list_of_targets"){
        $string_list=""
        foreach($target in $list_of_targets){ $string_list=$string_list+$target+" | "}
        $string_list=$string_list.Substring(0,$string_list.length-3)
        $node.ParentNode.InsertAfter($template_xml.CreateTextNode("$string_list"), $node) | out-null
        $node.ParentNode.RemoveChild($node)
    }    
    

}



$comment1=$template_xml.CreateComment("`n ### Make sure to rebuild targetdb!`n ### Make sure to set value of 'Introduced' inside <releaseinfo>")
$template_xml.refentry.insertbefore($comment1, $template_xml.refentry.refnamediv) | out-null

$uuid=(New-Guid).guid
$uuid="mw_"+$uuid
$template_xml.refentry.SetAttribute("xml:id","$uuid") | out-null


save_noBOM $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\analysis_options\options\target_compiler_target_processor_type_$compiler_cmd.xml $template_xml
p4 add -d -c default $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\analysis_options\options\target_compiler_target_processor_type_$compiler_cmd.xml | out-null


cd $here