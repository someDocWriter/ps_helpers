."H:\xml_script\include\start.ps1"
cd $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\coding_rules 
$files=Get-ChildItem -recurse *.xml

$changes=@()
foreach($file in $files){
    $xml_obj=get_xml $file
    $xml=$xml_obj.xml
    $anchors=$xml.SelectNodes("//ns:anchor",$ns)
    if($anchors.count -gt 0){
        $checkout=0;
        foreach($anchor in $anchors){
            $old_id=$anchor.id
            $new_id=$old_id.replace("-","_")

            
            if($old_id -ne $new_id){
                if(-not($checkout)) { p4 edit $file; $checkout+=1;}
                $anchor.id=$new_id
                $changes+=$new_id
               } 
    
        }
        if($checkout) {save_noBOM $file $xml}
    }
    


}