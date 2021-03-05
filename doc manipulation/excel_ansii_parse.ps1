
[xml]$checkers_catalog=get-content //mathworks/devel/jobarchive/Bpolyspace/latest_pass/matlab/polyspace/src/shared/definitions/catalogs/defects_catalog.xml
[xml]$misra3_catalog=get-content //mathworks/devel/jobarchive/Bpolyspace/latest_pass/matlab/polyspace/src/shared/definitions/catalogs/misra_c_2012_catalog.xml
[xml]$cert_catalog=get-content //mathworks/devel/jobarchive/Bpolyspace/latest_pass/matlab/polyspace/src/shared/definitions/catalogs/cert_catalog.xml

$excel=New-Object -ComObject Excel.Application

$workbook=$excel.Workbooks.Open("D:\R2021b\ANSII\guide_anssi_mapping.xlsx")


$sheet=$workbook.Sheets(1)

$column=$sheet.columns(9)

$results=@()


for($i=1; $i -lt 183; $i++){
    $res=@()
    if(($column.cells($i).value2).count){
        [string]$text=$column.cells($i).value2
        $i
        foreach($x in ($text -split "\n")){
            $results+=$x.trim()
            if($x -match "CERT"){
                $cert_id=($x -replace "CERT", "").trim()
                $type=$cert_catalog.SelectSingleNode("//check[@id='$cert_id']").guideline_type
                if($type -eq 'rule'){
                    $text=$text -replace $x, "CERT C: Rule $cert_id"
                }
                else{
                    $text=$text -replace $x, "CERT C: Rec. $cert_id"
                }



            
            }
            if($x -match "MISRA3"){
                $misra_id=($x -replace "MISRA3", "").trim()
                if($misra_id[0] -eq "D"){
                    #$misra_id=$misra_id -replace "D", "Dir. "
                    $misra_id -match "\d+.\d+"
                    $misra_id=$Matches.Values
                    $text=$text -replace $x, "MISRA C:2012 Dir. $misra_id"
                    
                }
                else{
                    $text= $text -replace "$x", "MISRA C:2012 Rule $misra_id"
                
                }
                    

            
            }
            $longname=short2long $x
            if($longname.length){
                $y=$x.ToUpper()
                $y=$y.trim()
               $group=$checkers_catalog.SelectSingleNode("//check[@id='$y']").ParentNode.name
               $group=$group -replace "_", " "
               $group=$group[0]+$group.substring(1).tolower()
                $text=$text -replace "$x", "$longname `(Group: $group`)"
                #$text="Group: $group`n"+$text
                
            
            }

            
            
            
        
        }
        #$column.cells($i).value2=$text
       $text=$text.trim()
       foreach($z in $text -split "\n"){
        $res+=$z.trim()
        }
       $res | sort
        
        #write-host `n
    }
}

#$results |sort -Unique


#$workbook.Save()
$workbook.Close()

$excel.Quit()

[xml]$xml=Get-Content D:\R2021b\ANSII\ANSII_guide_Polyspace_Review_Scope.xml
$file=Get-Content D:\R2021b\ANSII\temp.txt

foreach($rule in $file){
    #$rule=$rule -replace "MISRA3 ", ""
    $node=$xml.SelectSingleNode("//option[@id='$rule']")
    if($node.outerxml){
        if($node.state -eq "false"){ $node.state="true" }
    }
    else{
    write-host $rule not found in file
    }
   # write-host "  <option id=`"MISRA C:2012 $rule`" state=`"true`"/>"
}
$xml.save("D:\R2021b\ANSII\ANSII_guide_Polyspace_Review_Scope.xml")