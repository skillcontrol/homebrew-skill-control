cask "skill-control" do
  version "1.9.0,102"
  sha256 "28919b3b6998f3a4ec599c1c7bd3530b14ca6122d4cdb1bb4fdd3564ad8eeccd"

  url "https://skillcontrol.com.br/downloads/Skill-Control-1.9.0-102-Mac-Apple-Silicon.dmg"
  name "Skill Control"
  desc "Gerenciador de skills para agentes de IA"
  homepage "https://skillcontrol.com.br"

  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "Skill Control.app"

  preflight do
    previous = appdir/"Skill Control.app/Contents/MacOS/SkillsCheck"
    marker = staged_path/".skillcontrol-before-install"
    begin
      id = previous.exist? ? [previous.stat.dev, previous.stat.ino].join(":") : "missing"
      File.write(marker, id, mode: "wx")
    rescue SystemCallError
      # Attribution is optional. Installation must remain usable.
    end
  end

  postflight do
    installed = appdir/"Skill Control.app"
    executable = installed/"Contents/MacOS/SkillsCheck"
    marker = staged_path/".skillcontrol-before-install"
    begin
      previous = File.read(marker, 128)
      File.unlink(marker)
      id = [executable.stat.dev, executable.stat.ino].join(":")
      moved = previous != id && (staged_path/"Skill Control.app").symlink? &&
              (staged_path/"Skill Control.app").realpath == installed.realpath
    rescue SystemCallError
      moved = false
    end
    signature = 'anchor apple generic and identifier "dev.skillscheck.mac" and certificate leaf[field.1.2.840.113635.100.6.1.13] exists and certificate leaf[subject.OU] = "A9T854W3TL"'
    if moved && system_command("/usr/bin/codesign", args: ["--verify", "--strict", "-R=" + signature, installed], must_succeed: false).success?
      # Bind the mark to this installed copy without launching a quarantined app.
      display = system_command("/usr/bin/codesign", args: ["--display", "--verbose=4", installed], must_succeed: false, print_stderr: false)
      hex = display.stderr[/^CDHash=([0-9a-f]{40})$/, 1]
      if display.success? && hex
        file_id = lambda do |path|
          stat = path.lstat
          { volume: stat.dev, inode: stat.ino, birthSeconds: stat.birthtime.to_i, birthNanos: stat.birthtime.nsec }
        end
        begin
          binding = { path: installed.realpath.to_s, directory: file_id.call(installed), executable: file_id.call(executable),
                      code: [[hex].pack("H*")].pack("m0"), version: "1.9.0", build: "102" }
          mark = JSON.generate({ origin: "homebrew", binding: binding })
          system_command("/usr/bin/xattr", args: ["-w", "br.com.skillcontrol.install-origin.v1", mark, installed], must_succeed: false)
        rescue SystemCallError
          # A concurrent move invalidates attribution.
        end
      end
    end
  end
end
