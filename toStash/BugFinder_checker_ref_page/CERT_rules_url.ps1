# This script parses the CERT-C website for the short URL of every single
# rule, and writes them in a text file

$PSEmailServer='mail.mathworks.com'

Set-Variable savepath D:\R2021a

Set-variable rootdir https://wiki.sei.cmu.edu #https://www.securecoding.cert.org
$web=Invoke-WebRequest $rootdir/confluence/display/c/2+Rules
$list=$web.ParsedHtml.getElementsByclassname("details")

$Cert_addresses=@()
foreach ($html in $list){
    if($html.innertext -match "Rule "){
        write-host match
    $start=$html.innerhtml.indexof('"')+1
    $end=$html.innerhtml.indexof('"', $start)
    $length=$end-$start

   # $html.substring($start, $length)
    $Cert_addresses+=$rootdir+$html.innerhtml.substring($start, $length)
    }
}


foreach ($cert_address in $Cert_addresses){
    $list=(Invoke-WebRequest $cert_address).AllElements | where class -eq 'details'
    
   # $Cert_addresses=@()
    foreach ($html in $list){
        $rule_name=$html.innertext.substring(0, $html.innertext.indexof("."))
        $start=$html.innerHTML.indexof('"')+1
        $end=$html.innerHTML.indexof('"', $start)
        $length=$end-$start

        #$html.substring($start, $length)
        $short=$rootdir+($html.innerHTML.substring($start, $length))
        #$rule_name
        #$short
        #$short=(Invoke-WebRequest $short).Allelements | where rel -eq "shortlink"
        $rule_name >> $savepath\CERT_rules_url.txt
        $short >> $savepath\CERT_rules_url.txt
        }
      }


cd