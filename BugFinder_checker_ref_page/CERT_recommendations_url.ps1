# This script parses the CERT-C website for the short URL of every single
# recommendation, and writes them in a text file

Set-Variable savepath \\mathworks\Public\Nadjib_Benatmane\scripts

Set-variable rootdir https://www.securecoding.cert.org
$web=Invoke-WebRequest $rootdir/confluence/display/c/3+Recommendations
$list=$web.AllElements | where class -eq 'details' 

$Cert_addresses=@()
foreach ($html in $list.innerHTML){
    $start=$html.indexof('"')+1
    $end=$html.indexof('"', $start)
    $length=$end-$start

   # $html.substring($start, $length)
    $Cert_addresses+=$rootdir+$html.substring($start, $length)
    }


foreach ($cert_address in $Cert_addresses){
    $list=(Invoke-WebRequest $cert_address).AllElements | where class -eq 'details'
    
    $Cert_addresses=@()
    foreach ($html in $list){
        $rule_name=$html.innertext.substring(0, $html.innertext.indexof("."))
        $start=$html.innerHTML.indexof('"')+1
        $end=$html.innerHTML.indexof('"', $start)
        $length=$end-$start

        #$html.substring($start, $length)
        $short=$rootdir+($html.innerHTML.substring($start, $length))
        $short=(Invoke-WebRequest $short).Allelements | where rel -eq "shortlink"
        $rule_name >> $savepath\CERT_recommendations_url.txt
        $short.href >> $savepath\CERT_recommendations_url.txt
        }
      }



#Example of how to send an email:

#$PSEmailServer='mail.mathworks.com'
#Send-MailMessage -from "nbenatma@mathworks.com" -to 'nbenatma@mathworks.com' -body "I can do this now" 