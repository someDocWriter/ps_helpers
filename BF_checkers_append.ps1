#this script loops over a list of checker short names, and for each checker it adds the checker to the appropriate section of the results in the doc center.
#the new checkers are automatically sorted alphabetically by long name. Currently this script does not address compliance issue: section containing more than 20  links
#For defect groups that have more than one subsection (e.g programming or security) new results are appended to the first subsection.

Set-Variable sandbox_path \\mathworks\devel\sbs\21\nbenatma.sandbox\matlab\doc\src\toolbox
Set-Variable catalogs \\mathworks\devel\jobarchive\Bpolyspace_core\latest_pass\matlab\polyspace\src\shared\definitions\catalogs\;
#grab the list of checkers from a *.txt file
$list_path = Read-Host -prompt "Enter absolute path of text file containing list of checkers short names"
$list=Get-Content $list_path
[array]::sort($list) #sort list alphabetically

#Create xml objects for different polyspace catalogs
[xml]$defect_book= Get-Content $catalogs\defects_catalog.xml;
[xml]$iso_book=Get-Content $catalogs\iso-17961_catalog.xml;
[xml]$cert_book=Get-Content $catalogs\cert_catalog.xml;

   #create xml object for bugfinder doc_center
    $doc_center= ( Select-Xml -Path \\mathworks\devel\sbs\21\nbenatma.sandbox\matlab\doc\src\toolbox\bugfinder\doc_center\bugfinder_doc_center.xml -XPath / ).Node 
    #create xml object for bugfinder pve_results.xml
    #[xml]$pve_results=Get-Content \\mathworks\devel\sbs\21\nbenatma.sandbox\matlab\doc\src\toolbox\bugfinder\ug\pve_results.xml
    $pve_results= ( Select-Xml -Path \\mathworks\devel\sbs\21\nbenatma.sandbox\matlab\doc\src\toolbox\bugfinder\ug\pve_results.xml -XPath / ).Node

foreach ($i in $list){

    
 
    
    #Write-Host $i.trim()+" is the checker"
    $i=$i.trim() #remove any blank spaces

    $family=$chunkname=$topmodule=$module=$longnames=$longname=$xmlid=$hrefid=$newnode=$index=$null #initialize all variables to zero, might not be needed
    
    $family=$defect_book.SelectSingleNode("//*[@id='$i']").ParentNode.id #get defect family
    $chunkname=$family.replace("_", "-").replace("-DEFECTS", "").tolower()

    $check = $defect_book.SelectSingleNode("//*[@id='$i']")

    [xml]$refpage=Get-Content \\mathworks\devel\sbs\21\nbenatma.sandbox\matlab\doc\src\toolbox\bugfinder\ref\checks\check_$i.xml
    $xmlid=$refpage.refentry.id #get checker auto generated id
    $hrefid='bugfinder_ref#'+$xmlid

    $longname=$refpage.refentry.refnamediv.refname #get checker long name

######################
   #update doc center
    $topmodule=$doc_center.SelectSingleNode("//*[contains(@chunkname,'$chunkname')]").module
    if($topmodule.module.count -eq 2) { 
        $module=$topmodule 
        }
    else {
        $module=$topmodule.module #if defect family has more than one subsection, navigate to the first subsection
        }

    
    $longnames=$module[0].function.'#text' #get list of checker longnames

    
    

    $longnames+=$longname #add checker long name to list of long names for this particular family, and sort alphabetically
    [array]::sort($longnames)
    $index=$longnames.IndexOf($longname)

    #Write-Host $family $longnames.count `n $index `n 
    

    $newnode=$module[0].function[0].clone() #clone an existing node, and set its attributes to those of the checker we are adding
    $newnode.'#text'=$longname
    $newnode.href=$hrefid

    $module[0].InsertBefore($newnode, $module[0].function[$index]) #insert new node at proper location in the list
    $doc_center.save('W:\21\nbenatma.sandbox\matlab\doc\src\toolbox\bugfinder\doc_center\bugfinder_doc_center1.xml')
    
####################   
   #update classification of results by impact in pve_results.xml
   #format checker group to remove underscores and capitalize first letter
    $group=(Get-Culture).textinfo.ToTitleCase("$family".tolower());
    $group=$group.replace("_", " ").replace("Defects", "");
    $group=$group.trim();
    #navigate to "classification of defects by impact"
    $pvemodule=$pve_results.SelectSingleNode('//*[@chunkname="result-grouping-by-impact"]').section

    $impact=$check.impact+" Impact Defects" #Get impact of defect: High, Medium, Low

    Write-Host $impact`n
    Write-Host $longname `n
    Write-Host $group `n

    $impactindex=$pvemodule.title.IndexOf($impact)
    $groupindex=$pvemodule[$impactindex].section.title.IndexOf($group)#Go to appropriate defect group
    Write-Host $impactindex, $groupindex `n
    $pve_roles=$pvemodule[$impactindex].section[$groupindex].itemizedlist.listitem.para.link.role #grab all role attributes in this group

    $pve_lnames= New-Object System.Collections.ArrayList; #create new array to store defect long names

    for ($i=0;$i -lt $pve_roles.count; $i++){ #roles include xlink and long names. Only grab long names

        if (-not($i%2 -eq 0)){ 
            $pve_lnames+=$pve_roles[$i]
        }
      }

    #add checker long name to list of long names for this particular family, and sort alphabetically
    $pve_lnames+=$longname
    [array]::sort($pve_lnames)
    $lname_index=$pve_lnames.IndexOf($longname)
    Write-Host $lname_index

    $node_toclone=$pvemodule[$impactindex].section[$groupindex].itemizedlist.listitem
    if ($node_toclone.count -eq $null){ #if there is only one item in list, can't index, so clone item
        $new_pvenode=$node_toclone.clone()
        }
        else {                           #otherwise, index to first item in list and clone it
        $new_pvenode=$node_toclone[0].clone()
        }


    
    $new_pvenode.para.link.SetAttribute('role', $longname)
    $new_pvenode.para.link.href=$hrefid

    $pvemodule[$impactindex].section[$groupindex].itemizedlist.Insertbefore($new_pvenode, $pvemodule[$impactindex].section[$groupindex].itemizedlist.listitem[$lname_index])
   
     $pve_results.save('\\mathworks\devel\sbs\21\nbenatma.sandbox\matlab\doc\src\toolbox\bugfinder\ug\pve_results1.xml')
    #Write-Host $i is in $chunkname and has id bugfinder_ref#$xmlid
    #Write-Host The long name of $i is $longname
    }

   


    
    