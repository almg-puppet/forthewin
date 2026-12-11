# Defines the forthewin::adobereaderarch class, which is responsible for managing the installation and configuration of 
# Adobe Reader based on the system architecture (32-bit or 64-bit).
class forthewin::adobereaderarch (
  Optional[String] $installer_arch = undef,
  Boolean $verbose = $forthewin::params::verbose,
  ) inherits forthewin::params {

  if $verbose {
    info("[${trusted[certname]}] PARAMETERS:")
    info("[${trusted[certname]}] installer_arch            = ${installer_arch}")
  }

  if($installer_arch == 'x64') {
    include forthewin::adobereaderdc_x64
  } else {
    include forthewin::adobereaderdc
  }

}
