."H:\xml_script\include\start.ps1"

$savepath="$sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\coding_rules\autosar_cpp14"
$files=dir $savepath\*.xml

$count=$files.Count
$current=1
$edited=0;

foreach($file in $files){
    $checkout=0
    $xml=get_xml $file
    #$percent= "{0:p0}" -f ($current/$count)
    #write-host "`rProgress: ...$percent" -NoNewline
    <# [int]$percent=($current/$count)*100;
    Write-Progress -Activity "foobar" -Status "Progres: $percent%" -PercentComplete $percent
    $current+=1; #>
   $current=progress_bar $current $count;
    $link=$xml.selectNodes("//ns:conceptsgroup//*[contains(@xlink:href, 'codeprover_ug')]", $ns);
    if(-not($current % 20)){write-host testing}
    if($link.outerxml){
        if($link.count -eq 1){

            if($checkout -eq 0) {
                p4 edit $file | Out-Null
                $checkout+=1
            }
            $link.parentnode.removechild($link[0]) | Out-Null
            $edited+=1;
            
        }
        else{write-host Error: found more than one link; continue}
    }

    if($checkout -ne 0){
        save_noBOM $file $xml
    }

}
write-host `nEdited $edited files.
cd $here


