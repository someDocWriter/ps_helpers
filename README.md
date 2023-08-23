# Get Started
## Prerequisites
* Windows operating system. The scripts are currenlty not supported on other operating systems.
* Check that the execution policy for PowerShell is set correctly.
  1. Open PowerShell as an **administrator** and run the command `Get-ExecutionPolicy`. If the command does not return `RemoteSigned`, run this command:<br>
  `Set-ExecutionPolicy RemoteSigned`
  1. If after updating the execution policy you still run into issues running scripts, enter this command instead: `Set-ExecutionPolicy Unrestricted`
* `git`. To check whether you already have git installed on your machine, open a command terminal and enter `git --version`. If the command is unrecognized, you can download Git for Windows from the **Software Center**.

## Cloning This Repository
Open PowerShell, `cd` to a folder where you want to store the repo, and run this command:

`git clone https://insidelabs-git.mathworks.com/nbenatma/xml_script.git`

The `xml_script` folder is created in the current directory and contains all the available scripts.


# Usage
|Action| Location of Script | Example|
|------|--------------------|--------|
|Update book version numbers| `xml_script\Doc checks\update_version_number.ps1`| `update_version_number.ps1 -version 24a1 -productFolder polyspace_test`<br>If you omit `-productFolder` the script updates the version numbers for all the Polyspace product books.<br>The version is mandatory, if you omit `-version`, you are asked to enter at the command line. To find the version for the current release, see [PaRC](https://inside-apps.mathworks.com/parc/)|