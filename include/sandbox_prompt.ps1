function dropdown(){
    Add-Type -AssemblyName System.Windows.Forms
    Add-Type -AssemblyName System.Drawing

    $form = New-Object System.Windows.Forms.Form
    $form.Text = 'Select a sandbox'
    $form.Size = New-Object System.Drawing.Size(300,200)
    $form.StartPosition = 'CenterScreen'

    $okButton = New-Object System.Windows.Forms.Button
    $okButton.Location = New-Object System.Drawing.Point(75,120)
    $okButton.Size = New-Object System.Drawing.Size(75,23)
    $okButton.Text = 'Select'
    $okButton.DialogResult = [System.Windows.Forms.DialogResult]::OK
    $form.AcceptButton = $okButton
    $form.Controls.Add($okButton)

    $cancelButton = New-Object System.Windows.Forms.Button
    $cancelButton.Location = New-Object System.Drawing.Point(150,120)
    $cancelButton.Size = New-Object System.Drawing.Size(75,23)
    $cancelButton.Text = 'Cancel'
    $cancelButton.DialogResult = [System.Windows.Forms.DialogResult]::Cancel
    $form.CancelButton = $cancelButton
    $form.Controls.Add($cancelButton)

    $label = New-Object System.Windows.Forms.Label
    $label.Location = New-Object System.Drawing.Point(10,20)
    $label.Size = New-Object System.Drawing.Size(280,20)
    $label.Text = 'Select a sandbox:'
    $form.Controls.Add($label)



    $form.Topmost = $true

    return $form
}

if($sandbox -match $env:USERNAME){
    exit
}

$roots=(p4 clients -u $user)
if($roots.count -eq 0){
    write-host No sandbox found for $user
    write-host Create a sandbox or check that
    Write-host you are logged in to perforce
    exit
}

$sandboxes=@()
$clients=@()
for($i=1; $i -lt $roots.count; $i++){
    $root=$roots[$i] -split " "
    $sandboxes+=($root[4].trim())
    $clients+=($root[1].trim())
}
if($sandboxes.count -eq 1) {$sandbox=$sandboxes; $client=$clients}
else{
    $form=dropdown
    $listBox = New-Object System.Windows.Forms.ListBox
    $listBox.Location = New-Object System.Drawing.Point(10,40)
    $listBox.Size = New-Object System.Drawing.Size(260,20)
    $listBox.Height = 80




    #Write-host Enter the number corresponding the sandbox you want to use:`n
    for($i=1; $i -le $sandboxes.count; $i++){
        #write-host $i --> $sandboxes[$i-1]
        [void] $listBox.Items.Add($sandboxes[$i-1])

    }
    $form.Controls.Add($listBox)
    $result = $form.ShowDialog()

    if ($result -eq [System.Windows.Forms.DialogResult]::OK)
    {
        $sandbox = $listBox.SelectedItem
        $client = $clients[$sandboxes.indexof($sandbox)]
        
    }
    else{
        write-host "No sandbox selected. Exiting..."
        $sandbox=-1
        exit
    }

    #$sandbox=Read-host
   # $sandbox=$sandboxes[$sandbox-1]
}

#$sandbox=[string]$sandbox
Write-host You are using sandbox $sandbox
Write-host You are using perforce client $client
p4 set P4CLIENT=$client
#Import xml namespace

$doc_center= get_xml $sandbox\matlab\doc\tools\Oxygen\frameworks\tmwbook.framework\templates\tmwbook\Release_Notes_Book.xml

$ns= New-Object System.Xml.XmlNamespaceManager($doc_center.xml.NameTable)
$ns.AddNamespace("ns",$doc_center.xml.DocumentElement.xmlns)
$ns.AddNamespace("xlink",$doc_center.xml.DocumentElement.xlink)
$ns.AddNamespace("xi", $doc_center.xml.DocumentElement.xi)
$ns.AddNamespace("mw", $doc_center.xml.DocumentElement.mw)
$ns.AddNamespace("version", $doc_center.xml.DocumentElement.version)

$here=get-location

Set-Location $sandbox