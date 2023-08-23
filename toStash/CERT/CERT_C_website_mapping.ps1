Set-Variable savepath C:\users\nbenatma\Desktop
Set-variable rootdir https://www.securecoding.cert.org


[xml]$cert_catalog=get-content //mathworks/devel/jobarchive/BR2019bd/latest_pass/matlab/polyspace/src/shared/definitions/catalogs/cert_catalog.xml
[xml]$cert_cpp_catalog=get-content //mathworks/devel/jobarchive/BR2019bd/latest_pass/matlab/polyspace/src/shared/definitions/catalogs/cert_cpp_catalog.xml

# Mapping information for coverity
$coverity=Invoke-WebRequest https://wiki.sei.cmu.edu/confluence/display/c/Coverity
$coverity_checks=$coverity.AllElements | where class -eq "confluenceTD"
$coverity_total=$coverity_checks.count/2

$coverity_map=@{}

for($i=0; $i -lt $coverity_total; $i++){
    
    $cert_id=$coverity_checks[2*$i+1].innertext.substring(0,7)
    $coverity_id=$coverity_checks[2*$i].innertext
    $coverity_map["$cert_id"]+="$coverity_id"


}


# Mapping information for codesonar
$codesonar=Invoke-WebRequest https://wiki.sei.cmu.edu/confluence/display/c/CodeSonar
$codesonar_checks=$codesonar.AllElements | where class -eq "confluenceTD"
$codesonar_total=$codesonar_checks.count/2

$codesonar_map=@{}

for($i=0; $i -lt $codesonar_total; $i++){
    
    $cert_id=$codesonar_checks[2*$i+1].innertext.substring(0,7)
    $codesonar_id=$codesonar_checks[2*$i].innertext
    $codesonar_map["$cert_id"]+="$codesonar_id"


}

# Mapping information for klocwork
$klocwork=Invoke-WebRequest https://wiki.sei.cmu.edu/confluence/display/c/Klocwork
$klocwork_checks=$klocwork.AllElements | where class -eq "confluenceTD"
$klocwork_total=$klocwork_checks.count/2

$klocwork_map=@{}

for($i=0; $i -lt $klocwork_total; $i++){
    
    $cert_id=$klocwork_checks[2*$i+1].innertext.substring(0,7)
    $klocwork_id=$klocwork_checks[2*$i].innertext
    $klocwork_map["$cert_id"]+="$klocwork_id"


}

# Mapping information for QA-C
$qac=Invoke-WebRequest https://wiki.sei.cmu.edu/confluence/display/c/PRQA+QA-C
$qac_checks=$qac.AllElements | where class -eq "confluenceTD"
$qac_total=$qac_checks.count/2

$qac_map=@{}

for($i=0; $i -lt $qac_total; $i++){
    
    $cert_id=$qac_checks[2*$i+1].innertext.substring(0,7)
    $qac_id=$qac_checks[2*$i].innertext
    $qac_map["$cert_id"]+="$qac_id"


}

# Mapping information for Astree
$astree=Invoke-WebRequest https://wiki.sei.cmu.edu/confluence/pages/viewpage.action?pageId=87152428
$astree_checks=$astree.AllElements | where class -eq "confluenceTD"
$astree_total=$astree_checks.count/2

$astree_map=@{}

for($i=0; $i -lt $astree_total; $i++){
    
    $cert_id=$astree_checks[2*$i+1].innertext.substring(0,7)
    $astree_id=$astree_checks[2*$i].innertext
    $astree_map["$cert_id"]+="$astree_id"


}

# Mapping information for Polyspace
$polyspace=Invoke-WebRequest https://wiki.sei.cmu.edu/confluence/display/c/Polyspace+Bug+Finder
$polyspace_checks=$polyspace.AllElements | where class -eq "confluenceTD"
$polyspace_total=$polyspace_checks.count/2

$polyspace_map=@{}

for($i=0; $i -lt $polyspace_total; $i++){
    
    $cert_id=$polyspace_checks[2*$i+1].innertext.substring(0,7)
    $polyspace_id=$polyspace_checks[2*$i].innertext
    $polyspace_map["$cert_id"]+="$polyspace_id"


}

#Mapping information for Polyspace documentation
$polyspace_doc_map=@{}
$polyspace_doc_checks=$cert_catalog.SelectNodes("//check[@implemented='true' and not(@deprecated)]")
foreach($polyspace_doc_check in $polyspace_doc_checks){
    $cert_id=$polyspace_doc_check.id
    $polyspace_doc_id=$polyspace_doc_check.selectnodes(".//mapping[@reference='internal']").ids
    $polyspace_doc_id=$polyspace_doc_id.split(" ")
    #$polyspace_doc_id=$polyspace_doc_id.split(" ")
    $polyspace_doc_map["$cert_id"]+="$polyspace_doc_id"

}


