//
//  ContentView.swift
//  YarnStocker
//
//  Created by 岡山直也 on 2025/03/10.
//

import SwiftUI
import SwiftData


struct ContentView: View {
    init(){
    }
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) var colorScheme
    
    @Query var stockStatus: [YarnStockStatus]
    
    @AppStorage("appColorTheme") var appColorTheme = 10
    @AppStorage("titleFont") var titleFont = 0
    @AppStorage("selectedTab") var selectedTab = 0
    @AppStorage("isInitStockStatuses") var isInitStockStatuses = false
    
    @State private var selectedYarn: YarnInfo? = nil
    
    @State private var preferredColumn = NavigationSplitViewColumn.content
    @State private var visibility: NavigationSplitViewVisibility = .all
    
    @Query var stockStatuses: [YarnStockStatus]
    
    @State private var refreshID = UUID()
    
    public func FirstLaunch() {
        
        // 初期在庫ステータスを設定する
        // 最初のcloudkitの読み込み時間として、10秒後に処理を行う。
        DispatchQueue.main.asyncAfter(deadline: .now() + 10) {
            if stockStatuses.isEmpty && !isInitStockStatuses {
                let statuses = [String(localized: "KEY_NEW"),String(localized: "KEY_UNWOUND"),String(localized: "KEY_RESTORED"),String(localized: "KEY_UNAVAILABLE")]
                for i in 0..<statuses.count {
                    let newStatus = YarnStockStatus(
                        orderIndex: i,
                        name: statuses[i],
                        isDefault: i == 0
                    )
                    modelContext.insert(newStatus)
                }
            }
            isInitStockStatuses = true
        }
    }
    
    var body: some View {
        TabView(selection: $selectedTab){
            NavigationSplitView(columnVisibility: $visibility) {
                FoldersListView()
                    .tint(Color(getColorTheme(by: appColorTheme).sysName))
            } content: {
            } detail: {
                NavigationStack{
                    VStack {
                        Spacer()
                        Image("yarn")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 300)
                            .foregroundColor(Color(UIColor.secondarySystemBackground))
                        Spacer()
                        HStack {
                            Text("KEY_LET'S_CHOOSE_SOME_YARN")
                            Image(systemName: "music.quarternote.3")
                        }
                        .font(.largeTitle)
                        .fontWeight(.heavy)
                        Spacer()
                    }
                    .padding()
                }
            }
            .tag(0)
            .tint(Color(getColorTheme(by: appColorTheme).sysName))
            .tabItem {
                Label("KEY_STASH", image: "yarn")
            }
            ToolsListVIew()
                .tag(1)
                .tint(Color(getColorTheme(by: appColorTheme).sysName))
                .tabItem {
                    Label("KEY_TOOLS", systemImage: "wrench.and.screwdriver")
                }
            SettingsView()
                .tag(2)
                .tint(Color(getColorTheme(by: appColorTheme).sysName))
                .tabItem {
                    Label("KEY_SETTINGS", systemImage: "gearshape")
                }
            
        }
        .id(refreshID)
        .tint(Color(getColorTheme(by: appColorTheme).sysName))
        .onAppear{
            FirstLaunch()
            
            // フォントの反映
            applyTitleFont()
        }
        .onChange(of: appColorTheme){
            withAnimation{
                refreshID = UUID()
            }
        }
        .onChange(of: titleFont){
            applyTitleFont()
            withAnimation{
                refreshID = UUID()
            }
        }
        
    }
    public func applyTitleFont(){
        if titleFont == 0 {
            // デフォルトのフォント
            let largeTitle = UIFont.preferredFont(forTextStyle: .largeTitle)
            UINavigationBar.appearance().largeTitleTextAttributes = [
                .font: UIFont.systemFont(ofSize: largeTitle.pointSize, weight: .bold)
            ]
            let smallTitle = UIFont.preferredFont(forTextStyle: .title3)
            UINavigationBar.appearance().titleTextAttributes = [
                .font: UIFont.systemFont(ofSize: smallTitle.pointSize, weight: .semibold)
            ]
            
        } else if titleFont == 1 {
            // ゴシック体
            let largeTitle = UIFont.preferredFont(forTextStyle: .largeTitle)
            UINavigationBar.appearance().largeTitleTextAttributes = [
                .font: UIFont(name: "GenJyuuGothicX-P-Bold", size: largeTitle.pointSize-2.0)!
            ]
            let smallTitle = UIFont.preferredFont(forTextStyle: .title3)
            UINavigationBar.appearance().titleTextAttributes = [
                .font: UIFont(name: "GenJyuuGothicX-P-Bold", size: smallTitle.pointSize)!
            ]
        }
    }
}

#Preview {
    ContentView()
//         .modelContainer(previewYarn)
}
