[xml]$checker_gui_catalog= Get-Content //mathworks/devel/jobarchive/Bpolyspace_core/latest_pass/matlab/resources/polyspace/en/gui/checks.xml
[xml]$autosar_catalog=get-content //mathworks/devel/jobarchive/Bpolyspace_core/latest_pass/matlab/polyspace/src/shared/definitions/catalogs/autosar_cpp14_catalog.xml
[xml]$jsf_catalog=get-content //mathworks/devel/jobarchive/Bpolyspace_core/latest_pass/matlab/polyspace/src/shared/definitions/catalogs/jsf_av_rules_catalog.xml
[xml]$misra_catalog=get-content //mathworks/devel/jobarchive/Bpolyspace_core/latest_pass/matlab/polyspace/src/shared/definitions/catalogs/misra_cpp_2008_catalog.xml 

$mapped=$autosar_catalog.SelectNodes("//check/mapping")
$mapped1=$autosar_catalog.SelectNodes("//check[mapping[not(contains(@ids,'MISRA'))]]")

        rm C:\Users\nbenatma\Desktop\foo.csv

$checks=$autosar_catalog.SelectNodes("//check")

$count=0

foreach($check in $checks){
    
    
    $autosar_family=$check.parentnode.family.replace("_", " ")
    $autosar_id=$check.id
    $autosar_description=$check.description


    if(($check.mapping) -and ($check.mapping.ids -match "MISRA")) {
    foreach($misra_map in $check.mapping.ids.split(" ")){
    
        $misra_id=$misra_map.replace("MISRA_CPP_","").replace("_","-")
        $misra_name=$misra_catalog.SelectSingleNode("//check[@id='$misra_id']").requirement
        $misra_family=$misra_catalog.SelectSingleNode("//check[@id='$misra_id']").parentnode.name

        $misra_html=$misra_id.replace("-","")
        $misra_link='"'+"https://www.mathworks.com/help/bugfinder/ref/misrac2008$misra_html.html"+'", "'+$misra_id+'"'

        #write-host "$autosar_family, $autosar_id, $autosar_description, $misra_family, $misra_id, $misra_name"
        $count+=1

        if($check.'#comment' -match 'ids="JSF') {
        $strings=$check.'#comment'

        foreach($string in $strings){
        $start=$string.indexof("JSF")
        $end=$string.indexof(" comment")
        $string.count, $start, $end, $string
        $jsf_id=$string.substring($start,$end-$start)

        $jsf_id=$jsf_id.replace("JSF_CPP_","").replace('"',"")
        $jsf_name=$jsf_catalog.SelectSingleNode("//check[@id=$jsf_id]").requirement

        write-host misra and jsf

         "$autosar_family@ $autosar_id@ $autosar_description@ $misra_family@ $misra_id@ $misra_name@ $jsf_id@ $jsf_name`n" >> C:\Users\nbenatma\Desktop\foo.csv

        }
       
    
    }
         else { 
        write-host misra only
            $jsf_id=$jsf_name=$defect_id=$defect_name= " - "
             "$autosar_family@ $autosar_id@ $autosar_description@ $misra_family@=HYPERLINK($misra_link)@ $misra_name@ $jsf_id@ $jsf_name@ $defect_id@ $defect_name@`n" >> C:\Users\nbenatma\Desktop\foo.csv
            
        }
    
    }
    }
    if(($check.mapping) -and ($check.mapping.ids -notmatch "MISRA")) {
    foreach($defect_map in $check.mapping.ids.split(" ")){
    
        $defect_id=$defect_map.tolower().trim()
        $defect_name=$checker_gui_catalog.SelectSingleNode("//entry[@key='$defect_id']").innertext

        $defect_html=$defect_name.tolower().replace(" ","").trim()
        $defect_link='"'+"https://www.mathworks.com/help/bugfinder/ref/$defect_html.html"+'", "'+$defect_name+'"'


        #$misra_html=$misra_id.replace("-","")
        #$misra_link='"'+"https://www.mathworks.com/help/bugfinder/ref/misrac2008$misra_html.html"+'", "'+$misra_id+'"'

        #write-host "$autosar_family, $autosar_id, $autosar_description, $misra_family, $misra_id, $misra_name"
        $count+=1

        if($check.'#comment' -match 'ids="JSF') {
        $strings=$check.'#comment'

        foreach($string in $strings){
        $start=$string.indexof("JSF")
        $end=$string.indexof(" comment")
        $string.count, $start, $end, $string
        $jsf_id=$string.substring($start,$end-$start)

        $jsf_id=$jsf_id.replace("JSF_CPP_","").replace('"',"")
        $jsf_name=$jsf_catalog.SelectSingleNode("//check[@id=$jsf_id]").requirement

        #write-host misra and jsf

         "$autosar_family@ $autosar_id@ $autosar_description@ $misra_family@ $misra_id@ $misra_name@ $jsf_id@ $jsf_name`n" >> C:\Users\nbenatma\Desktop\foo.csv

        }
       
    
    }
         else { 
        #write-host misra only
            $jsf_id=$jsf_name=$misra_id=$misra_name=$misra_family= " - "
             "$autosar_family@ $autosar_id@ $autosar_description@ $misra_family@ $misra_id@ $misra_name@ $jsf_id@ $jsf_name@ $defect_id@=HYPERLINK($defect_link)`n" >> C:\Users\nbenatma\Desktop\foo.csv
            
        }
    
    }
    }

    if($check.'#comment' -match 'ids="JSF') {
        $strings=$check.'#comment'

        foreach($string in $strings){
        $start=$string.indexof("JSF")
        $end=$string.indexof(" comment")
        #$string.count, $start, $end, $string
        $jsf_id=$string.substring($start,$end-$start)

        $jsf_id=$jsf_id.replace("JSF_CPP_","").replace('"',"")
        $jsf_name=$jsf_catalog.SelectSingleNode("//check[@id=$jsf_id]").requirement

        $jsf_link='"'+'https://www.mathworks.com/help/bugfinder/ug/supported-.html'+'" ,"'+$jsf_id+'"'
        $misra_family=$misra_id=$misra_name=$defect_id=$defect_name=" - "

         "$autosar_family@ $autosar_id@ $autosar_description@ $misra_family@ $misra_id@ $misra_name@=HYPERLINK($jsf_link)@ $jsf_name@ $defect_id@ $defect_name@`n" >> C:\Users\nbenatma\Desktop\foo.csv
        }
    
    }
    

}
$count
<#

foreach ($rule in $mapped) {
    if($rule.ids -match "MISRA") {
        $id=$rule.parentnode.id
        $name=$rule.parentnode.description

        $misra_id=$rule.ids
        $misra_id=$misra_id.replace("MISRA_CPP_","").replace("_","-")

        $misra_name=$misra_catalog.SelectSingleNode("//check[@id='$misra_id']").requirement
        write-host "$id, ", "$name, ", "$misra_id, ", "$misra_name" 
        
        "$id@ $name@ $misra_id@ $misra_name`n" >> C:\Users\nbenatma\Desktop\foo.csv
        
            
    }
  
    

<#
    $id=$rule.id
    $name=$rule.description

    $misra_id=$rule.mapping.ids
    $misra_id=$misra_id.replace("MISRA_CPP_","").replace("_","-")
    write-host $id, $name, $misra_id
   
}#>