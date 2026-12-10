import CoreText
import Foundation
import UIKit

/// Reads the font files a chart draws with.
public enum NenChartFonts {
    private static let systemFamily = "system"
    private static let probeSize = 12.0
    private static let fallbackResource = "Inter-Regular"
    private static let faceResources = ["bold": "Inter-Bold", "italic": "Inter-Italic"]
    private static let fallbackExtension = "ttf"

    /// The bytes of the font file for `family`. `"system"` is the system font, any other name is a family or PostScript name installed on the device. A nil or unknown name gives the bundled Inter Regular. The result is empty only when that bundled file is missing.
    public static func bytes(family: String?) -> Data {
        if let family, let data = fileData(of: family) {
            return data
        }
        guard let url = Bundle.module.url(forResource: fallbackResource, withExtension: fallbackExtension),
            let data = try? Data(contentsOf: url)
        else {
            return Data()
        }
        return data
    }

    /// The bundled Inter faces, by face name, that go with the bundled regular. Empty when `family` names an installed font, which has no bundled faces.
    public static func bundledFaces(family: String?) -> [String: Data] {
        if let family, fileData(of: family) != nil {
            return [:]
        }
        return faceResources.compactMapValues { resource in
            Bundle.module.url(forResource: resource, withExtension: fallbackExtension)
                .flatMap { try? Data(contentsOf: $0) }
        }
    }

    private static func fileData(of family: String) -> Data? {
        guard let face = resolveFace(family),
            let url = CTFontCopyAttribute(face, kCTFontURLAttribute) as? URL
        else {
            return nil
        }
        return try? Data(contentsOf: url)
    }

    private static func resolveFace(_ family: String) -> CTFont? {
        if family == systemFamily {
            return CTFontCreateUIFontForLanguage(.system, UIFont.labelFontSize, nil)
        }
        let face = CTFontCreateWithName(family as CFString, probeSize, nil)
        let names = [CTFontCopyFamilyName(face) as String, CTFontCopyPostScriptName(face) as String]
        let isMatch = names.contains { $0.caseInsensitiveCompare(family) == .orderedSame }
        return isMatch ? face : nil
    }
}
