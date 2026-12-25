$ErrorActionPreference = 'Stop'
$files = Get-ChildItem -Path force-app,manifest -Recurse -Filter '*.xml'
foreach ($file in $files) {
    [xml]$doc = Get-Content -LiteralPath $file.FullName -Raw -Encoding UTF8
    if ($doc.DocumentElement.NamespaceURI -ne 'http://soap.sforce.com/2006/04/metadata') {
        throw "Invalid namespace in $file"
    }
}
Write-Output "Parsed $($files.Count) Salesforce XML files."
