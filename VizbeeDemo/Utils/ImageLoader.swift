import SwiftUI
import Combine
import UIKit

class ImageLoader: ObservableObject {
    @Published var image: UIImage?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private var cancellable: AnyCancellable?
    private static let imageCache = NSCache<NSString, UIImage>()
    
    func load(from urlString: String?) {
        guard let urlString = urlString, let url = URL(string: urlString) else {
            self.errorMessage = "Invalid URL"
            return
        }
        
        if let cachedImage = Self.imageCache.object(forKey: urlString as NSString) {
            self.image = cachedImage
            return
        }
        
        cancellable?.cancel()
        
        isLoading = true
        errorMessage = nil
        
        cancellable = URLSession.shared.dataTaskPublisher(for: url)
            .map { UIImage(data: $0.data) }
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let error) = completion {
                        self?.errorMessage = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] downloadedImage in
                    guard let self = self, let downloadedImage = downloadedImage else {
                        self?.errorMessage = "Failed to create image"
                        return
                    }
                    self.image = downloadedImage
                    Self.imageCache.setObject(downloadedImage, forKey: urlString as NSString)
                }
            )
    }
    
    func cancelLoading() {
        cancellable?.cancel()
    }
}

struct CustomAsyncImage: View {
    @ObservedObject private var loader = ImageLoader()
    let url: URL?
    let defaultImage: Image
    
    init(urlString: String?, defaultImage: Image = Image(Constants.Images.defaultPoster)) {
        guard let urlString = urlString, let url = URL(string: urlString) else {
            self.url = nil
            self.defaultImage = defaultImage
            return
        }
        self.url = url
        self.defaultImage = defaultImage
        loader.load(from: url.absoluteString)
    }
    
    var body: some View {
        content
    }
    
    private var content: some View {
        Group {
            if let image = loader.image {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            } else if loader.isLoading {
                ActivityIndicator()
            } else if loader.errorMessage != nil {
                defaultImage
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            } else {
                defaultImage
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            }
        }
    }
}

struct ActivityIndicator: UIViewRepresentable {
    func makeUIView(context: Context) -> UIActivityIndicatorView {
        let indicator = UIActivityIndicatorView(style: .medium)
        indicator.startAnimating()
        return indicator
    }
    
    func updateUIView(_ uiView: UIActivityIndicatorView, context: Context) {}
}

/// Counts main-thread frame hitches for the performance tests: a hitch is a display refresh the main thread missed
/// (gap between CADisplayLink callbacks above 1.5 refresh intervals). The UI test reads the counters from the
/// "perfFrames" label. The scroll counters cover only frames while a scroll view is dragged or decelerating (the main
/// run loop in tracking mode), the same scope as Apple's hitch time ratio. The UI test reads them from the
/// "perfFrames" label. PERF_STALL_MS (launch environment) blocks the main thread every 3 s, as a positive control.
final class PerfFrameMonitor: NSObject {
    static let shared = PerfFrameMonitor()
    private var link: CADisplayLink?
    private var last: CFTimeInterval = 0
    private var frames = 0
    private var hitches = 0
    private var missed = 0
    private var maxGap: CFTimeInterval = 0
    private var scrollTime: CFTimeInterval = 0
    private var scrollFrames = 0
    private var scrollHitches = 0
    private var scrollHitchTime: CFTimeInterval = 0
    private var hitchLog: [String] = []

    var summary: String {
        "frames=\(frames) hitches=\(hitches) missed=\(missed) maxGapMs=\(Int(maxGap * 1000)) scrollMs=\(Int(scrollTime * 1000)) scrollFrames=\(scrollFrames) scrollHitches=\(scrollHitches) scrollHitchMs=\(Int(scrollHitchTime * 1000)) log=\(hitchLog.suffix(300).joined(separator: ";"))"
    }

    func start() {
        link = CADisplayLink(target: self, selector: #selector(tick(_:)))
        link?.add(to: .main, forMode: .common)
        if let stall = Double(ProcessInfo.processInfo.environment["PERF_STALL_MS"] ?? ""), stall > 0 {
            let timer = Timer(timeInterval: 3, repeats: true) { _ in usleep(useconds_t(stall * 1000)) }
            RunLoop.main.add(timer, forMode: .common)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { self.attachLabel() }
    }

    @objc private func tick(_ link: CADisplayLink) {
        let interval = link.targetTimestamp - link.timestamp
        if last > 0 && interval > 0 {
            let gap = link.timestamp - last
            if gap > interval * 1.5 {
                let tracking = RunLoop.current.currentMode == .tracking
                hitchLog.append(String(format: "%.3f:%.0f:%d", Date().timeIntervalSince1970, gap * 1000, tracking ? 1 : 0))
                hitches += 1
                missed += Int((gap / interval).rounded()) - 1
            }
            maxGap = max(maxGap, gap)
            if RunLoop.current.currentMode == .tracking {
                scrollTime += gap
                scrollFrames += 1
                if gap > interval * 1.5 {
                    scrollHitches += 1
                    scrollHitchTime += gap - interval
                }
            }
        }
        last = link.timestamp
        frames += 1
    }

    private func attachLabel() {
        let window = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.windows.first { $0.isKeyWindow } }.first
        guard let window = window else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) { self.attachLabel() }
            return
        }
        let label = PerfFrameLabel(frame: CGRect(x: 0, y: 0, width: 1, height: 1))
        label.alpha = 0.02
        label.isAccessibilityElement = true
        label.accessibilityIdentifier = "perfFrames"
        window.addSubview(label)
    }
}

final class PerfFrameLabel: UILabel {
    override var accessibilityValue: String? {
        get { PerfFrameMonitor.shared.summary }
        set {}
    }
}
