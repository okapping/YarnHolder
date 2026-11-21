//
//  YarnsEditView.swift
//  YarnStocker
//
//  Created by 岡山直也 on 2025/03/11.
//

import Foundation
import SwiftUI
import SwiftData
import Flow
import PhotosUI


struct YarnsEditView: View {
    @Environment(\.presentationMode) var presentationMode
    @Environment(\.locale) var locale
    @Query var folders: [Folder]
    
    @AppStorage("weightUnit") var weightUnit = "g"
    @AppStorage("lengthUnit") var lengthUnit = "m"

    
    @Binding var inputYarnInfo: InputYarnInfo
    @Binding var inputYarnMaterials: [InputYarnMaterial]
    @Binding var inputComplete: Bool
    @State private var buttonIsDisabled = true
    var isEntry: Bool
    var selectFolder: Folder? = nil
    
    //  フォーカス
    @FocusState var focus: Bool
    @FocusState var focusName: Bool
    
    @State private var date = Date()
//    public func sortedYarns(from yarns: [YarnInfo]) -> [YarnInfo] {// KnittingNeedlesSize
    func dispNeedleSizeIndex(from needle: KnittingNeedlesSize) -> String {
        let code = locale.language.languageCode?.identifier ?? ""
        if code == "ja" {
            return needle.dispSizeJp
        } else {
            return needle.dispSizeDefault
        }
    }
    func dispNeedleSizeIndex(from needle: CrochetHookSize) -> String {
        let code = locale.language.languageCode?.identifier ?? ""
        if code == "ja" {
            return needle.dispSizeJp
        } else {
            return needle.dispSizeDefault
        }
    }
    func dispNeedleSizeLabel(from needle: KnittingNeedlesSize) -> String {
        let code = locale.language.languageCode?.identifier ?? ""
        if code == "ja" {
            return needle.dispSizeJp
        } else {
            return "\(needle.mmSize)mm"
        }
    }
    func dispNeedleSizeLabel(from needle: CrochetHookSize) -> String {
        let code = locale.language.languageCode?.identifier ?? ""
        if code == "ja" {
            return needle.dispSizeJp
        } else {
            return "\(needle.mmSize)mm"
        }
    }
    var body: some View {
        NavigationStack {
            List {
                // **********************************************
                Section {
                    TextField("KEY_YARN_NAME", text: $inputYarnInfo.name)
                        .font(.title)
                        .padding(4)
                        .focused(self.$focusName)
                }
                // **********************************************
                Section (
                    header:
                        HStack {
                            ListTitleView(title: "KEY_FIBER_TYPE")
                            Spacer()
                            Button{
                                let newMaterial: InputYarnMaterial = .init()
                                withAnimation {
                                    inputYarnMaterials.append(newMaterial)
                                }
                            } label: {
                                Label("KEY_ADD", systemImage: "plus")
                                    .fontWeight(.bold)
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)
                            .buttonBorderShape(.capsule)
                        }
                ) {
                    ForEach($inputYarnMaterials) { $yarnMaterial in
                        HStack {
                            Picker("", selection: $yarnMaterial.materialId) {
                                ForEach(Materials, id: \.id) { material in
                                    let name = LocalizedStringKey(material.name)
                                    Text(name).tag(material.id as Int)
                                }
                            }
                            Spacer()
                            Divider()
                            Spacer()
                            HStack {
                                TextField("100", value: $yarnMaterial.percentage, format: .number)
                                    .frame(width : 80.0)
                                    .padding(5)
                                    .background(Color(UIColor.tertiarySystemFill))
                                    .cornerRadius(8)
                                    .keyboardType(.decimalPad)
                                    .multilineTextAlignment(.trailing)
                                    .focused(self.$focus)
                                Text("％")
                            }
                        }
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button(role: .destructive) {
                                if let removeIndex = inputYarnMaterials.firstIndex(of: yarnMaterial) {
                                    inputYarnMaterials.remove(at: removeIndex)
                                }
                            } label: {
                                Label("KEY_DELETE", systemImage: "trash.fill")
                            }
                            .tint(.red)
                        }
                    }
                }
                // **********************************************
                // 洗濯表示
                Section (
                    header:
                        ListTitleView(title: "KEY_CARE_LABEL")
                ){
                    NavigationLink{
                        LaundrySymbolsSelectView(selectSymbols: $inputYarnInfo.laundrySymbols)
                    } label: {
                        HFlow(spacing: 8) {
                            ForEach(inputYarnInfo.laundrySymbols, id: \.self) { symId in
                                if let symbol = getLaundrySymbol(by: symId){
                                    Image(symbol.name)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 40, height: 40)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                    }
                }
                // **********************************************
                // 基本情報
                Section(
//                    header: ListTitleView(title: "基本情報")
                ) {
                    // 標準ゲージ
                    HStack {
                        Text("KEY_STANDARD_GAUGE")
                        Spacer()
                        TextField("00", value: $inputYarnInfo.standardGaugeStitches, format: .number)
                            .frame(width : 40.0)
                            .padding(5)
                            .background(Color(UIColor.tertiarySystemFill))
                            .cornerRadius(8)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .focused(self.$focus)
                        Text("KEY_STITCHES")
                        TextField("00", value: $inputYarnInfo.standardGaugeRows, format: .number)
                            .frame(width : 40.0)
                            .padding(5)
                            .background(Color(UIColor.tertiarySystemFill))
                            .cornerRadius(8)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .focused(self.$focus)
                        Text("KEY_ROWS")
                    }
                    // 使用棒針
                    NavigationLink {
                        List{
                            Section(
                                footer:
                                    VStack(alignment: .leading){
                                        Text("KEY_REFERENCE_CIRCULAR_NEEDLE_SIZE")
                                        Grid {
                                            GridRow {
                                                Text("mm").fontWeight(.bold)
                                                Text("US").fontWeight(.bold)
                                                Text("UK").fontWeight(.bold)
                                                Text("JP").fontWeight(.bold)
                                            }
                                            ForEach(KnittingNeedlesSizes, id: \.id) { needle in
                                                GridRow {
                                                    Text("\(needle.mmSize)mm")
                                                    Text(needle.usSize != "" ? needle.usSize : "-")
                                                    Text(needle.ukSize != "" ? needle.ukSize : "-")
                                                    Text(needle.jpSize != "" ? needle.jpSize : "-")
                                                }
                                                Divider()
                                            }
                                        }
                                    }
                                    
                            ){
                                Picker("KEY_MIN_SIZE", selection: $inputYarnInfo.useKnittingNeedlesFrom) {
                                    ForEach(KnittingNeedlesSizes, id: \.id) { needle in
                                        Text(dispNeedleSizeIndex(from: needle)).tag(needle.id as Int?)
                                    }
                                }
                                Picker("KEY_MAX_SIZE", selection: $inputYarnInfo.useKnittingNeedlesTo) {
                                    ForEach(KnittingNeedlesSizes, id: \.id) { needle in
                                        Text(dispNeedleSizeIndex(from: needle)).tag(needle.id as Int?)
                                    }
                                }
                            }
                        }
                        .navigationTitle("KEY_USE_CIRCULAR_NEEDLE")
                    } label: {
                        HStack {
                            Text("KEY_USE_CIRCULAR_NEEDLE")
                            Spacer()
                            HStack {
                                if let from = inputYarnInfo.useKnittingNeedlesFrom{
                                    let needle = getKnittingNeedlesSize(by: from)
                                    Text(dispNeedleSizeLabel(from: needle))
                                        .foregroundColor(.accentColor)
                                }
                                if inputYarnInfo.useKnittingNeedlesFrom != nil || inputYarnInfo.useKnittingNeedlesTo != nil{
                                    Image(systemName: "alternatingcurrent")
                                }
                                if let from = inputYarnInfo.useKnittingNeedlesTo{
                                    let needle = getKnittingNeedlesSize(by: from)
                                    Text(dispNeedleSizeLabel(from: needle))
                                        .foregroundColor(.accentColor)
                                }
                            }
                        }
                    }
                    // 使用かぎ針
                    NavigationLink {
                        List {
                            Section(
                                footer:
                                    VStack(alignment: .leading){
                                        Text("KEY_REFERENCE_HOOK_SIZE")
                                        Grid {
                                            GridRow {
                                                Text("mm").fontWeight(.bold)
                                                Text("US").fontWeight(.bold)
                                                Text("UK").fontWeight(.bold)
                                                Text("JP").fontWeight(.bold)
                                            }
                                            ForEach(CrochetHookSizes, id: \.id) { needle in
                                                GridRow {
                                                    Text("\(needle.mmSize)mm")
                                                    Text(needle.usSize != "" ? needle.usSize : "-")
                                                    Text(needle.ukSize != "" ? needle.ukSize : "-")
                                                    Text(needle.jpSize != "" ? needle.jpSize : "-")
                                                }
                                                Divider()
                                            }
                                        }
                                    }
                                
                            ){
                                Picker("KEY_MIN_SIZE", selection: $inputYarnInfo.useCrochetHookFrom) {
                                    ForEach(CrochetHookSizes/*.filter { !$0.number.isEmpty }*/, id: \.id) { needle in
                                        Text(dispNeedleSizeIndex(from: needle)).tag(needle.id as Int?)
                                    }
                                }
                                Picker("KEY_MAX_SIZE", selection: $inputYarnInfo.useCrochetHookTo) {
                                    ForEach(CrochetHookSizes/*.filter { !$0.number.isEmpty }*/, id: \.id) { needle in
                                        Text(dispNeedleSizeIndex(from: needle)).tag(needle.id as Int?)
                                    }
                                }
                            }
                        }
                        .navigationTitle("KEY_USE_HOOK")
                    } label: {
                        HStack {
                            Text("KEY_USE_HOOK")
                            Spacer()
                            HStack {
                                if let from = inputYarnInfo.useCrochetHookFrom{
                                    let needle = getCrochetHookSize(by: from)
                                    Text(dispNeedleSizeLabel(from: needle))
                                        .foregroundColor(.accentColor)
                                }
                                if inputYarnInfo.useCrochetHookFrom != nil || inputYarnInfo.useCrochetHookTo != nil {
                                    Image(systemName: "alternatingcurrent")
                                }
                                if let from = inputYarnInfo.useCrochetHookTo{
                                    let needle = getCrochetHookSize(by: from)
                                    Text(dispNeedleSizeLabel(from: needle))
                                        .foregroundColor(.accentColor)
                                }
                            }
                        }
                    }
                    // 重量
                    HStack {
                        Text("KEY_WEIGHT")
                        Spacer()
                        TextField("000", value: $inputYarnInfo.weight, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .focused(self.$focus)
                        Text(weightUnit)
                    }
                    // 長さ
                    HStack {
                        Text("KEY_LENGTH")
                        Spacer()
                        TextField("000", value: $inputYarnInfo.length, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .focused(self.$focus)
                        Text(lengthUnit)
                    }
                }
                Section {
                    Picker("KEY_FOLDER", selection: $inputYarnInfo.folder){
                        Text("KEY_UNSELECTED").tag(nil as Folder?)
                        ForEach(folders.sorted(by: { $0.orderIndex < $1.orderIndex })) {folder in
                            Text(folder.name).tag(folder)
                        }
                    }
                }
                Section {
                    TextField("KEY_MEMO",
                              text: $inputYarnInfo.memo,
                              axis: .vertical
                    )
                    .focused(self.$focus)
                }
            }
            .navigationTitle(isEntry ? "KEY_ADD_YARN" : "KEY_EDIT_YARN_INFO")
            .toolbarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        presentationMode.wrappedValue.dismiss()
                    } label: {
                        Text("KEY_CANCEL")
                            .foregroundColor(.red) // キャンセルボタンの色
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        inputComplete = true
                        presentationMode.wrappedValue.dismiss()
                    } label: {
                        Text("KEY_COMPLETE")
                            .foregroundColor(buttonIsDisabled ? .secondary : .blue) // ボタンの色を変更
                    }
                    .disabled(buttonIsDisabled)
                }
                ToolbarItemGroup(placement: .keyboard){
                    Spacer()
                    Button{
                        focus = false
                        focusName = false
                    }label: {
                        Text("KEY_DONE")
                    }
                }
                
            }
            .onChange(of: inputYarnInfo.name) { _, _ in
                checkButtonIsDisabled()
            }
        }
        .onAppear{
            checkButtonIsDisabled()
            if isEntry {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    self.focusName = true
                }
            }
        }
    }
    private func checkButtonIsDisabled() {
        buttonIsDisabled = inputYarnInfo.name.isEmpty
    }
}

#Preview {
    @Previewable @State var inputYarnInfo: InputYarnInfo = .init()
    @Previewable @State var inputYarnMaterials: [InputYarnMaterial] = [.init()]
    @Previewable @State var inputComplete = false
    @Previewable @State var isEntry = true
    @Previewable @State var selectFolder: Folder? = Folder(orderIndex: 0, name: "テストフォルダ", colorName: selectColors.randomElement()! )

    NavigationStack {
        YarnsEditView(
            inputYarnInfo: $inputYarnInfo,
            inputYarnMaterials: $inputYarnMaterials,
            //        inputYarnStocks: .constant([InputYarnStock()]),
            inputComplete: $inputComplete,
            isEntry: isEntry,
            selectFolder: selectFolder
        )
    }
}
