."H:\xml_script\include\start.ps1"


$xml = get_xml W:\21\nbenatma.19b3\matlab\doc\src\toolbox\shareddoc\polyspace\ref\analysis_options\options\coding_rules_cert_c.xml

$tables=$xml.SelectNodes("//ns:informaltable", $ns);

$tables.count

[hashtable]$category_num=@{};
$category_num["PRE"]="01. Preprocessor (PRE)";
$category_num["DCL"]="02. Declarations and Initialization (DCL)";
$category_num["EXP"]="03. Expressions (EXP)";
$category_num["INT"]="04. Integers (INT)";
$category_num["FLP"]="05. Floating Point (FLP)";
$category_num["ARR"]="06. Arrays (ARR)";
$category_num["STR"]="07. Characters and Strings (STR)";
$category_num["MEM"]="08. Memory Management (MEM)";
$category_num["FIO"]="09. Input Output (FIO)";
$category_num["ENV"]="10. Environment (ENV)";
$category_num["SIG"]="11. Signals (SIG)";
$category_num["ERR"]="12. Error Handling (ERR)";
$category_num["API"]="13. Application Programming Interfaces (API)";
$category_num["CON"]="14. Concurrency (CON)";
$category_num["MSC"]="48. Miscellaneous (MSC)";
$category_num["POS"]="50. POSIX (POS)";
$category_num["WIN"]="51. Microsoft Windows (WIN)";

foreach($table in $tables){
    $links=$table.selectnodes(".//ns:runtimecheck", $ns);
    #$links.count;
    $current_group="";
    #$itemizedlist=new_elem "itemizedlist" $xml
    foreach($link in $links){
        $group=$link.innertext.substring(13,3);
        if($group -ne $current_group){
            $current_group=$group;
            $para=new_elem "para" $xml
            $emphasis=new_elem "emphasis" $xml
            $emphasis.setattribute("role", "bold")
            $emphasis.innertext=$category_num["$group"];
            $para.appendchild($emphasis) | out-null
           # $listitem=new_elem "listitem" $xml
            #$listitem.appendchild($para)

            #$itemizedlist.AppendChild($listitem) | out-null
            
            $table.parentnode.InsertBefore($para, $table) | out-null
            


        }
        $group_para=new_elem "para" $xml
        $group_para.appendchild($link) | out-null

        #$group_item=new_elem "listitem" $xml
        #$group_item.appendchild($group_para) | out-null
        #$group_item.innerxml

        #$itemizedlist.AppendChild($group_item) | out-null
        $table.parentnode.InsertBefore($group_para, $table) | out-null
    
        
    }
    $table.ParentNode.RemoveChild($table)
   

}

save_noBOM W:\21\nbenatma.19b3\matlab\doc\src\toolbox\shareddoc\polyspace\ref\analysis_options\options\coding_rules_cert_c.xml $xml


$


foreach($bar in $foo){
    $bar_count=0
    $line="("
    foreach($baz in $bar -split "\s+"){
        if($bar_count -eq 0) {$baz=($baz.split("."))[1] }
        $line+='"'+[string]$baz.trim()+'"'
        $bar_count+=1
        if($bar_count-eq 5) { $line+="),"}
        else {$line+=", "}
    }
    $line


}