$web_rec=Invoke-WebRequest $rootdir/confluence/display/c/3+Recommendations
$list_rec=$web_rec.AllElements | where class -eq 'details' 
$all=@()
"Cert Rec.`tCovered by Astree`tMapped to" >> C:\Users\nbenatma\Desktop\cert_rec\cert_rec_astree.csv
"Cert Rec.`tCovered by Codesonar`tMapped to" >> C:\Users\nbenatma\Desktop\cert_rec\cert_rec_codesonar.csv
"Cert Rec.`tCovered by Coverity`tMapped to" >> C:\Users\nbenatma\Desktop\cert_rec\cert_rec_coverity.csv
"Cert Rec.`tCovered by Klocwork`tMapped to" >> C:\Users\nbenatma\Desktop\cert_rec\cert_rec_klocwork.csv
"Cert Rec.`tCovered by QA-C`tMapped to" >> C:\Users\nbenatma\Desktop\cert_rec\cert_rec_qac.csv
"Cert Rec.`tCovered by polyspace`tMapped to" >> C:\Users\nbenatma\Desktop\cert_rec\cert_rec_polyspace.csv
"Cert Rec.`tCovered by polyspace Doc`tMapped to" >> C:\Users\nbenatma\Desktop\cert_rec\cert_rec_polyspace_doc.csv

$cert_rec=@()
foreach($text in $list_rec.outertext){

    $text=$text -match "\w+\d-C"
    if($text) {
        $cert_rec+=$matches.Values
        $id=$matches.values

        $astree_id=$astree_map["$id"]
        if($astree_id){"$id`tyes`t$astree_id" >> C:\Users\nbenatma\Desktop\cert_rec\cert_rec_astree.csv}
        else{"$id`tno" >> C:\Users\nbenatma\Desktop\cert_rec\cert_rec_astree.csv}

        $codesonar_id=$codesonar_map["$id"]
        if($codesonar_id){"$id`tyes`t$codesonar_id" >> C:\Users\nbenatma\Desktop\cert_rec\cert_rec_codesonar.csv}
        else{"$id`tno" >> C:\Users\nbenatma\Desktop\cert_rec\cert_rec_codesonar.csv}

        $coverity_id=$coverity_map["$id"]
        if($coverity_id){"$id`tyes`t$coverity_id" >> C:\Users\nbenatma\Desktop\cert_rec\cert_rec_coverity.csv}
        else{"$id`tno" >> C:\Users\nbenatma\Desktop\cert_rec\cert_rec_coverity.csv}

        $klocwork_id=$klocwork_map["$id"]
        if($klocwork_id){"$id`tyes`t$klocwork_id" >> C:\Users\nbenatma\Desktop\cert_rec\cert_rec_klocwork.csv}
        else{"$id`tno" >> C:\Users\nbenatma\Desktop\cert_rec\cert_rec_klocwork.csv}

        $qac_id=$qac_map["$id"]
        if($qac_id){"$id`tyes`t$qac_id" >> C:\Users\nbenatma\Desktop\cert_rec\cert_rec_qac.csv}
        else{"$id`tno" >> C:\Users\nbenatma\Desktop\cert_rec\cert_rec_qac.csv}

        $polyspace_id=$polyspace_map["$id"]
        if($polyspace_id){"$id`tyes`t$polyspace_id" >> C:\Users\nbenatma\Desktop\cert_rec\cert_rec_polyspace.csv}
        else{"$id`tno" >> C:\Users\nbenatma\Desktop\cert_rec\cert_rec_polyspace.csv}

        $polyspace_doc_id=$polyspace_doc_map["$id"]
        if($polyspace_doc_id){"$id`tyes`t$polyspace_doc_id" >> C:\Users\nbenatma\Desktop\cert_rec\cert_rec_polyspace_doc.csv}
        else{"$id`tno" >> C:\Users\nbenatma\Desktop\cert_rec\cert_rec_polyspace_doc.csv}
    }
   
    

}
$all+=$cert_rec
$cert_rec.count

$web_rule=Invoke-WebRequest $rootdir/confluence/display/c/2+Rules
$list_rule=$web_rule.AllElements | where class -eq 'details' 
$all=@()
"Cert Rule`tCovered by Astree`tMapped to" >> C:\Users\nbenatma\Desktop\cert_rule\cert_rule_astree.csv
"Cert Rule`tCovered by Codesonar`tMapped to" >> C:\Users\nbenatma\Desktop\cert_rule\cert_rule_codesonar.csv
"Cert Rule`tCovered by Coverity`tMapped to" >> C:\Users\nbenatma\Desktop\cert_rule\cert_rule_coverity.csv
"Cert Rule`tCovered by Klocwork`tMapped to" >> C:\Users\nbenatma\Desktop\cert_rule\cert_rule_klocwork.csv
"Cert Rule`tCovered by QA-C`tMapped to" >> C:\Users\nbenatma\Desktop\cert_rule\cert_rule_qac.csv
"Cert Rule`tCovered by polyspace`tMapped to" >> C:\Users\nbenatma\Desktop\cert_rule\cert_rule_polyspace.csv
"Cert Rule`tCovered by polyspace Doc`tMapped to" >> C:\Users\nbenatma\Desktop\cert_rule\cert_rule_polyspace_doc.csv

