import Foundation

final class UrlSessionTransport: NSObject, Transport, URLSessionWebSocketDelegate, @unchecked Sendable {
    private let lock = NSLock()
    private var link: DatafeedLink?
    private var session: URLSession!
    private var httpTasks: [UInt64: URLSessionTask] = [:]
    private var socketTasks: [UInt64: URLSessionWebSocketTask] = [:]
    private var socketIds: [Int: UInt64] = [:]

    init(configuration: URLSessionConfiguration) {
        super.init()
        session = URLSession(configuration: configuration, delegate: self, delegateQueue: nil)
    }

    func attach(link: DatafeedLink) {
        lock.lock()
        self.link = link
        lock.unlock()
    }

    private func currentLink() -> DatafeedLink? {
        lock.lock()
        defer { lock.unlock() }
        return link
    }

    func httpStart(id: UInt64, request: HttpRequest) {
        guard let url = URL(string: request.url) else {
            currentLink()?.httpFailure(id: id, message: "invalid url \(request.url)")
            return
        }
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = request.method
        urlRequest.httpBody = request.body
        for header in request.headers {
            urlRequest.addValue(header.value, forHTTPHeaderField: header.name)
        }
        let task = session.dataTask(with: urlRequest) { [weak self] data, response, error in
            self?.finishHttp(id: id, data: data, response: response, error: error)
        }
        lock.lock()
        httpTasks[id] = task
        lock.unlock()
        task.resume()
    }

    private func finishHttp(id: UInt64, data: Data?, response: URLResponse?, error: Error?) {
        lock.lock()
        let owned = httpTasks.removeValue(forKey: id) != nil
        lock.unlock()
        guard owned, let link = currentLink() else { return }
        if let error {
            link.httpFailure(id: id, message: error.localizedDescription)
            return
        }
        guard let http = response as? HTTPURLResponse else {
            link.httpFailure(id: id, message: "response is not http")
            return
        }
        let headers = http.allHeaderFields.compactMap { key, value -> Header? in
            guard let name = key as? String, let text = value as? String else { return nil }
            return Header(name: name, value: text)
        }
        link.httpReply(id: id, statusCode: UInt16(clamping: http.statusCode), headers: headers, body: data ?? Data())
    }

    func httpCancel(id: UInt64) {
        lock.lock()
        let task = httpTasks.removeValue(forKey: id)
        lock.unlock()
        task?.cancel()
    }

    func socketOpen(id: UInt64, url: String) {
        guard let target = URL(string: url) else {
            currentLink()?.socketClosed(id: id, reason: "invalid url \(url)")
            return
        }
        let task = session.webSocketTask(with: target)
        lock.lock()
        socketTasks[id] = task
        socketIds[task.taskIdentifier] = id
        lock.unlock()
        task.resume()
        receive(id: id, task: task)
    }

    private func receive(id: UInt64, task: URLSessionWebSocketTask) {
        task.receive { [weak self] result in
            guard let self else { return }
            switch result {
            case .success(let message):
                switch message {
                case .string(let text): self.currentLink()?.socketData(id: id, data: Data(text.utf8))
                case .data(let bytes): self.currentLink()?.socketData(id: id, data: bytes)
                @unknown default: break
                }
                self.receive(id: id, task: task)
            case .failure(let error):
                self.finishSocket(taskIdentifier: task.taskIdentifier, reason: error.localizedDescription)
            }
        }
    }

    private func finishSocket(taskIdentifier: Int, reason: String?) {
        lock.lock()
        guard let id = socketIds.removeValue(forKey: taskIdentifier) else {
            lock.unlock()
            return
        }
        socketTasks.removeValue(forKey: id)
        lock.unlock()
        currentLink()?.socketClosed(id: id, reason: reason)
    }

    func socketSend(id: UInt64, text: String) {
        lock.lock()
        let task = socketTasks[id]
        lock.unlock()
        task?.send(.string(text)) { [weak self] error in
            if let error, let task {
                self?.finishSocket(taskIdentifier: task.taskIdentifier, reason: error.localizedDescription)
            }
        }
    }

    func socketClose(id: UInt64) {
        lock.lock()
        let task = socketTasks.removeValue(forKey: id)
        if let task { socketIds.removeValue(forKey: task.taskIdentifier) }
        lock.unlock()
        task?.cancel(with: .normalClosure, reason: nil)
    }

    func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask, didOpenWithProtocol protocol: String?) {
        lock.lock()
        let id = socketIds[webSocketTask.taskIdentifier]
        lock.unlock()
        if let id { currentLink()?.socketOpened(id: id) }
    }

    func urlSession(_ session: URLSession, webSocketTask: URLSessionWebSocketTask, didCloseWith closeCode: URLSessionWebSocketTask.CloseCode, reason: Data?) {
        let text = reason.flatMap { String(data: $0, encoding: .utf8) } ?? "closed with code \(closeCode.rawValue)"
        finishSocket(taskIdentifier: webSocketTask.taskIdentifier, reason: text)
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        guard task is URLSessionWebSocketTask else { return }
        finishSocket(taskIdentifier: task.taskIdentifier, reason: error?.localizedDescription ?? "closed")
    }
}
