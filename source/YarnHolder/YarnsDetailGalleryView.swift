//
//  YarnsDetailGalleryView.swift
//  YarnHolder
//
//  Created by 岡山直也 on 2026/02/26.
//


import SwiftUI
import Flow
import PhotosUI
import ImageIO
import Zoomable

@Observable class CameraPhotoPickerModel {
    // 写真関連
    // 最初のきっかけ
    var showPhotoSheet: Bool = false
    var showCameraSheet: Bool = false
    
    // PhotoPickerで選択した画像
    var selectedPhoto: PhotosPickerItem? = nil
    // カメラから取得、もしくはPhotoPickerで取得したPhotosPickerItemを
    // UIImageに変換したものを格納する
    var getUImage: UIImage? = nil
    //アルバムorカメラから画像が取得されれば、トリミングへ
    var showImageCropper: Bool = false
}
@Observable class ImagePreviewModel {
    var image: Data?
    var showSheet: Bool = false
    var sourceId: String = ""
}

struct ResizedImage: View {
    var data: Data
    
    var body: some View {
        if let uIImage = UIImage(data: data) {
            //        if let downSampledImage = resizeImage(data) {
            Image(uiImage: uIImage)
                .resizable()
                .scaledToFill()
        }
    }
    
}

struct ImageData: Identifiable {
    let id = UUID() // 一意のID
    let data: Data // 画像データ
}

struct YarnsDetailGalleryView: View {
    @Environment(\.modelContext) private var modelContext
    //    var yarn: YarnInfo
    @Environment(YarnInfo.self) var yarn
    
    let columns = [
        GridItem(.adaptive(minimum: 100))
    ]
    
    @State private var ipModel:ImagePreviewModel = .init()

    @Namespace private var namespace
    
    @State private var cppModel: CameraPhotoPickerModel = .init()
    
    @State private var infoImageDatas: [ImageData] = []
    @State private var stocksImageDatas: [[ImageData]] = []
    
    init(){
    }
    var body: some View {
        ScrollView{
            LazyVGrid(columns: columns, alignment: .leading, spacing: 10) {
                ForEach(Array(infoImageDatas.enumerated()), id: \.element.id) { i, image in
                    //                    ForEach(Array(yarn.images.enumerated()), id: \.element.hashValue) { i, image in
                    RoundedRectangle(cornerRadius: 10)
                        .aspectRatio(1, contentMode: .fit)
                        .overlay(
                            ResizedImage(data: image.data)
                        )
                        .clipShape(.rect(cornerRadius: 10))
                        .matchedGeometryEffect(id: "\(image.id)", in: namespace)
                        .matchedTransitionSource(id: "\(image.id)", in: namespace)
                        .contextMenu{
                            Button(role: .destructive){
                                withAnimation{
                                    infoImageDatas.remove(at: i)
                                    yarn.images.remove(at: i)
                                    try? modelContext.save()
                                }
                            } label: {
                                Label("KEY_DELETE", systemImage: "trash.fill")
                            }
                        }
                        .onTapGesture {
                            ipModel.sourceId = "\(image.id)"
                            ipModel.image = image.data
                            ipModel.showSheet = true
                        }
                }
                //
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.gray.opacity(0.25))
                    .aspectRatio(1, contentMode: .fit)
                    .overlay(
                        Menu {
                            // カメラ表示
                            Button{
                                cppModel.showCameraSheet = true
                            }label:{
                                Label("KEY_CAMERA", systemImage: "camera")
                            }
                            // アルバム表示
                            Button{
                                cppModel.showPhotoSheet = true
                            }label:{
                                Label("KEY_ALBUM", systemImage: "photo.on.rectangle.angled")
                            }
                        } label: {
                            Image(systemName: "plus")
                                .font(Font.largeTitle.bold())
                                .foregroundStyle(.secondary)
                        }
                            .buttonStyle(.plain)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    )
            }
            .padding()
            // 次の行
            if let wrappedStocks = yarn.stocks{
                ForEach(Array(wrappedStocks.sorted(by: { $0.orderIndex < $1.orderIndex }).enumerated()), id: \.element) {i, stock in
                    if !stock.images.isEmpty {
                        HStack(alignment: .lastTextBaseline){
                            RoundedRectangle(cornerRadius: 10)
                                .fill(stock.sampleColor.color)
                                .frame(width: 30, height:30)
                            VStack(alignment: .leading) {
                                Text("KEY_COLOR_CODE")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text(stock.colorCode)
                            }
                            Text(" / ")
                            VStack(alignment: .leading) {
                                Text("KEY_LOT_NUMBER")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text(stock.lotNumber)
                            }
                        }
                        LazyVGrid(columns: columns, alignment: .leading, spacing: 10) {
                            if stocksImageDatas.indices.contains(i) {
                                ForEach(Array(stocksImageDatas[i].enumerated()), id: \.element.id) { j, image in
                                    //                                ForEach(Array(stock.images.enumerated()), id: \.element) { j, image in
                                    RoundedRectangle(cornerRadius: 10)
                                        .aspectRatio(1, contentMode: .fit)
                                        .overlay(
                                            ResizedImage(data: image.data)
                                        )
                                        .clipShape(.rect(cornerRadius: 10))
                                        .matchedGeometryEffect(id: "\(image.id)", in: namespace)
                                        .matchedTransitionSource(id: "\(image.id)", in: namespace)
                                    // 2026/03/26 削除機能は保留（めんどい）
                                    //                                    .contextMenu{
                                    //                                        Button(role: .destructive){
                                    //                                            withAnimation{
                                    //                                                stocksImageDatas[i].remove(at: j)
                                    //                                                yarn.stocks[i].images.remove(at: j)
                                    //                                                try? modelContext.save()
                                    //                                            }
                                    //                                        } label: {
                                    //                                            Label("KEY_DELETE", systemImage: "trash.fill")
                                    //                                        }
                                    //                                    }
                                        .onTapGesture {
                                            ipModel.sourceId = "\(image.id)"
                                            ipModel.image = image.data
                                            ipModel.showSheet = true
                                        }
                                }
                                
                            }
                        }
                        .padding()
                    }
                }
            }
        }
        .onAppear{
            infoImageDatas = yarn.images.map { ImageData(data: $0) }
            stocksImageDatas = yarn.stocks?.sorted(by: { $0.orderIndex < $1.orderIndex }).map { stock in
                stock.images.map { ImageData(data: $0) }
            } ?? []
            
            print("stocksImageDatas = {\(stocksImageDatas)}")
        }
        .photosPicker (
            isPresented: $cppModel.showPhotoSheet,
            //            selection: $getUImage,
            selection: $cppModel.selectedPhoto,
            //                        maxSelectionCount: 5,
            //                        selectionBehavior: .ordered,
            matching: .images,
            photoLibrary: .shared()
        )
        .onChange(of: cppModel.selectedPhoto){
            Task {
                guard let data = try await cppModel.selectedPhoto?.loadTransferable(type: Data.self) else { return }
                guard let uiImage = UIImage(data:data) else {return}
                cppModel.selectedPhoto = nil
                cppModel.getUImage = uiImage
            }
        }
        
