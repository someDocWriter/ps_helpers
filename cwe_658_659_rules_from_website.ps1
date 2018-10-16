# This script parses the CERT-C website for the short URL of every single
# rule, and writes them in a text file

$PSEmailServer='mail.mathworks.com'

Set-Variable savepath \\mathworks\Public\Nadjib_Benatmane\scripts

Set-variable rootdir https://cwe.mitre.org/data/definitions #https://www.securecoding.cert.org
$web1=Invoke-WebRequest $rootdir/658.html
$list1=$web1.links | where href -Match "/data/definitions"

$cwe_658_rules=@()
foreach ($url in $list1.href){

	$cwe_658_rules+=$url.Substring(18).replace(".html","")

}
$cwe_658_rules >> $savepath\cwe-658.txt

$web2=Invoke-WebRequest $rootdir/659.html
$list2=$web2.links | where href -Match "/data/definitions"

$cwe_659_rules=@()
foreach ($url in $list2.href){

	$cwe_659_rules+=$url.Substring(18).replace(".html","")

}
$cwe_659_rules >> $savepath\cwe-659.txt
