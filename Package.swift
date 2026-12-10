// swift-tools-version:5.9
import PackageDescription

let fonts: [Resource] = [.copy("Resources/Inter-Regular.ttf"), .copy("Resources/Inter-Bold.ttf"), .copy("Resources/Inter-Italic.ttf")]

let systemLibraries: [LinkerSetting] = [.linkedFramework("Accelerate"), .linkedFramework("CoreGraphics"), .linkedFramework("CoreText"), .linkedFramework("ImageIO"), .linkedFramework("Metal"), .linkedFramework("MetalKit"), .linkedFramework("QuartzCore"), .linkedFramework("UIKit"), .linkedLibrary("c++")]

let package = Package(
    name: "NenCharts",
    platforms: [.iOS(.v15)],
    products: [
        .library(name: "NenCharts", targets: ["NenCharts"]),
        .library(name: "NenChartsTrading", targets: ["NenChartsTrading"]),
        .library(name: "NenChartsChrome", targets: ["NenChartsChrome"]),
    ],
    targets: [
        .binaryTarget(name: "NenChartBindings", url: "https://registry.nencharts.workers.dev/ios/0.1.0-rc.1/NenChartBindings.xcframework.zip", checksum: "a4ab5a8131ea4a3c5763bb3273af19bc29290e8aa0c9883a581dcf8532d45a68"),
        .binaryTarget(name: "NenChartTradingBindings", url: "https://registry.nencharts.workers.dev/ios/0.1.0-rc.1/NenChartTradingBindings.xcframework.zip", checksum: "1260646a411bd06f97aca7c30678a37b4f914b6152bbb228be42f7d53e74fd76"),
        .target(name: "nencharts_bindingsFFI"),
        .target(name: "nencharts_datafeedFFI"),
        .target(name: "nencharts_tradingFFI"),
        .target(name: "NenChartsChrome", resources: [.copy("Resources/NenIcons.json")]),
        .target(name: "NenCharts", dependencies: ["NenChartBindings", "nencharts_bindingsFFI", "nencharts_datafeedFFI", "NenChartsChrome"], resources: fonts, linkerSettings: systemLibraries),
        .target(name: "NenChartsTrading", dependencies: ["NenChartTradingBindings", "nencharts_bindingsFFI", "nencharts_datafeedFFI", "nencharts_tradingFFI", "NenChartsChrome"], resources: fonts, linkerSettings: systemLibraries),
    ]
)
