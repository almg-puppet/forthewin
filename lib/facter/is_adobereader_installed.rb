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

Facter.add("adobereaderdc_x64_version") do
  confine :os do |os|
    os['name'] == 'windows'
  end

  setcode do
    require 'win32/registry'
    version = nil
    paths = [
      'SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall',
      'SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall'
    ]

    paths.each do |reg_path|
      begin
        Win32::Registry::HKEY_LOCAL_MACHINE.open(reg_path, Win32::Registry::KEY_READ | 0x0100) do |reg|
          reg.each_key do |key|
            reg.open(key) do |subkey|
              name = subkey['DisplayName'] rescue nil
              next unless name

              safe_name = name.to_s.encode('UTF-8', invalid: :replace, undef: :replace, replace: '')
              if safe_name.include?('Adobe Acrobat')
                version = subkey['DisplayVersion'] rescue nil
                break
              end
            end
          end
        end
      rescue Win32::Registry::Error
        next
      end
      break if version
    end

    version
  end
end