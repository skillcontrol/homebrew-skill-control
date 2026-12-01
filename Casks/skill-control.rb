cask "skill-control" do
  version "1.9.0,85"
  sha256 "783876b3475e16146bff06357e63360c463a02d402133fbc6e7921a04b9a49cd"

  url "https://skillcontrol.com.br/downloads/Skill-Control-1.9.0-Mac-Apple-Silicon.dmg"
  name "Skill Control"
  desc "Gerenciador de skills para agentes de IA"
  homepage "https://skillcontrol.com.br"

  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "Skill Control.app"
end
