cask "skill-control" do
  version "1.8.18,71"
  sha256 "cbd5c75d4e4cc9f9d12b182b2e617309cd8c07ff0b1b9744fc84f929f08f6550"

  url "https://skillcontrol.com.br/downloads/Skill-Control-1.8.18-Mac-Apple-Silicon.dmg"
  name "Skill Control"
  desc "Gerenciador de skills para agentes de IA"
  homepage "https://skillcontrol.com.br"

  depends_on arch: :arm64
  depends_on macos: :sonoma

  app "Skill Control.app"
end
