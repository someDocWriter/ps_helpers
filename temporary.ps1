[xml]$doc=New-Object System.Xml.XmlDocument
	
$dec = $doc.CreateXmlDeclaration("1.0","UTF-8",$null)

$doc.AppendChild($dec)

$doc.AppendChild($doc.CreateComment("Copyright 2018 The MathWorks, Inc."))

$standard=$doc.CreateElement("standard")
$standard.Attributes.Append($doc.CreateAttribute("xsi", "noNamespaceSchemaLocation", "external_standards_catalog_schema.xsd"))
$standard.Attributes.Append($doc.CreateAttribute("xmlns", "xsi", "http://www.w3.org/2001/XMLSchema-instance"))
#$standard.Attributes.Append($doc.CreateAttribute("xsi", "noNamespaceSchemaLocation", "external_standards_catalog_schema.xsd"))
$doc.AppendChild($standard)

<#
<standard xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:noNamespaceSchemaLocation="external_standards_catalog_schema.xsd" name="SEI CERT CPP" revision="2006" type="External Standard">
#>


$utf8WithoutBom = New-Object System.Text.UTF8Encoding($false)
$saveParam = New-Object System.IO.StreamWriter("C:\users\nbenatma\Desktop\catalog.xml", $false, $utf8WithoutBom)
$doc.Save($saveParam)
$saveParam.Close()