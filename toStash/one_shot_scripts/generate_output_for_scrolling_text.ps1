<#
Generate outupt that you can use to create scrolling text

#>

$word="BUILDING "

$space=" "

for($i=0; $i -lt $word.length; $i++){
    $str=$word.substring(0,$i)+$space+$word.substring($i, $word.length-$i)
    write-host $str
    }


for($i=0; $i -lt $word.length; $i++){
    $str=$word.substring($i, $word.length-$i)+$space+$word.substring(0,$i)
    write-host $str
    }