."H:\xml_script\include\start.ps1"

$list=("polyspace_bug_finder_server/gs/ch_post_submission_workflows.xml",
"polyspace_code_prover_server/gs/ch_post_submission_workflows.xml",
"shareddoc/polyspace/getting_started/send_bug_finder_analysis_to_locally_hosted_server.xml",
"shareddoc/polyspace/getting_started/send_code_prover_analysis_to_locally_hosted_server.xml",
"shareddoc/polyspace/ref/analysis_options/options/command_line_code_behavior_specifications.xml",
"shareddoc/polyspace/ref/analysis_options/options/command_line_import_comments.xml",
"shareddoc/polyspace/ref/analysis_options/options/command_line_regex_replace_rgx_regex_replace_fmt.xml",
"shareddoc/polyspace/ref/analysis_options/options/command_line_report_output_name.xml",
"shareddoc/polyspace/ref/analysis_options/options/command_line_sources.xml",
"shareddoc/polyspace/ref/analysis_options/options/command_line_submit_job_from_previous_compilation.xml",
"shareddoc/polyspace/ref/functions/psconfig_options.xml",
"shareddoc/polyspace/troubleshooting/sqlite_io_error.xml",
"shareddoc/polyspace/ug/configuration/server/ch_analysis_on_server.xml",
"shareddoc/polyspace/ug/configuration/server/ch_analysis_on_server_polyspace_configure_autosar.xml",
"shareddoc/polyspace/ug/configuration/shared/ch_inputs_and_stubbing.xml",
"shareddoc/polyspace/ug/configuration/shared/sec_configure_on_desktop_and_generate_scripts.xml",
"shareddoc/polyspace/getting_started/access_getting_started.xml",
"shareddoc/polyspace/getting_started/installation/quick_start_guide.xml",
"shareddoc/polyspace/getting_started/upload_to_polyspace_access.xml",
"shareddoc/polyspace/ref/analysis_options/api_properties/properties.xml",
"shareddoc/polyspace/ref/functions/dos_command_polyspace_access.xml")
write-host you are using $sandbox
foreach($file in $list){
    $path="$sandbox\matlab\doc\src\toolbox\$file"

    $xml=get_xml $path
    p4 edit $path | Out-Null
    $spaces=$xml.selectnodes("//*[@shareproduct or @presentation]", $ns)
    $presentation_c=($spaces.presentation -match " ").count
    $shareproduct_c=($spaces.shareproduct -match " ").count

    if($presentation_c -or $shareproduct_c ){
        $file
        foreach($space in $spaces){
            $shareproduct=$space.shareproduct
            $presentation=$space.presentation

            if($shareproduct -match " "){
                $shareproduct=$shareproduct -replace " ", ""
                $space.shareproduct="$shareproduct"
                $space.shareproduct
            }
            if($presentation -match " "){
                $presentation=$presentation -replace " ", ""
                $space.presentation="$presentation"
                $space.presentation
            }
            #$presentation -match " "
        }
       # $spaces
    }
    save_noBOM $path $xml
}