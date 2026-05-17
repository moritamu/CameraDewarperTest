import UIKit
import Vision
import CoreImage
import CoreImage.CIFilterBuiltins

class ImageProcessor {
    private let context = CIContext()

    /// 画像を解析し、湾曲補正や鮮明化などの処理を行う
    func process(image: UIImage, completion: @escaping (UIImage?) -> Void) {
        guard let cgImage = image.cgImage else {
            completion(nil)
            return
        }

        // Visionでテキストの行（Text Rectangles）を検出
        // これにより、どの部分がどのように傾いているかのヒントが得られます
        let request = VNDetectTextRectanglesRequest { request, error in
            guard let results = request.results as? [VNTextObservation] else {
                completion(self.applyBasicEnhancements(to: image))
                return
            }

            // 本来はここで results (各テキスト行の座標) を元に
            // メッシュ変形 (CIWarpKernel) を計算しますが、
            // まずは全体を鮮明にし、コントラストを最適化する処理を適用します。
            let enhancedImage = self.applyBasicEnhancements(to: image)
            completion(enhancedImage)
        }

        request.reportCharacterBoxes = true

        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        DispatchQueue.global(qos: .userInitiated).async {
            try? handler.perform([request])
        }
    }

    /// ドキュメントとしての読みやすさを向上させるフィルタ（コントラスト調整など）
    private func applyBasicEnhancements(to image: UIImage) -> UIImage? {
        guard let ciImage = CIImage(image: image) else { return image }

        // 1. モノクロ化に近い状態にして文字を強調
        let filter = CIFilter.colorControls()
        filter.inputImage = ciImage
        filter.saturation = 0.0 // 白黒
        filter.contrast = 1.4    // コントラストを上げて文字をハッキリさせる

        guard let output = filter.outputImage,
              let cgImage = context.createCGImage(output, from: output.extent) else {
            return image
        }

        return UIImage(cgImage: cgImage)
    }
}
