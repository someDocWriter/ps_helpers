<#
First crack at manipulating excel files.
Create excel object.
When you load a file, it loads the max number of rows and
columns, not just cells that have content in them

$matches is a system variable that stores output of regex query
#>

#create excel object and load file into it
$Excel=New-Object -ComObject Excel.application

$path='\\mathworks\Public\Nadjib_Benatmane\Polyspace\AUTOSAR MISRA mapping\MISRA_JSF_AUTOSAR_CPP14.xlsx'
$Workbook = $Excel.Workbooks.Open($path)

#polyspace catalogs
[xml]$misra_cpp_catalog=get-content //mathworks/devel/jobarchive/Bpolyspace_core/latest_pass/matlab/polyspace/src/shared/definitions/catalogs/misra_cpp_2008_catalog.xml
[xml]$misra_jsf_catalog=get-content //mathworks/devel/jobarchive/Bpolyspace_core/latest_pass/matlab/polyspace/src/shared/definitions/catalogs/jsf_av_rules_catalog.xml


$count=1

#$misra_cpp_id=@()
foreach ($cell in $Workbook.Sheets[1].Columns[1].Cells)
    { $cont=$cell.text.split("(")[0].trim(); 
   
    $implemented=$misra_cpp_catalog.SelectSingleNode("//check[@id='$cont']").implemented
    if($implemented.length -ne 0){
        if($implemented -eq "true"){
            $Workbook.Sheets[1].Columns[5].Cells[$count].Item(1,1)="Yes"
        }
        if($implemented -eq "false"){
            $Workbook.Sheets[1].Columns[5].Cells[$count].Item(1,1)="No"
        }
    
    }
    else{
        Write-host Could not find rule for $cont at row $count
    }
    $count++
   # $misra_cpp_id+=$cont
    if($cont -eq "") 
        {break
        }
    }


$count=1
$matches.clear()

#$misra_jsf_id=@()
foreach ($cell in $Workbook.Sheets[2].Columns[1].Cells)
    { $cont=$cell.text
    $matches.clear()
    #$cont -match "batata"
    $cont -match "\d+" 
    $dig=$matches.Values

    $implemented=$misra_jsf_catalog.SelectSingleNode("//check[@id='$dig']").implemented
    if($implemented.length -ne 0){
        if($implemented -eq "true"){
            $Workbook.Sheets[2].Columns[5].Cells[$count].Item(1,1)="Yes"
        }
        if($implemented -eq "false"){
            $Workbook.Sheets[2].Columns[5].Cells[$count].Item(1,1)="No"
        }
    
    }
    else{
        Write-host Could not find rule for $cont at row $count
    }
    $count++
    #$misra_jsf_id+=$matches.values
    if($cont -eq "") 
        {break
        }
    }

   #$Workbook.Sheets[1].Columns[5].Cells[1].Item(1,1)="hi"

    $Workbook.SaveAs("C:\Users\nbenatma\Desktop\test.xlsx")
    $excel.Workbooks.Close()