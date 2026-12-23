Param(
  [string]$configuration = "Debug",
  [string]$publicationDir = ""
)

Push-Location $PSScriptRoot\..\

#Remove binaries
Get-ChildItem * -Include obj -Recurse | Remove-Item -Recurse
Get-ChildItem * -Include bin -Recurse | Remove-Item -Recurse

#Restore packages
dotnet restore .\Vonk.Facade.Starter.slnx

dotnet build .\Vonk.Facade.Starter.slnx --configuration $configuration

# Stop here, so a failed build does not remove the previous publication
If ($LASTEXITCODE -ne 0) { Pop-Location; exit $LASTEXITCODE }

If ($publicationDir -ne "")
{
    #remove the old publication directory
    If(Test-path "$publicationDir") {Remove-item "$publicationDir" -Recurse -Force}

    #publish to the publication directory
    dotnet publish .\Visi.Repository\Visi.Repository.csproj -c $configuration -o "$publicationDir"
}
Else #publish to the default outputdir, bin\<configuration>\<platform>\publish
{
    dotnet publish .\Visi.Repository\Visi.Repository.csproj -c $configuration 
}

Pop-Location
