class forthewin::adobereader::config_x64 {

  $adobe_lockdown_key = 'HKLM\SOFTWARE\Policies\Adobe\Adobe Acrobat\DC\FeatureLockDown'

  registry_key { [$adobe_lockdown_key, "${adobe_lockdown_key}\\cServices"]:
    ensure => present,
  }

  # Força o comportamento de Reader x64 sem exigir conta Adobe
  #registry_value { "${adobe_lockdown_key}\\bIsSCReducedModeEnforcedEx":
  #  ensure => present,
  #  type   => dword,
  #  data   => 1,
  #}

  # Oculta o tour inicial (FTE) e opções de autenticação na barra superior
  registry_value { "${adobe_lockdown_key}\\bToggleFTE":
    ensure => present,
    type   => dword,
    data   => 1,
  }
  #Retirado para não bloquear a opção de login do Adobe Sign, pois o mesmo é utilizado para assinatura de documentos
  #registry_value { "${adobe_lockdown_key}\\bSuppressSignOut":
  #  ensure => present,
  #  type   => dword,
  #  data   => 1,
  #}

  # Desativa serviços online da Adobe (mantendo atualizações de segurança locais intactas)
  #registry_value { "${adobe_lockdown_key}\\cServices\\bUpdater":
  #  ensure => present,
  #  type   => dword,
  #  data   => 0,
  #}
  registry_key { "${adobe_lockdown_key}\\cIPM":
    ensure => present,
  }

  # Bloqueia ofertas de upgrade (Acrobat Pro) e cards de Teste Grátis
  registry_value { "${adobe_lockdown_key}\\bAcroSuppressUpsell":
    ensure => present,
    type   => dword,
    data   => 1,
  }

  registry_value { "${adobe_lockdown_key}\\bToggleSophiaWebInfra":
    ensure => present,
    type   => dword,
    data   => 0,
  }

  registry_value { "${adobe_lockdown_key}\\bToggleDCAppCenter":
    ensure => present,
    type   => dword,
    data   => 1,
  }

  # Remove o gatilho de assinatura eletrônica comercial (Adobe Sign)
  registry_value { "${adobe_lockdown_key}\\cServices\\bToggleAdobeSign":
    ensure => present,
    type   => dword,
    data   => 1,
  }

  # Desativa mensagens promocionais internas (In-Product Messaging)
  registry_value { "${adobe_lockdown_key}\\cIPM\\bShowMsgAtLaunch":
    ensure => present,
    type   => dword,
    data   => 0,
  }

  registry_value { "${adobe_lockdown_key}\\cIPM\\bDontShowMsgWhenViewingDoc":
    ensure => present,
    type   => dword,
    data   => 0,
  }
}
