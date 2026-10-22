import SwiftUI
import UIKit
import RingdayKit

enum WidgetStylePreview {
    static func model(for style: WidgetStyle, locale: Locale = .current) -> CountdownFaceModel {
        var model = style == .bold ? CountdownFaceModel.countUpSample(locale: locale) : .placeholder(locale: locale)
        model.style = style
        model.isUnlocked = true
        return model
    }

    static func photo(for model: CountdownFaceModel) -> Image? {
        model.style == .photo ? previewPhoto : nil
    }

    static func tile(
        model: CountdownFaceModel,
        family: CountdownFaceFamily,
        photo: Image?,
        standby: Bool = false,
        cornerRadius: CGFloat = 22
    ) -> some View {
        CountdownFace(model: model, family: family, vibrant: standby, photo: photo)
            .padding(family == .inline ? 4 : 8)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background {
                if standby {
                    Color.black
                } else {
                    CountdownWidgetBackdrop(model: model, vibrant: false, photo: photo)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay {
                if model.style == .minimal && !standby {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .strokeBorder(Color.primary.opacity(0.18), lineWidth: 1)
                }
            }
            .environment(\.colorScheme, standby ? .dark : .light)
    }

    static let previewPhoto: Image = {
        let side: CGFloat = 320
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: side, height: side))
        let image = renderer.image { context in
            let cg = context.cgContext
            let sky = [
                UIColor(red: 0.36, green: 0.62, blue: 0.86, alpha: 1).cgColor,
                UIColor(red: 0.95, green: 0.72, blue: 0.46, alpha: 1).cgColor,
                UIColor(red: 0.93, green: 0.45, blue: 0.32, alpha: 1).cgColor
            ] as CFArray
            if let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: sky, locations: [0, 0.55, 1]) {
                cg.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: 0, y: side), options: [])
            }
            cg.setFillColor(UIColor(red: 1, green: 0.93, blue: 0.72, alpha: 1).cgColor)
            cg.fillEllipse(in: CGRect(x: side * 0.62, y: side * 0.14, width: side * 0.22, height: side * 0.22))
            cg.setFillColor(UIColor(red: 0.18, green: 0.28, blue: 0.42, alpha: 1).cgColor)
            cg.move(to: CGPoint(x: 0, y: side * 0.72))
            cg.addLine(to: CGPoint(x: side * 0.38, y: side * 0.48))
            cg.addLine(to: CGPoint(x: side * 0.62, y: side * 0.66))
            cg.addLine(to: CGPoint(x: side, y: side * 0.4))
            cg.addLine(to: CGPoint(x: side, y: side))
            cg.addLine(to: CGPoint(x: 0, y: side))
            cg.closePath()
            cg.fillPath()
            cg.setFillColor(UIColor(red: 0.1, green: 0.16, blue: 0.22, alpha: 1).cgColor)
            cg.fill(CGRect(x: 0, y: side * 0.78, width: side, height: side * 0.22))
        }
        return Image(uiImage: image)
    }()
}
