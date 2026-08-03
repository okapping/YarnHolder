//
//  YarnsListDetailView.swift
//  YarnStocker
//
//  Created by 岡山直也 on 2025/08/11.
//


import SwiftUI
import Flow

struct YarnsListDetailView: View {
    @AppStorage("yarnsListDisplayMode") var yarnsListDisplayMode = 0
    var yarn: YarnInfo
    var folder: Folder?
    
    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                VStack(alignment: .leading) {
                    // ******************************************************************
                    // 毛糸名とpinのマーク
                    HStack {
                        Text(yarn.name)
//                            .font(.title3)
                            .fontWeight(.bold)
                        if yarn.pinFlg {
                            Image(systemName: "pin.fill")
                                .font(.caption)
                                .foregroundStyle(.cAmber)
                        }
                        if yarn.archiveFlg {
                            Image(systemName: "archivebox.fill")
                                .font(.caption)
                                .foregroundStyle(.cGreen)
                        }
                    }
                    // ******************************************************************:
                    // タグ
                    if yarnsListDisplayMode == 1 {
                        if let unwrappedTags = yarn.tags {
                            if !unwrappedTags.isEmpty {
                                HFlow {
                                    ForEach(unwrappedTags) { tag in
                                        HStack {
                                            Text("\(Image(systemName: "number"))\(tag.name)")
                                                .font(.caption2)
                                                .fontWeight(.bold)
                                                .foregroundColor(tag.color.color.isLight ? .black : .white)
                                        }
                                        .padding(3)
                                        .background(tag.color.color)
                                        .cornerRadius(30)
                                    }
                                }
                                .padding(EdgeInsets())
                            }
                        }
                    }
                    // ******************************************************************
                    // フォルダ
                    if yarnsListDisplayMode == 1 {
                        if let _ = folder {
                        } else {
                            if let yarnFolder = yarn.folder {
                                HStack {
                                    Image(systemName: "folder")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                        .fontWeight(.bold)
                                    Text("\(yarnFolder.name)")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                        .fontWeight(.bold)
                                    
                                }
                            } else {
                                HStack {
                                    Image(systemName: "questionmark.folder")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                        .fontWeight(.bold)
                                    Text("KEY_NONE_FOLDER")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                        .fontWeight(.bold)
                                }
                            }
                        }
                    }
                }
                Spacer()
                // ******************************************************************
                // 画像
                if let image = yarn.images.first {
                    if let uiImage = UIImage(data: image) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 48, height: 48)
                            .clipped()
                            .clipShape(RoundedRectangle(cornerRadius: 10)) // 角を丸くした四角形
                    }
                }
            }
            .padding(.vertical, 2)
            // ******************************************************************
            // 在庫の丸
            if yarnsListDisplayMode == 1 {
                if let wrappedStocks = yarn.stocks{
                    HFlow(spacing: 4){
                        if !wrappedStocks.isEmpty {
                            ForEach(Array(wrappedStocks.sorted(by: { $0.orderIndex < $1.orderIndex }).enumerated()), id: \.element.id) { index, stock in
                                HStack{
                                    Text(String(format: "%.1f", stock.totalCount))
                                        .font(.system(.callout, design: .rounded))
                                        .fontWeight(.bold)
                                        .foregroundColor(stock.sampleColor.color.isLight ? .black : .white)
                                }
                                .frame(minWidth: 25, minHeight: 30)
                                .background(stock.sampleColor.color)
                                .cornerRadius(5)
                            }
                            Spacer()
                            Text(String(format: "%.1f", yarn.stocksCountPer))
                                .foregroundStyle(.secondary)
                                .padding(.horizontal, 4)
                        } else {
                            HStack{}
                                .frame(width: 25, height: 30)
                        }
                    }
                    .padding(4)
                    .frame(maxWidth: .infinity)
                    .background(.primary.opacity(0.1))
                    .cornerRadius(5)
                }
            }
            // ******************************************************************
        }
        .swipeActions(edge: .trailing) {
            Button() {
                withAnimation {
                    yarn.archiveFlg.toggle()
                }
            } label: {
                Image(systemName: "archivebox.fill")
            }
            .tint(.green)
        }
        .swipeActions(edge: .leading) {
            Button() {
                withAnimation {
                    yarn.pinFlg.toggle()
                }
            } label: {
                Image(systemName: "pin.fill")
            }
            .tint(.orange)
        }

    }
}