$arr=@(
("HDLFFT", "class_obj", "dsp", "limited", "limited"),
("HDLIFFT", "class_obj", "dsp", "limited", "limited"),
("BiquadFilter", "class_obj", "dsp", "limited", "limited"),
("DCBlocker", "class_obj", "dsp", "limited", "limited"),
("FIRFilter", "class_obj", "dsp", "limited", "limited"),
("HDLFIRFilter", "class_obj", "dsp", "limited", "limited"),
("HDLChannelizer", "class_obj", "dsp", "limited", "limited"),
("HDLFIRRateConverter", "class_obj", "dsp", "limited", "limited"),
("HDLCICDecimation", "class_obj", "dsp", "limited", "limited"),
("HDLComplexToMagnitudeAngle", "class_obj", "dsp", "limited", "limited"),
("Delay", "class_obj", "dsp", "limited", "limited"),
("HDLNCO", "class_obj", "dsp", "limited", "limited"),
("HighpassFilter", "class_obj", "dsp", "limited", "limited"),
("LowpassFilter", "class_obj", "dsp", "limited", "limited"),
("FilterCascade", "class_obj", "dsp", "limited", "limited"),
("VariableFractionalDelay", "class_obj", "dsp", "limited", "limited"),
("FIRDecimator", "class_obj", "dsp", "limited", "limited"),
("FIRInterpolator", "class_obj", "dsp", "limited", "limited"),
("FIRRateConverter", "class_obj", "dsp", "limited", "limited"),
("FarrowRateConverter", "class_obj", "dsp", "limited", "limited"),
("CICDecimator", "class_obj", "dsp", "limited", "limited"),
("CICInterpolator", "class_obj", "dsp", "limited", "limited"),
("CICCompensationDecimator", "class_obj", "dsp", "limited", "limited"),
("CICCompensationInterpolator", "class_obj", "dsp", "limited", "limited"),
("DigitalDownConverter", "class_obj", "dsp", "limited", "limited"),
("DigitalUpConverter", "class_obj", "dsp", "limited", "limited"),
("HDLCRCDetector", "class_obj", "comm", "limited", "limited"),
("HDLCRCGenerator", "class_obj", "comm", "limited", "limited"),
("HDLRSDecoder", "class_obj", "comm", "limited", "limited"),
("HDLRSEncoder", "class_obj", "comm", "limited", "limited"),
("ViterbiDecoder", "class_obj", "comm", "limited", "limited"),
("ConvolutionalDeinterleaver", "class_obj", "comm", "limited", "limited"),
("ConvolutionalInterleaver", "class_obj", "comm", "limited", "limited"),
("BPSKDemodulator", "class_obj", "comm", "limited", "limited"),
("BPSKModulator", "class_obj", "comm", "limited", "limited"),
("PSKDemodulator", "class_obj", "comm", "limited", "limited"),
("PSKModulator", "class_obj", "comm", "limited", "limited"),
("QPSKDemodulator", "class_obj", "comm", "limited", "limited"),
("QPSKModulator", "class_obj", "comm", "limited", "limited"),
("BirdsEyeView", "class_obj", "visionhdl", "limited", "limited"),
("ChromaResampler", "class_obj", "visionhdl", "limited", "limited"),
("ColorSpaceConverter", "class_obj", "visionhdl", "limited", "limited"),
("DemosaicInterpolator", "class_obj", "visionhdl", "limited", "limited"),
("GammaCorrector", "class_obj", "visionhdl", "limited", "limited"),
("LookupTable", "class_obj", "visionhdl", "limited", "limited"),
("EdgeDetector", "class_obj", "visionhdl", "limited", "limited"),
("BilateralFilter", "class_obj", "visionhdl", "limited", "limited"),
("ImageFilter", "class_obj", "visionhdl", "limited", "limited"),
("MedianFilter", "class_obj", "visionhdl", "limited", "limited"),
("Closing", "class_obj", "visionhdl", "limited", "limited"),
("Dilation", "class_obj", "visionhdl", "limited", "limited"),
("Erosion", "class_obj", "visionhdl", "limited", "limited"),
("Opening", "class_obj", "visionhdl", "limited", "limited"),
("GrayscaleClosing", "class_obj", "visionhdl", "limited", "limited"),
("GrayscaleDilation", "class_obj", "visionhdl", "limited", "limited"),
("GrayscaleErosion", "class_obj", "visionhdl", "limited", "limited"),
("GrayscaleOpening", "class_obj", "visionhdl", "limited", "limited"),
("Histogram", "class_obj", "visionhdl", "limited", "limited"),
("ImageStatistics", "class_obj", "visionhdl", "limited", "limited"),
("LineBuffer", "class_obj", "visionhdl", "limited", "limited"),
("ROISelector", "class_obj", "visionhdl", "limited", "limited"),
("PixelStreamAligner", "class_obj", "visionhdl", "limited", "limited"),
("HVCounter", "class_obj", "visionhdl", "limited", "limited"),
("RAM", "class_obj", "hdlcoder", "limited", "limited"),
("BlackBox", "class_obj", "hdlcoder", "limited", "limited"))


$a="w:\21\nbenatma.20a4\matlab\doc\src\toolbox\bugfinder\"
$b="w:\21\nbenatma.20a4\matlab\doc\tools\makerules\makedoc5_build.mk"


$a=$a.split('\')
$b=$b.split('\')

$x=diff $a $b
if($x -eq $null) { $path="./"; return}
$y=$x.count
if($y -eq $null) { $y=0}
$path=""
$path1=""
$path2=""

while($y -ge 0) {
    $inputobject=$x[$y].inputobject
    $sideindicator=$x[$y].sideindicator

    if($inputobject){
        if($sideindicator -eq "=>"){
            $path1=[string]$inputobject+"/"+$path1
        }
        if($sideindicator -eq "<="){
            $path2="../"+$path2
        }
        
    } 
    $path=$path2+$path1
    $path=$path.replace("//", "/")
    if($path[0] -eq "/") { $path="."+$path}
    $path
     $y--}


     foreach($file in $files){

        $xml=get_xml $file

        $empty=$xml.SelectSingleNode("//ns:refsect2/ns:title[text()='Example title']",$ns)
        if($empty){ Write-Host $file.name }
        }

$count=0
foreach($href in $rn_href){
    if($doc_center_href -match $href){$count++}

}
$count