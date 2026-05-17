//
//  ContentView.swift
//  CameraDewarperTest
//
//  Created by MsMacM on 2026/05/13.
//

import SwiftUI

struct ContentView: View {
    @State private var resultImage: UIImage? = nil
    @State private var isShowingScanner = false
    @State private var isProcessing = false
    
    // 画像処理クラスのインスタンス
    private let processor = ImageProcessor()

    var body: some View {
        VStack(spacing: 20) {
            Text("本の湾曲補正スキャナー")
                .font(.headline)
                .padding(.top)

            // スキャン・処理結果の表示
            ZStack {
                if let image = resultImage {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 500)
                        .cornerRadius(12)
                        .shadow(radius: 5)
                } else {
                    ContentUnavailableView("本をスキャンしてください", systemImage: "doc.text.viewfinder")
                        .frame(maxHeight: 500)
                }
                
                if isProcessing {
                    ProgressView("補正中...")
                        .padding()
                        .background(Color.secondary.colorInvert())
                        .cornerRadius(10)
                }
            }

            Spacer()

            // スキャナを起動するボタン
            Button(action: {
                isShowingScanner = true
            }) {
                HStack {
                    Image(systemName: "camera.viewfinder")
                    Text("本をスキャンする")
                }
                .font(.headline)
                .foregroundColor(.white)
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.blue)
                .cornerRadius(12)
            }
            .padding()
            .disabled(isProcessing)
        }
        .sheet(isPresented: $isShowingScanner) {//本をスキャンするボタンでTrueになる
            DocumentScannerView { scannedImage in
                if let img = scannedImage {
                    self.processImage(img)
                }
            }
            .ignoresSafeArea()
        }
    }
    
    // 画像を受け取って処理を開始する関数
    private func processImage(_ image: UIImage) {
        isProcessing = true
        processor.process(image: image) { finalImage in
            DispatchQueue.main.async {
                self.resultImage = finalImage
                self.isProcessing = false
            }
        }
    }
}

#Preview {
    ContentView()
}