$cert_rule=@()
foreach($text in $list_rule.outertext){

    $text=$text -match "\w+\d-C"
    if($text) {
        $cert_rule+=$matches.Values
        $id=$matches.values

        $astree_id=$astree_map["$id"]
        if($astree_id){"$id`tyes`t$astree_id" >> C:\Users\nbenatma\Desktop\cert_rule\cert_rule_astree.csv}
        else{"$id`tno" >> C:\Users\nbenatma\Desktop\cert_rule\cert_rule_astree.csv}

        $codesonar_id=$codesonar_map["$id"]
        if($codesonar_id){"$id`tyes`t$codesonar_id" >> C:\Users\nbenatma\Desktop\cert_rule\cert_rule_codesonar.csv}
        else{"$id`tno" >> C:\Users\nbenatma\Desktop\cert_rule\cert_rule_codesonar.csv}

        $coverity_id=$coverity_map["$id"]
        if($coverity_id){"$id`tyes`t$coverity_id" >> C:\Users\nbenatma\Desktop\cert_rule\cert_rule_coverity.csv}
        else{"$id`tno" >> C:\Users\nbenatma\Desktop\cert_rule\cert_rule_coverity.csv}

        $klocwork_id=$klocwork_map["$id"]
        if($klocwork_id){"$id`tyes`t$klocwork_id" >> C:\Users\nbenatma\Desktop\cert_rule\cert_rule_klocwork.csv}
        else{"$id`tno" >> C:\Users\nbenatma\Desktop\cert_rule\cert_rule_klocwork.csv}

        $qac_id=$qac_map["$id"]
        if($qac_id){"$id`tyes`t$qac_id" >> C:\Users\nbenatma\Desktop\cert_rule\cert_rule_qac.csv}
        else{"$id`tno" >> C:\Users\nbenatma\Desktop\cert_rule\cert_rule_qac.csv}

        $polyspace_id=$polyspace_map["$id"]
        if($polyspace_id){"$id`tyes`t$polyspace_id" >> C:\Users\nbenatma\Desktop\cert_rule\cert_rule_polyspace.csv}
        else{"$id`tno" >> C:\Users\nbenatma\Desktop\cert_rule\cert_rule_polyspace.csv}

        $polyspace_doc_id=$polyspace_doc_map["$id"]
        if($polyspace_doc_id){"$id`tyes`t$polyspace_doc_id" >> C:\Users\nbenatma\Desktop\cert_rule\cert_rule_polyspace_doc.csv}
        else{"$id`tno" >> C:\Users\nbenatma\Desktop\cert_rule\cert_rule_polyspace_doc.csv}
    }
   
    

}
$all+=$cert_rule
$cert_rule.count











$cert_cpp=get-content C:\Users\nbenatma\Desktop\CERT_CPP_rules_url.txt
$cert_cpp_rule=@()
for($i=0; $i-lt $cert_cpp.count/2; $i++){
    $cert_cpp_rule+=$cert_cpp[2*$i]
}
$cert_checks=$cert_catalog.SelectNodes("//check")
$cert_cpp_checks=$cert_cpp_catalog.SelectNodes("//check")
$cert_checks.count
$cert_cpp_checks.count




$web_rule=Invoke-WebRequest $rootdir/confluence/display/c/2+Rules
$list_rule=$web_rule.AllElements | where class -eq 'details' 

$cert_rule=@()
foreach($text in $list_rule.outertext){

    $text=$text -match "\w+\d-C"
    if($text) {
        $cert_rule+=$matches.values
    }
   
    

}
$cert_rule.count
$all+=$cert_rule


$web_rule_cpp=Invoke-WebRequest $rootdir/confluence/display/cplusplus/2+Rules
$list_rule_cpp=$web_rule_cpp.AllElements | where class -eq 'details' 

$rule__cpp_count=0
foreach($text in $list_rule_cpp.outertext){

    $text=$text -match "(\w+\d-C\.)|(\w+\d-CPP\.)"
    if($text) {
        $matches.values >> $savepath\rule_cpp.txt
        $rule_cpp_count+=1
    }
   
    

}
$rec_count
$rule_count
$rule_cpp_count




$cert_checks=$cert_catalog.SelectNodes("//check[not(@deprecated='true')]")
$cert_checks.count

$cert_cpp_checks=$cert_cpp_catalog.SelectNodes("//check[not(@deprecated='true')]")
$cert_cpp_checks.count


