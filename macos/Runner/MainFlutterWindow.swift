import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    self.contentViewController = flutterViewController

    // Phone-like window so the mobile layout looks right on the desktop.
    self.setContentSize(NSSize(width: 480, height: 860))
    self.contentMinSize = NSSize(width: 360, height: 600)
    self.center()

    // Let the liquid-glass background run under a transparent title bar.
    self.titlebarAppearsTransparent = true
    self.titleVisibility = .hidden
    self.styleMask.insert(.fullSizeContentView)

    RegisterGeneratedPlugins(registry: flutterViewController)

    super.awakeFromNib()
  }
}
