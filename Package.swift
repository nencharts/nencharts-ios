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
        .binaryTarget(name: "NenChartBindings", url: "https://registry.nencharts.com/ios/0.1.0-rc.2/NenChartBindings.xcframework.zip", checksum: "6bd80c2ea51e347b7f70f4765c6fd60bcb9e763a36a1551a375f20e846dea2ba"),
        .binaryTarget(name: "NenChartTradingBindings", url: "https://registry.nencharts.com/ios/0.1.0-rc.2/NenChartTradingBindings.xcframework.zip", checksum: "0abf83af278865cfd046cb57375b21c1858e85bd912d020c2caa789c1d3ce97d"),
        .target(name: "nencharts_bindingsFFI"),
        .target(name: "nencharts_datafeedFFI"),
        .target(name: "nencharts_tradingFFI"),
        .target(name: "NenChartsChrome", resources: [.copy("Resources/NenIcons.json")]),
        .target(name: "NenCharts", dependencies: ["NenChartBindings", "nencharts_bindingsFFI", "nencharts_datafeedFFI", "NenChartsChrome"], resources: fonts, linkerSettings: systemLibraries),
        .target(name: "NenChartsTrading", dependencies: ["NenChartTradingBindings", "nencharts_bindingsFFI", "nencharts_datafeedFFI", "nencharts_tradingFFI", "NenChartsChrome"], resources: fonts, linkerSettings: systemLibraries),
    ]
)
