class Localcommander < Formula
  desc "Connect AI clients to paired LocalCommander devices"
  homepage "https://localcommander.com.pl"
  url "https://github.com/Arcix3122/localcommander-mcp/releases/download/v0.1.0/localcommander-0.1.0.tgz"
  sha256 "0b75a8c4e5f9e2cbcd1ee83632a07c8ade06aa6c5832809261f0b024cbf11a7d"
  license "MIT"

  depends_on "node"

  resource "dependency-lock" do
    url "https://raw.githubusercontent.com/Arcix3122/localcommander-mcp/v0.1.0/package-lock.json"
    version "0.1.0"
    sha256 "e2ac6159604ee859fd338e465cf2f8158b1c855b052e8107e6f98b204931b76c"
  end

  def install
    # npm tarballs omit package-lock.json. A publishable shrinkwrap preserves
    # the release's complete dependency graph during the standard global-layout
    # npm installation under this formula's private prefix.
    resource("dependency-lock").stage do
      buildpath.install "package-lock.json" => "npm-shrinkwrap.json"
    end
    package_json = JSON.parse((buildpath/"package.json").read)
    package_json["files"] |= ["npm-shrinkwrap.json"]
    File.write(buildpath/"package.json", JSON.pretty_generate(package_json) + "\n")

    # A Homebrew installation must use its installed bridge and Node runtime.
    # Avoid npx fetching another copy when Claude Desktop starts the server.
    node_binary = (Formula["node"].opt_bin/"node").to_s
    client_script = (opt_libexec/"lib/node_modules/localcommander/bin/localcommander.js").to_s
    inreplace "lib/constants.js",
              "return { command: 'npx', args: ['-y', RELEASE_SPEC, 'serve'] };",
              "return { command: #{node_binary.to_json}, args: [#{client_script.to_json}, 'serve'] };"

    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  def caveats
    <<~EOS
      This installs the LocalCommander MCP client, not the device agent.
      You need a LocalCommander account and an online, paired device.
      Device installation and pairing: https://localcommander.com.pl/connect

      Configure your AI application with:
        localcommander setup

      Installation itself does not change your AI client settings or sign in.
    EOS
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/localcommander --version").strip

    cursor = JSON.parse(shell_output("#{bin}/localcommander config --client cursor"))
    assert_equal "https://localcommander-public.smartnajeminfo.workers.dev/mcp",
                 cursor.fetch("mcpServers").fetch("localcommander").fetch("url")

    desktop = JSON.parse(shell_output("#{bin}/localcommander config --client claude-desktop"))
                  .fetch("mcpServers").fetch("localcommander")
    assert_equal (Formula["node"].opt_bin/"node").to_s, desktop.fetch("command")
    assert_equal [(opt_libexec/"lib/node_modules/localcommander/bin/localcommander.js").to_s, "serve"],
                 desktop.fetch("args")
    assert_predicate Pathname.new(desktop.fetch("args").first), :file?

    proxy_package = libexec/"lib/node_modules/localcommander/node_modules/mcp-remote/package.json"
    assert_equal "0.17.2", JSON.parse(proxy_package.read).fetch("version")

    refute_predicate testpath/".cursor/mcp.json", :exist?
    refute_predicate testpath/".mcp-auth", :exist?
  end
end
