Add-Type -AssemblyName PresentationFramework

$today=get-date

$message='check metadata requests!'
$caption="LOOK AT ME!!!"



if (($today -ge (get-date 8/19/2019)) -and ($today -le (get-date 8/30/2019))){

    [System.Windows.MessageBox]::show($message,$caption,'OK','information')


}  
