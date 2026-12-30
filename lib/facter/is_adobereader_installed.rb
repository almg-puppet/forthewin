Facter.add("is_adobereaderxi_installed") do
  confine :os do |os|
    os['name'] == 'windows'
  end
  setcode do
    if File.file?('C:\Program Files (x86)\Adobe\Reader 11.0\Reader\AcroRd32.exe')
        true
    else
        false
    end
  end
end

Facter.add("adobereaderxi_version") do
  confine :os do |os|
    os['name'] == 'windows'
  end
  setcode do
    version = '0.0.0'
    if Facter.value(:is_adobereaderxi_installed)
      reg = `reg query "HKEY_LOCAL_MACHINE\\SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Installer\\UserData\\S-1-5-18\\Products\\68AB67CA7DA76401B744BA0000000010\\InstallProperties" /v DisplayVersion | find /i "displayversion"`
      if !reg.empty?
        version = reg.split()[2]
      end
    end
    version
  end
end

Facter.add("is_adobereaderdc_installed") do
  confine :os do |os|
    os['name'] == 'windows'
  end
  setcode do
    if File.file?('C:\Program Files (x86)\Adobe\Acrobat Reader DC\Reader\AcroRd32.exe')
        true
    else
        false
    end
  end
end

Facter.add("adobereaderdc_version") do
  confine :os do |os|
    os['name'] == 'windows'
  end
  setcode do
    version = '0.0.0'
    if Facter.value(:is_adobereaderdc_installed)
      reg = `reg query "HKEY_LOCAL_MACHINE\\SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Installer\\UserData\\S-1-5-18\\Products\\68AB67CA7DA76401B744CAF070E41400\\InstallProperties" /v DisplayVersion | find /i "displayversion"`
      if !reg.empty?
        version = reg.split()[2]
      end
    end
    version
  end
end

Facter.add("is_adobeacrobatdc_installed") do
  confine :os do |os|
    os['name'] == 'windows'
  end
  setcode do
    if File.file?('C:\Program Files\Adobe\Acrobat DC\Acrobat\Acrobat.exe')
        true
    else
        false
    end
  end
end

Facter.add("adobeacrobatdc_version") do
  confine :os do |os|
    os['name'] == 'windows'
  end
  setcode do
    version = '0.0.0'
    if Facter.value(:is_adobeacrobatdc_installed)
      reg = `reg query "HKEY_LOCAL_MACHINE\\SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Installer\\UserData\\S-1-5-18\\Products\\68AB67CA640133017706CB5110E47A00\\InstallProperties" /v DisplayVersion | find /i "displayversion"`
      if !reg.empty?
        version = reg.split()[2]
      end
    end
    version
  end
end

Facter.add("is_adobereaderdc_x64_installed") do
  confine :os do |os|
    os['name'] == 'windows'
  end

  setcode do
    require 'win32/registry'
    is_reader_x64 = false
    exe_path = 'C:/Program Files/Adobe/Acrobat DC/Acrobat/Acrobat.exe'
    reg_path = 'SOFTWARE\Adobe\Adobe Acrobat\DC\Installer'

    if File.file?(exe_path)
      begin
        # 0x0100 (KEY_WOW64_64KEY) força a leitura na árvore nativa de 64 bits
        Win32::Registry::HKEY_LOCAL_MACHINE.open(reg_path, Win32::Registry::KEY_READ | 0x0100) do |reg|
          package_level = reg['SCAPackageLevel'] rescue nil
          is_reader_x64 = (package_level == 1)
        end
      rescue Win32::Registry::Error
        is_reader_x64 = false
      end
    end

    is_reader_x64
  end
end

Facter.add('adobereaderdc_x64_version') do
  confine :os do |os|
    os['name'] == 'windows'
  end

  setcode do
    require 'base64'

    script = <<~POWERSHELL
      [Console]::OutputEncoding = [System.Text.Encoding]::UTF8
      $paths = @(
        'HKLM:\\SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Uninstall',
        'HKLM:\\SOFTWARE\\WOW6432Node\\Microsoft\\Windows\\CurrentVersion\\Uninstall'
      )
      $version = $paths | ForEach-Object {
        Get-ChildItem -Path $_ -ErrorAction SilentlyContinue | ForEach-Object {
          $name = $_.GetValue('DisplayName')
          if ($name -like '*Adobe Acrobat*') {
            $_.GetValue('DisplayVersion')
          }
        }
      } | Select-Object -First 1
      if ($version) { $version.ToString().Trim() }
    POWERSHELL

    encoded = Base64.strict_encode64(script.encode('UTF-16LE'))
    output = Facter::Core::Execution.execute("powershell.exe -NoProfile -NonInteractive -EncodedCommand #{encoded}")
    version = output.to_s.encode('UTF-8', invalid: :replace, undef: :replace, replace: '').strip
    version.empty? ? nil : version
  end
end