        //写真を撮る時に表示
        .fullScreenCover(isPresented:$cppModel.showCameraSheet){
            CameraView(image: $cppModel.getUImage).ignoresSafeArea()
        }
        //画像を得た時
        .onChange(of:cppModel.getUImage){
            // トリミングへ
            //            cppModel.showImageCropper = true
            // トリミングせずに保存
            if let uiImage = cppModel.getUImage, let imageData = uiImage.jpegData(compressionQuality: 0.3) {
                withAnimation{
                    yarn.images.append(imageData)
                    try? modelContext.save()
                    infoImageDatas.append(ImageData(data: imageData))
                }
            }
        }
        //得た画像を編集する時に表示
        //        .sheet(isPresented: $cppModel.showImageCropper) {
        //            ImageCropper(image: self.$cppModel.getUImage, visible: self.$cppModel.showImageCropper, done: cppModel.imageCropped)
        //        }
        .fullScreenCover(isPresented:$ipModel.showSheet){
            ImagePreviewView(imageData: $ipModel.image, sourceId: $ipModel.sourceId, namespace: namespace)
        }
    }
}

//#Preview {
//    ContentView()
//        .modelContainer(previewYarn)
//}
//struct ContextMenuSmp: View {
//    @State private var toggle = true
//    @State private var showSheet = false
//
//    var body: some View {
//
//        Image(toggle ? "test.stock" : "test.swatch")
//            .resizable()
//            .scaledToFill()
//            .frame(width: 200, height: 200)
//            .contextMenu {
//                // ボタンでトグルの状態を変更する
//                Button {
//                    toggle.toggle()
//                } label: {
//                    Label("画像切り替え", systemImage: "rectangle.2.swap")
//                }
////            } preview: {
//                // toggleの状態によって画像を切り替える
////                Image(toggle ? "test.stock" : "test.swatch")
//            }
//            .onTapGesture {
//                showSheet.toggle()
//            }
////        Menu {
////            Button {
////                withAnimation{
////                    toggle.toggle()
////                }
////            } label: {
////                Label("画像切り替え", systemImage: "rectangle.2.swap")
////            }
////        } label: {
////            Image(toggle ? "test.stock" : "test.swatch")
////                .resizable()
////                .scaledToFill()
////                .frame(width: 200, height: 200)
////        } primaryAction: {
////            withAnimation{
////                showSheet.toggle()
////            }
////        }
//        .fullScreenCover(isPresented:$showSheet){
//            Image(toggle ? "test.stock" : "test.swatch")
//            Button {
//                showSheet.toggle()
//            } label: {
//                Label("とじる", systemImage: "rectangle.2.swap")
//            }
//        }
//    }
//}
//#Preview {
//    ContextMenuSmp()
//}
