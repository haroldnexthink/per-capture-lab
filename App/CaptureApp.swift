import SwiftUI
import ReplayKit

@main struct CaptureApp: App {
    var body: some Scene { WindowGroup { CaptureView() } }
}

struct BroadcastPicker: UIViewRepresentable {
    func makeUIView(context: Context) -> RPSystemBroadcastPickerView {
        let picker = RPSystemBroadcastPickerView(frame: CGRect(x: 0, y: 0, width: 60, height: 60))
        let plugins = Bundle.main.builtInPlugInsURL
        let urls = plugins.flatMap { try? FileManager.default.contentsOfDirectory(at: $0, includingPropertiesForKeys: nil) } ?? []
        picker.preferredExtension = urls.filter { $0.pathExtension == "appex" }
            .compactMap { Bundle(url: $0)?.bundleIdentifier }.first
        picker.showsMicrophoneButton = false
        return picker
    }
    func updateUIView(_ uiView: RPSystemBroadcastPickerView, context: Context) {}
}

struct CaptureView: View {
    @State private var report: CaptureReport?
    @State private var error = ""
    @State private var exportURL: URL?
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Prueba local, sin API").font(.title2)
                    Text("Pulsa el botón, inicia la transmisión y abre otra app con texto de prueba. Detén la captura desde el indicador de iOS antes de volver aquí. Solo se conserva el último texto reconocido y sus métricas; no se guardan imágenes ni audio.")
                    BroadcastPicker().frame(width: 60, height: 60)
                    if let r = report {
                        Text("Estado: \(r.status)")
                        Text("Última muestra: \(r.updated.formatted())")
                        Text("Resolución: \(r.width) × \(r.height), orientación EXIF \(r.rotation)")
                        Text("Muestras procesadas: \(r.frames). OCR ejecutado sin error: \(r.analyzed)")
                        if let e = r.error { Text(e).foregroundStyle(.red) }
                        Text(r.text.isEmpty ? "Sin texto reconocido" : r.text).textSelection(.enabled)
                        Button("Preparar informe para compartir") { export() }
                        if let url = exportURL { ShareLink("Compartir diagnóstico JSON", item: url) }
                    } else { Text("Todavía no hay muestras.") }
                    Text(error).foregroundStyle(.red)
                    Button("Borrar diagnóstico local", role: .destructive) {
                        if let url = Storage.report { try? FileManager.default.removeItem(at: url) }
                        if let url = exportURL { try? FileManager.default.removeItem(at: url) }
                        report = nil; exportURL = nil
                    }
                    Text("Prueba visual: ALFA 12345 · BRAVO 67890 · 36° 12,5′ N · 005° 18,2′ W").font(.title3)
                }.padding()
            }.navigationTitle("Captura PER")
        }.onReceive(timer) { _ in load() }.onAppear { load() }
    }
    private func load() {
        guard Storage.directory != nil else { error = "App Group no disponible. Revisa firma y capacidades."; return }
        guard let url = Storage.report, let data = try? Data(contentsOf: url) else { return }
        do { report = try JSONDecoder().decode(CaptureReport.self, from: data); error = "" }
        catch { self.error = error.localizedDescription }
    }
    private func export() {
        guard let source = Storage.report else { return }
        let destination = FileManager.default.temporaryDirectory.appendingPathComponent("captura-diagnostico.json")
        do { try Data(contentsOf: source).write(to: destination, options: .atomic); exportURL = destination }
        catch { self.error = error.localizedDescription }
    }
}
