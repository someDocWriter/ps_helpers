$filename=$args[0]
#Check file format
try{
    $json = get-content $filename | convertfrom-json -ErrorAction stop
    $isJson=$true;
}catch{
    $isJson=$false;
}
if(-not($isJson)){
    write-host $filename is not a valid JSON format
    exit
}
#Check file contains results
if ($json.runs.results.count -eq 0) {
    write-host "File contains no results, exiting..."
    exit
}
#Convert runs.tool.driver.rules to hash table
[hashtable]$names = @{}
foreach ($x in $json.runs.tool.driver.rules) {
    $names[$x.id] = $x.name
}
#Get list of sources
$sources = @()
foreach ($f in $json.runs.artifacts.location.uri) {
    $sources += $f
}

$family_filters = $json.runs.results.properties.family | sort -unique

if($family_filters.count -gt 1){
    Write-host Show:
    Write-host 0--> All results
    for($i=1; $i -lt $family_filters.count+1; $i++) {
        Write-Host $i --> $family_filters[$i-1]
    }
    Write-host Enter a number for results you want to see:
    $index=Read-Host
    if($index){$family_filters=$family_filters[$index-1]}
    else{$family_filters="."} #match all results
}

foreach($source in $sources){
    foreach ($x in $json.runs.results | `
    Where-Object {$_.properties.family -match $family_filters}) {
        $loc=$x.locations.physicallocation.artifactlocation.index
        if ($sources[$loc] -eq $source){
            $gui_name=$names[$x.ruleId]
            $short_name=$x.ruleId
            $message=$x.message.text
            $id=$x.properties.databaseId
            Write-host "`n$source`:"
            Write-Host "`tID $id : $gui_name ($short_name)"
            if($message){Write-host "`tDetails: $message"}
           
        }
    }
}