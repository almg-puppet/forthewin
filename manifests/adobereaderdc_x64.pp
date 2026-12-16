# Patches and installation sources: https://www.adobe.com/devnet-docs/acrobatetk/tools/ReleaseNotesDC/index.html
class forthewin::adobereaderdc_x64 (
  Optional[String] $base_filename = undef,
  String $base_version = '2021.001.20135',
  String $installer_path = "${forthewin::params::repo_basepath}\\adobe",
  String $lang = 'pt_BR',
  Optional[String] $reader_update_filename = undef,
  Pattern[/\A[0-9]+[.][0-9]+[.][0-9]+\Z/] $reader_update_version,
  Boolean $force_downgrade = false,
  Boolean $verbose = $forthewin::params::verbose,
  ) inherits forthewin::params {

  if $verbose {
    info("[${trusted[certname]}] PARAMETERS:")
    info("[${trusted[certname]}] base_filename           = ${base_filename}")
    info("[${trusted[certname]}] base_version            = ${base_version}")
    info("[${trusted[certname]}] installer_path          = ${installer_path}")
    info("[${trusted[certname]}] lang                    = ${lang}")
    info("[${trusted[certname]}] reader_update_filename  = ${reader_update_filename}")
    info("[${trusted[certname]}] reader_update_version   = ${reader_update_version}")
    info("[${trusted[certname]}] force_downgrade         = ${force_downgrade}")
  }

  # Version parsing
  $product = split($base_version, '[.]')[0] ? {'2021' => 'DC', default => fail('Unsupported product! Check [base_version].')}
  $flat_base_version = join(split($base_version, '[.]'), '')
  $reader_flat_update_version = join(split($reader_update_version, '[.]'), '')

	# Set varibles based on existing facts
  $is_adobereaderdc_installed = $facts[is_adobereaderdc_installed]
  $is_adobereaderdc_x64_installed = $facts[is_adobereaderdc_x64_installed]
  $adobereaderdc_x64_version = $facts[adobereaderdc_x64_version]

  # Set base installer path
  if $base_filename {
    $base_installer = "${installer_path}\\${base_filename}"
  } else {
    $base_installer = "${installer_path}\\adobe_reader.exe"
  }

  # Set update installer path for READER
  if $reader_update_filename {
    $reader_update_installer = "${installer_path}\\${reader_update_filename}"
  } else {
    $reader_update_installer = "${installer_path}\\AcroRdrDCx64Upd${reader_flat_update_version}.msp"
  }

  if $verbose {
    info("[${trusted[certname]}] VARIABLES:")
    info("[${trusted[certname]}] adobereaderdc_version       = ${adobereaderdc_version}")
    info("[${trusted[certname]}] base_installer              = ${base_installer}")
    info("[${trusted[certname]}] is_adobereaderdc_installed  = ${is_adobereaderdc_installed}")
    info("[${trusted[certname]}] flat_base_version           = ${flat_base_version}")
    info("[${trusted[certname]}] product                     = ${product}")
    info("[${trusted[certname]}] reader_flat_update_version  = ${reader_flat_update_version}")
    info("[${trusted[certname]}] reader_update_installer     = ${reader_update_installer}")
  }

  # Set package variables used by both initial installation and forced downgrade
  $language = $lang ? {'pt_BR' => ' - Português', default => ''}
  $package_title = "Adobe Reader ${product} ${base_version}"
  $package_name = "Adobe Acrobat Reader${language}"
  $base_install_exec_command = "\"${base_installer}\" /sAll /rs /msi EULA_ACCEPT=YES"


if $is_adobereaderdc_x64_installed  {
 # Se adobe 64 bit instalado, apenas atualiza para a versão mais recente caso seja maior que a instalada
  if versioncmp($reader_update_version, $adobereaderdc_x64_version) == 1 {
    $reader_exec_title = "Adobe Reader ${reader_update_version}"
    $reader_exec_command = "C:\\Windows\\System32\\msiexec.exe /update ${reader_update_installer} /qn"

    if $verbose {
      info("[${trusted[certname]}] adobereaderdc_x64_version   = ${adobereaderdc_x64_version}")
      info("[${trusted[certname]}] reader_exec_title   = ${reader_exec_title}")
      info("[${trusted[certname]}] reader_exec_command = ${reader_exec_command}")
    }

    exec { $reader_exec_title:
      command => $reader_exec_command
    }
  }
} else {
    exec { $package_title:
      command => $base_install_exec_command,
      returns => [0, 3010],
    }
  }
}
