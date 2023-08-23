."H:\xml_script\include\start.ps1"

#This script takes the xml catalog that is downloadable from the CWE website
# https://cwe.mitre.org/data/archive.html
# and parse it to extract list of 658 and 659 rules
$template = "\\mathworks\devel\jobarchive\Bdoctooling\latest_pass\matlab\doc\tools\Oxygen\frameworks\tmwbook.framework\templates\tmwbook\Reference_page-Polyspace_Check.xml"
$polyspace_implementation_title_element = @('<title><xi:include href="urn:mathworks:pn:tm_polyspace.xml">
<xi:fallback><!-- fallback for tm_polyspace --></xi:fallback>
</xi:include> Implementation</title>')
$related_links_innerxml = @('
<refsgroup>
    <analysisopt xlink:role="http://docbook.org/xlink/role/olink" 
                 xlink:href="bugfinder_ref#mw_09a10949-f016-4258-9dd3-0031fcf0e8d5">
                 Check CWE (-cwe)
    </analysisopt>
</refsgroup>
<tasksgroup />
<conceptsgroup>
    <link xlink:href="bugfinder_ug#mw_08f82b7a-bcbd-468d-82b5-c9c68b7ae54d" 
          xlink:role="http://docbook.org/xlink/role/olink" shareproduct="bugfinder" />
    <link xlink:href="codeprover_ug#mw_08f82b7a-bcbd-468d-82b5-c9c68b7ae54d" 
          xlink:role="http://docbook.org/xlink/role/olink" shareproduct="codeprover" />
</conceptsgroup>
<externalgroup>
    <link xlink:href="https://cwe.mitre.org/data/definitions/1071.html">CWE-1071</link>
</externalgroup>')
$check_info_innerxml = @('<title>Check Information</title>
<simplelist>
    <member><emphasis role="bold">Category:</emphasis></member>
</simplelist>')
#Load Polyspace XML catalogs
$cluster = "BR2023bd"
[xml]$cwe_old_catalog = Get-Content \\mathworks\devel\jobarchive\$cluster\latest_pass\matlab\polyspace\src\shared\definitions\catalogs\cwe_catalog.xml
[xml]$cwe_catalog = Get-Content \\mathworks\devel\jobarchive\$cluster\latest_pass\matlab\polyspace\src\shared\definitions\catalogs\cwe_native_catalog.xml
[xml]$checkers = Get-Content \\mathworks\devel\jobarchive\$cluster\latest_pass\matlab\polyspace\src\shared\definitions\catalogs\defects_catalog.xml
[xml]$checker_gui = get-content \\mathworks\devel\jobarchive\$cluster\latest_pass\matlab\resources\polyspace\en\gui\checks.xml

$root = "$sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref"
$root_cwe = "$root\coding_rules\cwe"
$root_defects = "$root\checks\bugfinder"
# Load version 4.9 of cwe standard to extract weakness name and description
[xml]$cwe_website_xml = get-content "D:\R2023a\CWE\cwec_v4.9.xml\cwec_v4.9.xml"
#need namespace to parse xm
$cwe_xml_ns = new-object System.Xml.XmlNamespaceManager($cwe_website_xml.NameTable)
$cwe_xml_ns.AddNamespace("ns", $cwe_website_xml.DocumentElement.xmlns)


function unmap($mappings) {
   
    #take mapped internal checkers from cwe rule and convert to external defects or coding rules
    $external_to_internal = @{}

    foreach ($mapping in $mappings) {
        $internal_checker_cwe_map = $mapping.ids
        $external_defects = $checkers.Selectnodes("//check `
        [.//mapping[@ids='$internal_checker_cwe_map']]")
        if ($external_defects.innerxml.length -eq 0) {
            write-host CWE $id : Cannot map $mapping.ids to external defect 
            continue
        }
        foreach ($external_defect in $external_defects.id) {c

            if (-not ($external_to_internal.ContainsKey($external_defect))) {
                $external_to_internal.$external_defect = @{}
                $external_to_internal.$external_defect.select = 0
                $external_to_internal.$external_defect.cnt = 0
                $external_to_internal.$external_defect.internal = @()
            }
            $external_to_internal.$external_defect.internal += $internal_checker_cwe_map
        }

    }
    foreach ($key in $external_to_internal.Keys) {
        $external_to_internal.$key.cnt = $external_to_internal.$key.internal.count                
    }
    foreach ($internal_checker in ($external_to_internal.Values.internal | sort -unique)) {
        #write-host internal checker is $internal_checker
        $checker_subset = ($external_to_internal.GetEnumerator() | Where-Object { $_.Value.internal -match "$internal_checker" })
        $max = ($checker_subset.Value.cnt | measure -maximum).maximum

        $selected = ($external_to_internal.GetEnumerator() | `
                Where-Object { $checker_subset.key -contains $_.key } | `
                Where-Object { $_.Value.cnt -eq $max })
                    

        if ($selected.count -gt 1) {
            foreach ($check in $selected.key.trim()) {
                if ($checkers.Selectnodes("//check[@id='$check']/mapping[@reference='internal']").count -eq 1 ) {
                    #write-host $check is selected
                    $external_to_internal.$check.select = 1
                }
                else {
                    #write-host $check is NOT selected
                    $external_to_internal.$check.select = 0
                }
            }
            
        }
        else {
            $external_to_internal.($selected.key).select = 1
        }

        #
        
        
    }
    $toRemove = ($external_to_internal.GetEnumerator() | Where-Object { $_.Key.select -eq 0 }).key
    if ($toRemove.count) {
        foreach ($key in $toRemove) {
            $external_to_internal.remove("$key")
        }
    }
    return $external_to_internal

}
function thisRelease() {
    if ([int](date +%m) -le 1) {
        $release = 'R' + (date +%Y) + 'a' 
    }
    Elseif (([int](date +%m) -gt 1) -and ([int](date +%m) -lt 8)) {
        $release = 'R' + (date +%Y) + 'b'
    }
    Else { $release = 'R' + ((date +%Y) - (-1)) + 'a' }
    return $release
}

function cleanUpTemplate($xml) {
    #Delete check diagnosis
    $refsect1_diagnosis = $xml.selectsinglenode("//ns:refsect1[@role='checkdiagnosis']", $ns)
    $xml.refentry.removechild($refsect1_diagnosis) | out-null
    #Description refsect1: delete existing child items and append Rule Description and Polysapce Implementation refsect2s
    $refsect1_description = $xml.selectsinglenode("//ns:refsect1[@role='description']", $ns)
    $child = $refsect1_description.lastchild
    while ($child.localname -ne 'title') {
        $child.ParentNode.RemoveChild($child) | out-null
        $child = $refsect1_description.lastchild
    }
    $rule_description = titled_elem "refsect2" "Rule Description" $xml
    $refsect1_description.appendchild($rule_description) | Out-null
    
    $implementation = new_elem "refsect2" $xml
    $refsect1_description.appendchild($implementation) | Out-null
    $implementation.innerxml = $polyspace_implementation_title_element
    #Examples: deltete existing child items
    $refsect1_examples = $xml.selectsinglenode("//ns:refsect1[@role='examples']", $ns)
    $child = $refsect1_examples.lastchild
    while ($child.localname -ne 'title') {
        $child.ParentNode.RemoveChild($child) | Out-null
        $child = $refsect1_examples.lastchild
    }
    #Check information: delete exsting child items and append Category <member/>
    $refsect1_checkinfo = $xml.selectsinglenode("//ns:refsect1[@role='checkinformation']", $ns)
    $child = $refsect1_checkinfo.lastchild
    while ($child.localname -ne 'title') {
        $child.ParentNode.RemoveChild($child) | Out-null
        $child = $refsect1_checkinfo.lastchild
    }
    $refsect1_checkinfo.innerxml = $check_info_innerxml
    
    #add uuid to refentry
    $uuid = "mw_" + (New-Guid).guid
    $xml.refentry.id = "$uuid"
    #Remove unused xml:id attributes
    $with_IDs = $cwe_xml.xml.SelectNodes("//*[@xml:id='mw_`${uuid}']", $ns)
    if ($with_IDs.id) {
        foreach ($with_ID in $with_IDs) { 
            $with_ID.RemoveAttribute("xml:id") | Out-Null 
        }
    }

}

function grabCheckerPageSections($short_name) {
    $fileName = ("check_$short_name.xml").tolower()
    $filePath = "$root_defects\$fileName"
    if (test-path($filePath)) {
       
        $defect_xml = get_xml $filePath

        $long_name = (getText $defect_xml.xml.Selectnodes("//ns:refname", $ns))
        $db.$short_name.long_name = $long_name

        $description = $defect_xml.xml.Selectnodes("//ns:refsect1[ns:title='Description']", $ns)
        $description_subsections = $description.SelectNodes(".//ns:refsect2", $ns)
        $db.$short_name.description_subsections = @()
        foreach ($description_subsection in $description_subsections) {
            
            $db.$short_name.description_subsections += $description_subsection
            $description_subsection.parentnode.removechild($description_subsection) | out-null
        }
        $db.$short_name.description = $description

        $db.$short_name.examples = @()
        $examples_section = $defect_xml.xml.Selectnodes("//ns:refsect1[ns:title='Examples']", $ns)
        $xincludes = $examples_section.selectnodes(".//xi:include[not(contains(@href,'urn:mathworks'))]", $ns)
        if ($xincludes.innerxml.length) {
            foreach ($xinclude in $xincludes) {
                $parent = split-path -parent $xinclude.href
                $child = split-path -leaf $xinclude.href
    
                set-location $root_cwe
                set-location $parent
                $examples = (get_xml $child).xml.selectnodes("//ns:refsect2", $ns)
                set-location $here
                foreach ($example in $examples) {
                    $db.$short_name.examples += $example
                }

            }


        }
        else {
            $examples = $examples_section.selectnodes(".//ns:refsect2", $ns)
            foreach ($example in $examples) {
                $db.$short_name.examples += $example
            }
        }


    } 
    else {
        write-host No checker ref page for $short_name
    }

}

$ps_cwe_rules = $cwe_catalog.SelectNodes("//check[@implemented='true']") | sort { [int]$_.id }

foreach ($ps_cwe_rule in $ps_cwe_rules) {
    $db = @{}
    #if file already exists, skip
    $id = $ps_cwe_rule.id
    #Skip if file already exists
    $filepath = "$root_cwe\cwe_" + "$id" + ".xml"
    if (Test-Path ($filepath)) {
        #write-host file for cwe rule $id exists
        continue
    }
    $filepath
    #extract rule name and description from CWE website xml
    $weakness = $cwe_website_xml.SelectSingleNode("//ns:Weakness[@ID='$id']", $cwe_xml_ns)
    $refpurporse = $weakness.name
    $description = $weakness.description
    #Select internal checkers that are mapped to cwe rule in Polyspace
    $ps_mappings = $ps_cwe_rule.SelectNodes(".//mapping[@reference='internal']")
    <#     write-host $id maps to
    foreach($ps_mapping in $ps_mappings){
        $x=$ps_mapping.ids 
        write-host `t $x
    } #>
    # if($ps_mappings.count -gt 1){ }#write-host $id;continue}
    if (1) {
        #$ps_mappings.count -eq 1){

        $cwe_xml = get_xml $template
        cleanUpTemplate $cwe_xml.xml     

        $db = (unmap $ps_mappings)
        foreach ($db_entry in $db.keys) {
            grabCheckerPageSections $db_entry
        }
        $description_para = new_elem "para" $cwe_xml.xml
        $impl = $cwe_xml.xml.SelectNodes("//ns:refsect2[ns:title[contains(., 'Implementation')]]", $ns)
        if ($db.count -gt 1) {
            
            $description_para.innertext = "The rule checker checks for these issues:"
            $itemized_list = new_elem "itemizedlist" $cwe_xml.xml
            foreach ($entry in ($db.GetEnumerator() | sort { $_.value.long_name })) {
                $long_name = $entry.Value.long_name
                $item_para = new_elem "para" $cwe_xml.xml
                $item_para.innerxml = "<guilabel xmlns='http://docbook.org/ns/docbook'>$long_name</guilabel>"

                $listitem = new_elem "listitem" $cwe_xml.xml
                $listitem.appendchild($item_para) | out-null
                $itemized_list.appendchild($listitem) | out-null
            }
            
            $impl.appendchild($description_para) | Out-Null
            $impl.appendchild($itemized_list) | out-null
            

        }
        else {
            $long_name = $db.Values.long_name
            $description_para.Innerxml = "The rule checker checks for <guilabel xmlns='http://docbook.org/ns/docbook'>$long_name</guilabel>."
            $impl.appendchild($description_para) | Out-Null
        }


        $cwe_category = $ps_cwe_rule.ParentNode.name
        $release = thisRelease
        #Load ref page template

        #anchor
        $anchor = new_elem "anchor" $cwe_xml.xml
        $anchor.SetAttribute("xml:id", "cwe_$id")
        $cwe_xml.xml.refentry.info.AppendChild($anchor) | out-null
        #release
        $cwe_xml.xml.refentry.info.releaseinfo.introduced = "$release"
        #related links (hardcoded)
        $cwe_xml.xml.refentry.relatedlinks.innerxml = $related_links_innerxml
        #$cwe_xml.refentry.info.anchor.SetAttribute("xml:id","cwe_$id")
        #titles
        $cwe_xml.xml.refentry.refmeta.refentrytitle = "CWE Rule $id"
        $cwe_xml.xml.refentry.refnamediv.refname = "CWE-$id"
        $cwe_xml.xml.refentry.refnamediv.refpurpose = "$refpurporse"
        #rule description
        $emphasis = new_elem "emphasis" $cwe_xml.xml
        $emphasis.innertext = "$description"
        $para = new_elem "para" $cwe_xml.xml
        $para.appendchild($emphasis) | Out-Null
        $cwe_xml.xml.SelectSingleNode("//ns:refsect2[./ns:title[text()='Rule Description']]", $ns).AppendChild($para) | out-null
        #checkinfo category
        $cwe_xml.xml.SelectSingleNode("//ns:simplelist/ns:member", $ns).appendchild($cwe_xml.xml.CreateTextNode(" $cwe_category")) | out-null
        #Fix CWE external link
        $external_link = $cwe_xml.xml.SelectSingleNode("//ns:externalgroup/ns:link", $ns)
        $external_link.href = ($external_link.href -replace "\d+", "$id")
        $external_link.innertext = ($external_link.innertext -replace "\d+", "$id")
        #$id, (getText $db.Values.description.para).substring(0,30)

        $examples_section = $cwe_xml.xml.SelectSingleNode("//ns:refsect1[ns:title='Examples']", $ns)
        foreach ($entry in ($db.GetEnumerator() | sort { $_.value.long_name })) {
            $example = titled_elem 'refsect2'  $entry.Value.long_name $cwe_xml.xml

            $issue = new_elem 'refsect3' $cwe_xml.xml
            $issue.innerxml = $entry.Value.description.innerxml
            $issue.title.innertext = "Issue"
            $issue.innerxml = $issue.innerxml -replace "defect\s*\n*\r*\s*occurs", "issue occurs"
            $example.AppendChild($issue) | out-null
            foreach ($subsection in $entry.Value.description_subsections) {
                $subsect = new_elem 'refsect3' $cwe_xml.xml
                $subsect.innerxml = $subsection.innerxml
                $example.appendchild($subsect) | out-null
            }
            foreach ($code_example in $entry.value.examples) {
                
                $temp_array = @()
                $problem = new_elem "refsect3" $cwe_xml.xml
                
                $corrs = $code_example.selectnodes(".//ns:refsect3", $ns)
                if ($corrs.innerxml.count) {
                    foreach ($corr in $corrs) {
                        $correction = new_elem "refsect3" $cwe_xml.xml
                        $correction.innerxml = $corr.innerxml
                        $corr.parentnode.removechild($corr) | Out-Null
                        $temp_array += $correction

                    }

                }
                $problem.innerxml = $code_example.innerxml
                $example_title = getText $problem.title
                $problem.title.innerxml = "Example -- $example_title"

                $example.appendchild($problem) | out-null
                if ($null -ne $temp_array) {
                    foreach ($correction in $temp_array) {
                        $example.appendchild($correction) | out-null
                    }
                }

            }

            $examples_section.appendchild($example)  | out-null

        }

    }
    save_noBOM $filepath $cwe_xml.xml
    p4 add $filepath | out-null
}

#post page generation operations


<# $cwe_658=$cwe_website_xml.SelectNodes("//ns:Weakness[.//ns:Language[@Name='C']]", $ns)
$cwe_659=$cwe_website_xml.SelectNodes("//ns:Weakness[.//ns:Language[@Name='C++']]", $ns)
$count=0
$list=@()
foreach($weakness in $cwe_658){
    $id="CWE-"+$weakness.ID
    $ps_map=$cwe_catalog.SelectSingleNode("//check[@id='$id' and .//mapping]")
    $mapped_checkers=""
    
    if($ps_map.mapping){
        $count++
        $map_array=@()
        foreach($element in $ps_map.mapping){
            $mapping=$element.ids.tolower()
           $gui_name=$checker_gui.SelectSingleNode("//entry[@key='$mapping']").innertext
           $map_array+=$gui_name
           
        }
        Foreach($gui_name in ($map_array) | sort){
            $mapped_checkers+="$gui_name"+"batata"
        
        }
        
    }
    $id=$weakness.ID
    $name=$weakness.name
    "$id"+"`t"+"$name"+"`t"+"$mapped_checkers" >> 658_cwe4.6.txt
}
$count

$v=@()
foreach($x in $b){
    $y=$x -split "`t"
    $v+=$y[7]+" "+$y[8]
}
$v | sort
$cwe_implemented_658=$cwe_native.SelectNodes("//check[@implemented='true' and @view-658='true']")
$cwe_implemented_659=$cwe_native.SelectNodes("//check[@implemented='true' and @view-659='true']")

$hash_658=@{}
foreach($rule in $cwe_implemented_659){
    #write-host "`###############"
    $id=$rule.id
    $hash_658["$id"]=""
    #$out=$rule.id+";"
    $internal_checkers=$rule.mapping.ids
    foreach($internal_checker in $internal_checkers){
        $external_checker=$checkers.SelectNodes("//check[./mapping[@ids='$internal_checker']]").id
        if($external_checker.count -gt 1){
            write-host $internal_checker is mapped to more than one external checker
        }
        elseif($external_checker.count -eq 0){
            write-host $id mapping $internal_checker not mapped to anything in checkers catalog
        }
        else{

            $external_checker=$external_checker.tolower()
            $external_checker_gui=$checker_gui.SelectSingleNode("//entry[@key='$external_checker']").innertext
            $hash_658["$id"]+="$external_checker_gui"+"batata"
            #$out+=$external_checker_gui+"batata"
        }
        
    }
    #$out
}

foreach($x in $cwe_standard_ids | sort){
    $out=""
    $sorted_unique=$hash_658["$x"] -split "batata"
    $sorted_unique=$sorted_unique | sort -Unique
    $out+="$x"+";"
    foreach($y in $sorted_unique){
        $out+="$y"+"batata"
    }
    $out
}
 #>
