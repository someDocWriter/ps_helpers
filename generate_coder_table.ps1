."H:\xml_script\include\start.ps1"

Set-Variable savedir $sandbox\matlab\doc\src\toolbox\shareddoc\matlab_code_gen\topics

if(-not(test-path $savedir\codegen_support_tables)){mkdir $savedir\codegen_support_tables} 

function parse_doc_center ($path){
    #this function parses assembly files recursively. This is needed if the assembly files has xinclude categories
    $dir=split-path -parent $path

    $nodes=@()
    [xml]$foo=Get-Content $path
    $nodes+=$foo.SelectNodes("//ns:function|//ns:sysobj|//ns:class|//ns:property|//ns:object", $ns)
    $doc_center_xincludes=$foo.SelectNodes(".//xi:include[not(contains(@href, 'urn:mathworks'))]", $ns)
    if($doc_center_xincludes.count -ne 0){
        foreach($bar in $doc_center_xincludes){
            #write-host $bar.href
            $href=$bar.href
            $file_path="$dir\$href"
            parse_doc_center $file_path
        
        }
    }
    return $nodes
}

$list=@(
"5g",
"aerotbx",
<#"matlab",#>
"audio",
"driving",
"comm",
"vision",
"control",
<#"nnet",#>
"dsp",
"fixedpoint",
"fuzzy",
"imaq",
"images",
"compiler",
"mpc",
"optim",
"phased",
"robotics",
"fusion",
"serdes",
"signal",
"stats",
"ident",
"wavelet",
"wlan"
)
$list=$list| sort

foreach($product in $list){


    $checkout=0
	#load assembly file for product and select all function, sysobj, and class nodes.
	$doc_center_book="$product"+"_doc_center.xml"
    #parse assembly file for function, class, sysobj, and property tags
    $doc_center_functions=parse_doc_center "$savedir\..\..\..\$product\doc_center\$doc_center_book"

    if(-not(test-path $savedir\codegen_support_tables\$product"_codegen_support.xml")){
        [xml]$doc=New-Object System.Xml.XmlDocument


        $dec = $doc.CreateXmlDeclaration("1.0","UTF-8",$null)

        $doc.AppendChild($dec) | out-null
        $doc.AppendChild($doc.CreateComment("This table is generated automatically.")) | out-null

        $tbody=new_elem "tbody" $doc
        $tgroup=new_elem "tgroup" $doc 
        $tgroup.Attributes.append($doc.CreateAttribute("cols")) | Out-Null
        $tgroup.cols="1"
        $tgroup.AppendChild($tbody) | Out-Null


        $informaltable=new_elem "informaltable" $doc
        $informaltable.Attributes.append($doc.CreateAttribute("xmlns:xi")) | Out-Null
        $informaltable.xi=[string]$doc_center.documentelement.xi

        $informaltable.Attributes.append($doc.CreateAttribute("xmlns:xlink")) | Out-Null
        $informaltable.xlink=[string]$doc_center.documentelement.xlink

        $informaltable.Attributes.append($doc.CreateAttribute("xmlns:mw")) | Out-Null
        $informaltable.mw=[string]$doc_center.documentelement.mw

        $informaltable.Attributes.append($doc.CreateAttribute("version")) | Out-Null
        $informaltable.version=[string]$doc_center.documentelement.version

        $informaltable.AppendChild($tgroup) | Out-Null

        $doc.AppendChild($informaltable) | Out-Null

        save_noBOM $savedir\codegen_support_tables\$product"_codegen_support.xml" $doc
        p4 add $savedir\codegen_support_tables\$product"_codegen_support.xml"
        $checkout++
    
    
    }

    $codegen_table=(get_xml $savedir\codegen_support_tables\$product"_codegen_support.xml")
    $tbody=$codegen_table.selectnodes("//ns:tbody", $ns)

	foreach($doc_center_function in ($doc_center_functions | sort-object '#text' -unique)){
		#get function name
		$function_name=$doc_center_function.innertext
	    #get function href id   
		$function_href=$doc_center_function.href
        
        if($function_href.length -eq 0){continue}
        #get name of book contain the function.
        $function_product=$function_href.split('#')[0]
        #load target_db for product.
        [xml]$targetdb=get-content $sandbox\matlab\derived\win64\doc\src\targetdb\$function_product"_en_US.targetdb.xml"
        #split name of book containing the function into product and ref or ug folder name
        $ref_folder=$function_product.split('_')[1]
        $function_product=$function_product.split('_')[0]
        if($function_product -eq "nnet"){$function_product="deeplearning"}

		
		#parse targetdb for function href and get corresponding html file name
		$htmlHREF=$targetdb.SelectSingleNode("//*[@href='$function_href']").htmlHREF

		#read raw HTML from help folder and create html object
        if(test-path $sandbox\matlab\help\$function_product\$ref_folder\$htmlHREF){
            $raw_html=get-content $sandbox\matlab\help\$function_product\$ref_folder\$htmlHREF -raw
        }
        else{
            $raw_html=get-content (dir -path $sandbox\matlab\help\$function_product -include $htmlHREF -recurse)-raw
        }
		
		$html_object=new-object -ComObject "HTMLFile"
		$html_object.IHTMLDocument2_write($raw_html)
        #look for script that contains ExtendedCapabilities keyword
		$extended_capability_script=($html_object.all.tags("script") | % innerhtml) -match "ExtendedCapabilities"
		if($extended_capability_script.length) {
			$extended_capability_script=$extended_capability_script -split "\n"
			for($line=0; $line -lt $extended_capability_script.count; $line++){
				if($extended_capability_script[$line] -match "codegen"){
					$codegen=$extended_capability_script[$line+1] -replace '"', "" -replace "value:", ""
					$codegen=$codegen.trim()
                    $node_name=$doc_center_function.Name

                    if(-not($tbody.SelectSingleNode(".//*[@xlink:href='$function_href']", $ns).outerxml)){
                        $new_function=new_elem $node_name $codegen_table
                        $new_function.innertext=$function_name
                        $new_function.href=$function_href

                        $new_para=new_elem 'para' $codegen_table
                        $new_para.appendchild($new_function) | out-null
                        if($codegen -eq "limited" ) {$new_para.appendchild($codegen_table.createtextnode('*')) |out-null}

                        $new_entry=new_elem 'entry' $codegen_table
                        $new_entry.appendchild($new_para) | Out-Null

                        $new_row=new_elem 'row' $codegen_table
                        $new_row.appendchild($new_entry) | out-null

                        $tbody.AppendChild($new_row) | out-null
                        $checkout++
                        if($checkout -eq 1){ p4 edit $savedir\codegen_support_tables\$product"_codegen_support.xml"}

                        
                    
                    }
                    
					#write-host $product":" $function_name codegen support is $codegen
				
				}
			
			}

		}


	}
    if($checkout -gt 0) {save_noBOM $savedir\codegen_support_tables\$product"_codegen_support.xml" $codegen_table}

}

