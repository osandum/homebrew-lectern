class Lectern < Formula
  include Language::Python::Virtualenv

  desc "Read-only Markdown viewer for GNOME, in the style of Papers"
  homepage "https://github.com/osandum/lectern"
  url "https://github.com/osandum/lectern/archive/refs/tags/v0.4.11.tar.gz"
  sha256 "286a9fafad74913bf594fcec1e285921e3bdb940cc092e3501a3aa1b758fff58"
  head "https://github.com/osandum/lectern.git", branch: "main"
  license "GPL-2.0-or-later"

  depends_on "gtk4"
  depends_on "libadwaita"
  depends_on "librsvg"
  depends_on "libsoup" # remote images, fetched only when asked for
  depends_on "pygobject3"
  depends_on "python@3.15"

  resource "linkify-it-py" do
    url "https://files.pythonhosted.org/packages/45/98/7a1a5f31fd5c7ba93e963b168e244b8e3dd705b3d2a718e3c3307583bf57/linkify_it_py-2.2.0.tar.gz"
    sha256 "907acd2d17ac1fbb9ddb62c8957ccbd6158cac602231a15c3b0cd1e215f03cee"
  end

  resource "markdown-it-py" do
    url "https://files.pythonhosted.org/packages/16/fc/cee2c45553c9a9bf77d8b0c391560c556d7ed756b1f0bb35eb5d48db09ea/markdown_it_py-4.3.0.tar.gz"
    sha256 "91a58fa5b72c71a40cf7177250fd767480d7a2bb3ac426ccfb76fb90305fdaaa"
  end

  resource "mdit-py-plugins" do
    url "https://files.pythonhosted.org/packages/ad/a4/77a4e1be19fd9b08993c76d5e54979ac836b327754f1f5fecfed1b56cc67/mdit_py_plugins-0.7.0.tar.gz"
    sha256 "26d2179227aaf4d1dc7acffe7a738cbd15cade6b5a61cff0a2cbf9fed93efede"
  end

  resource "mdurl" do
    url "https://files.pythonhosted.org/packages/d6/54/cfe61301667036ec958cb99bd3efefba235e65cdeb9c84d24a8293ba1d90/mdurl-0.1.2.tar.gz"
    sha256 "bb413d29f5eea38f31dd4754dd7377d4465116fb207585f97bf925588687c1ba"
  end

  resource "pygments" do
    url "https://files.pythonhosted.org/packages/49/2e/ced460408999b33da6b31b0021b0f37d329e202d4169aeb164493778f25b/pygments-2.21.0.tar.gz"
    sha256 "610ca751c9bc2492b38eb9a38a7fbc93edbbb2d7182edaf34e66ae493dee5c8c"
  end

  resource "uc-micro-py" do
    url "https://files.pythonhosted.org/packages/78/67/9a363818028526e2d4579334460df777115bdec1bb77c08f9db88f6389f2/uc_micro_py-2.0.0.tar.gz"
    sha256 "c53691e495c8db60e16ffc4861a35469b0ba0821fe409a8a7a0a71864d33a811"
  end

  def install
    # PyGObject, and the GTK4/libadwaita typelibs with it, come from
    # Homebrew's pygobject3, not from PyPI -- the venv has to see them.
    virtualenv_install_with_resources(system_site_packages: true)

    return unless OS.mac?

    # Lectern.app runs Lectern in its own executable, embedding Python, so
    # macOS shows Lectern's name and icon and Finder's open events reach it.
    # It points at opt_libexec, which survives upgrades.
    ENV["PYTHON_CONFIG"] = formula_opt_bin("python@3.15")/"python3.15-config"
    system "build-aux/macos/build-app.sh", opt_libexec/"bin/python", version,
           HOMEBREW_PREFIX/"lib", prefix/"Lectern.app"
  end

  def caveats
    return unless OS.mac?

    <<~EOS
      To open Markdown files with Lectern from Finder, link the app into
      Applications:
        ln -sf #{opt_prefix}/Lectern.app /Applications/
    EOS
  end

  test do
    # brew test runs sandboxed from the window server, so nothing may
    # initialise GTK: require_version proves the GTK4/libadwaita typelibs
    # resolve without it, and the parse proves the Python side does.
    (testpath/"t.md").write "# Hi\n\n| a | b |\n|---|---|\n| 1 | 2 |\n"
    output = shell_output("#{libexec}/bin/python -c '#{<<~PY}' 2>&1")
      import gi
      gi.require_version("Gtk", "4.0")
      gi.require_version("Adw", "1")
      from lectern.document import make_parser
      tokens = make_parser().parse(open("t.md").read())
      print(" ".join(t.type for t in tokens))
    PY
    assert_match "table_open", output
    return unless OS.mac?

    # Running the app would start GTK, so check the bundle is complete.
    app = prefix/"Lectern.app/Contents"
    assert_predicate app/"MacOS/Lectern", :executable?
    assert_path_exists app/"Resources/Lectern.icns"
    assert_equal version.to_s, shell_output("plutil -extract CFBundleVersion raw #{app}/Info.plist").strip
  end
end
