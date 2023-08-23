."H:\xml_script\include\start.ps1"

<#
Add footnote disclaimer for CERT C 
#>
Set-Variable shareddocref $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref


$checks_files=dir $shareddocref\coding_rules\cert_cpp\*.xml

$count=$checks_files.count
$current=1



foreach($file in $checks_files){

    Write-host Working on file $current of $count

    $xml=get_xml $file
    p4 edit $file |out-null


    $footnote=new_elem 'footnote' $xml
    $para1=new_elem 'para' $xml
    $para2=new_elem 'para' $xml
    $para3=new_elem 'para' $xml
    $para1.AppendChild($xml.CreateTextNode('This software has been created by MathWorks incorporating portions of: the “SEI CERT-C Website,” © 2017 Carnegie Mellon University, the SEI CERT-C++ Web site © 2017 Carnegie Mellon University, ”SEI CERT C Coding Standard – Rules for Developing safe, Reliable and Secure systems – 2016 Edition,” © 2016 Carnegie Mellon University, and “SEI CERT C++ Coding Standard – Rules for Developing safe, Reliable and Secure systems in C++ – 2016 Edition” © 2016 Carnegie Mellon University, with special permission from its Software Engineering Institute.'))| Out-Null
    $para2.AppendChild($xml.CreateTextNode(' ANY MATERIAL OF CARNEGIE MELLON UNIVERSITY AND/OR ITS SOFTWARE ENGINEERING INSTITUTE CONTAINED HEREIN IS FURNISHED ON AN "AS-IS" BASIS. CARNEGIE MELLON UNIVERSITY MAKES NO WARRANTIES OF ANY KIND, EITHER EXPRESSED OR IMPLIED, AS TO ANY MATTER INCLUDING, BUT NOT LIMITED TO, WARRANTY OF FITNESS FOR PURPOSE OR MERCHANTABILITY, EXCLUSIVITY, OR RESULTS OBTAINED FROM USE OF THE MATERIAL. CARNEGIE MELLON UNIVERSITY DOES NOT MAKE ANY WARRANTY OF ANY KIND WITH RESPECT TO FREEDOM FROM PATENT, TRADEMARK, OR COPYRIGHT INFRINGEMENT.')) | Out-Null
    $para3.AppendChild($xml.CreateTextNode(' This software and associated documentation has not been reviewed nor is it endorsed by Carnegie Mellon University or its Software Engineering Institute.')) | Out-Null

    #ANY MATERIAL OF CARNEGIE MELLON UNIVERSITY AND/OR ITS SOFTWARE ENGINEERING INSTITUTE CONTAINED HEREIN IS FURNISHED ON AN "AS-IS" BASIS. CARNEGIE MELLON UNIVERSITY MAKES NO WARRANTIES OF ANY KIND, EITHER EXPRESSED OR IMPLIED, AS TO ANY MATTER INCLUDING, BUT NOT LIMITED TO, WARRANTY OF FITNESS FOR PURPOSE OR MERCHANTABILITY, EXCLUSIVITY, OR RESULTS OBTAINED FROM USE OF THE MATERIAL. CARNEGIE MELLON UNIVERSITY DOES NOT MAKE ANY WARRANTY OF ANY KIND WITH RESPECT TO FREEDOM FROM PATENT, TRADEMARK, OR COPYRIGHT INFRINGEMENT.

    #This software and associated documentation has not been reviewed nor is it endorsed by Carnegie Mellon University or its Software Engineering Institute.')) | Out-Null

    $footnote.AppendChild($para1) | out-null
    $footnote.AppendChild($para2) | out-null
    $footnote.AppendChild($para3) | out-null

    $emphasis=$xml.SelectSingleNode("//ns:refsect2[ns:title[text()='Rule Definition']]//ns:emphasis", $ns)

    $emphasis.InsertAfter($footnote, $emphasis.LastChild) | out-null
    $current+=1
    save_noBOM $file $xml

}



$checks_files=dir $shareddocref\coding_rules\iso_17961\*.xml
Write-host Mentions MISRA
foreach($file in $checks_files){

    [xml]$xml=get-content $file
    if($xml.InnerXml -match 'misra') { $file.name}

}
Write-Host Mentions Code Prover
foreach($file in $checks_files){

    [xml]$xml=get-content $file
    if($xml.InnerXml -match 'code prover') { $file.name}

}