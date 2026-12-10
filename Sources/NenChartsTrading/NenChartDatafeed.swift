import Foundation

@objc(NenChartDatafeed)
public final class NenChartDatafeed: NSObject {
    private static let lock = NSLock()
    private static var configuration = URLSessionConfiguration.default
    private static var started = false
    private static var transport: UrlSessionTransport?
    private static var link: DatafeedLink?

    @objc public static func setConfiguration(_ configuration: URLSessionConfiguration) {
        lock.lock()
        defer { lock.unlock() }
        if !started {
            self.configuration = configuration
        }
    }

    @objc public static func startOnce() {
        lock.lock()
        defer { lock.unlock() }
        if started { return }
        started = true
        let transport = UrlSessionTransport(configuration: configuration)
        let link = startDatafeed(transport: transport)
        transport.attach(link: link)
        self.transport = transport
        self.link = link
    }
}
