."H:\xml_script\include\start.ps1"


function flattenXinclude($xinclude, $xmlObj){
   $oldPWD=get-location

   set-location (split-path $xmlObj.path -parent)
   $xincludePath=resolve-path $xinclude.href
   $xincludeXML=get_xml $xincludePath

   #select node of interest but ignore xml or @whitespace nodes
   $nodeName=$xincludeXML.xml.childnodes.name -notmatch "xml" -notmatch "#whitespace"
 
   $toInsert=new_elem $nodeName $xmlObj.xml
   if($xincludeXML.xml.$nodename.id){
      $id=$xincludeXML.xml.$nodename.id
      $toInsert.SetAttribute('xml:id',"$id")
   }
   $toInsert.innerxml=$xincludeXML.xml.$nodeName.innerxml
   $xinclude.parentnode.insertbefore($toInsert,$xinclude) | Out-Null
   $xinclude.parentnode.removechild($xinclude) | out-null


   set-location $oldPWD


}

$files=Get-ChildItem $sandbox\matlab\doc\src\toolbox\shareddoc\polyspace\ref\checks\bugfinder\*.xml

foreach($file in $files){

   $xmlOBJ=get_xml $file.fullname
   $xincludes=$xmlOBJ.xml.SelectNodes("//xi:include[@href[contains(.,'../internal/')]]", $ns)
   if($xincludes.count -eq 0){
      continue
   }
   else{
      $xmlOBJ.checkout+=1
      p4 edit $xmlOBJ.path
   }

   foreach($xinclude in $xincludes){
      flattenXinclude $xinclude $xmlOBJ
   }

   if($xmlOBJ.checkout){
      save_noBOM $xmlOBJ
   }
   

}