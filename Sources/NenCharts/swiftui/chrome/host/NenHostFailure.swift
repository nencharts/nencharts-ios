import Foundation

func describeHostFailure(_ error: Error) -> String {
    switch error {
    case let ChartError.Failed(reason): return reason
    case let ChartError.Rejected(reason, _): return reason
    default: return (error as? LocalizedError)?.errorDescription ?? String(describing: error)
    }
}
