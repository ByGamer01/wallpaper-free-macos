// Wallpaper Free: video en bucle como fondo de escritorio, en todas las pantallas.
// Uso: WallpaperFree [ruta-al-video]  (sin ruta: usa el último elegido o pregunta)
import AppKit
import AVFoundation

final class App: NSObject, NSApplicationDelegate {
    var windows: [NSWindow] = []
    var loopers: [AVPlayerLooper] = []
    var status: NSStatusItem!
    let key = "videoPath"

    func applicationDidFinishLaunching(_ n: Notification) {
        status = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        status.button?.image = NSImage(systemSymbolName: "play.rectangle", accessibilityDescription: "Wallpaper Free")
        let menu = NSMenu()
        menu.addItem(withTitle: "Elegir vídeo…", action: #selector(choose), keyEquivalent: "")
        menu.addItem(.separator())
        menu.addItem(withTitle: "Salir", action: #selector(NSApp.terminate(_:)), keyEquivalent: "q")
        status.menu = menu

        let arg = CommandLine.arguments.dropFirst().first
        if let p = arg ?? UserDefaults.standard.string(forKey: key), FileManager.default.fileExists(atPath: p) {
            play(p)
        } else {
            choose()
        }
        // Rehacer ventanas si se conecta/desconecta una pantalla
        NotificationCenter.default.addObserver(forName: NSApplication.didChangeScreenParametersNotification, object: nil, queue: .main) { [weak self] _ in
            guard let self, let p = UserDefaults.standard.string(forKey: self.key) else { return }
            self.play(p)
        }
    }

    @objc func choose() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.movie]
        NSApp.activate(ignoringOtherApps: true)
        if panel.runModal() == .OK, let url = panel.url { play(url.path) }
    }

    func play(_ path: String) {
        UserDefaults.standard.set(path, forKey: key)
        windows.forEach { $0.close() }
        windows = []; loopers = []
        let item = AVPlayerItem(url: URL(fileURLWithPath: path))
        for screen in NSScreen.screens {
            let w = NSWindow(contentRect: screen.frame, styleMask: .borderless, backing: .buffered, defer: false)
            w.level = NSWindow.Level(Int(CGWindowLevelForKey(.desktopWindow)))
            w.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
            w.ignoresMouseEvents = true
            w.isReleasedWhenClosed = false
            w.backgroundColor = .black
            let player = AVQueuePlayer()
            player.isMuted = true
            loopers.append(AVPlayerLooper(player: player, templateItem: item.copy() as! AVPlayerItem))
            let view = NSView(frame: screen.frame)
            view.wantsLayer = true
            let layer = AVPlayerLayer(player: player)
            layer.videoGravity = .resizeAspectFill
            layer.frame = view.bounds
            layer.autoresizingMask = [.layerWidthSizable, .layerHeightSizable]
            view.layer?.addSublayer(layer)
            w.contentView = view
            w.setFrame(screen.frame, display: true)
            w.orderBack(nil)
            player.play()
            windows.append(w)
        }
    }
}

let app = NSApplication.shared
app.setActivationPolicy(.accessory) // sin icono en el Dock
let delegate = App()
app.delegate = delegate
app.run()
