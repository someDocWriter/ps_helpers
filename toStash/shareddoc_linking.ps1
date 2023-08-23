
."$PSScriptRoot\start.ps1"

$file_path=(Read-Host -Prompt "Enter file path relative to shareddoc\polyspace\ug").trim()

if(-not (Test-Path $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ug\$file_path)) {Write-Host could not find `n $sandbox\$file_path `n check spelling and try again; Read-Host -Prompt "press any key to exit"; exit }

$shareddoc_file= ( Select-Xml -Path $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ug\$file_path -XPath / ).Node

$links=$shareddoc_file.SelectNodes("//ns:link", $ns)

$total=$links.count

$count=0

function Previous_sibling ($node){
    $node.previoussibling
    if ($node.previoussibling.nodetype -eq 'Whitespace'){
    
        $node.previoussibling.previoussibling
    }
   } #Get previous sibling, if it's whitespace, get its previous sibling

function Next_sibling ($node){
    $node.nextsibling
    if ($node.nextsibling.nodetype -eq 'Whitespace'){
    
        $node.nextsibling.nextsibling
    }
    } #Get next sibling, if it's whitespace, get its next sibling

$here=(pwd).path
cd $sandbox

while($count -lt $total){

   # Out-Null

    $current=$total-$count+1
    #Write-host "`rChecking $current of $total`: " -NoNewline
    #start-sleep -m 10

    if($links[$count].href -match 'bugfinder*'){
        if ($links[$count].shareproduct -eq 'bugfinder'){
            $previous=P_sib($links[$count])
            $next=N_sib($links[$count])
            if(($previous.shareproduct -eq 'codeprover') -or ($next.shareproduct -eq 'codeprover')){
                $count++
                continue
            }
            else{
                
                $new_link=$links[$count].clone()
                $new_href=$links[$count].href -replace ('bugfinder', 'codeprover')
                $new_shareproduct=$links[$count].shareproduct -replace ('bugfinder', 'codeprover') 
                $new_link.href="$new_href"
                $new_link.shareproduct="$new_shareproduct"
                $links[$count].parentnode.InsertBefore($new_link, $links[$count])
                $links[$count].parentnode.InsertBefore($shareddoc_file.createcomment("###CHECK THIS LINK!!###") , $links[$count])
                
            }

        }
        else{
            $links[$count].Attributes.Append($shareddoc_file.CreateAttribute('shareproduct'))
            $links[$count].shareproduct='bugfinder'
            $new_link=$links[$count].clone()
            $new_href=$links[$count].href -replace ('bugfinder', 'codeprover')
            $new_shareproduct=$links[$count].shareproduct -replace ('bugfinder', 'codeprover') 
            $new_link.href="$new_href"
            $new_link.shareproduct="$new_shareproduct"
            $links[$count].parentnode.InsertBefore($new_link, $links[$count])
            $links[$count].parentnode.InsertBefore($shareddoc_file.createcomment("###CHECK THIS LINK!!###") , $links[$count])

        }
        }

        if($links[$count].href -match 'codeprover*'){
        if ($links[$count].shareproduct -eq 'codeprover'){
            $previous=P_sib($links[$count])
            $next=N_sib($links[$count])
            if(($previous.shareproduct -eq 'bugfinder') -or ($next.shareproduct -eq 'bugfinder')){
                $count++
                continue
            }
            else{
                
                $new_link=$links[$count].clone()
                $new_href=$links[$count].href -replace ('codeprover', 'bugfinder')
                $new_shareproduct=$links[$count].shareproduct -replace ('codeprover', 'bugfinder') 
                $new_link.href="$new_href"
                $new_link.shareproduct="$new_shareproduct"
                $links[$count].parentnode.InsertBefore($new_link, $links[$count])
                $links[$count].parentnode.InsertBefore($shareddoc_file.createcomment("###CHECK THIS LINK!!###") , $links[$count])
                
            }

        }
        else{
            $links[$count].Attributes.Append($shareddoc_file.CreateAttribute('shareproduct'))
            $links[$count].shareproduct='codeprover'
            $new_link=$links[$count].clone()
            $new_href=$links[$count].href -replace ('codeprover', 'bugfinder')
            $new_shareproduct=$links[$count].shareproduct -replace ('codeprover', 'bugfinder') 
            $new_link.href="$new_href"
            $new_link.shareproduct="$new_shareproduct"
            $links[$count].parentnode.InsertBefore($new_link, $links[$count])
            $links[$count].parentnode.InsertBefore($shareddoc_file.createcomment("###CHECK THIS LINK!!###") , $links[$count])

        }
      
    }

    

    $count++

}

p4 edit $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ug\$file_path

$utf8WithoutBom = New-Object System.Text.UTF8Encoding($false)
$saveParam = New-Object System.IO.StreamWriter("$sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ug\$file_path", $false, $utf8WithoutBom)
$shareddoc_file.Save($saveParam)
$saveParam.Close()

cd $here