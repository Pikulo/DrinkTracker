import SwiftUI
import SwiftData

struct EditRecordView: View {
    @Environment(\.dismiss) private var dismiss
    let record: DrinkRecord
    let onSave: () -> Void
    
    @State private var selectedType: DrinkType
    @State private var amountText: String
    @State private var showError = false
    @State private var errorMessage = ""
    
    init(record: DrinkRecord, onSave: @escaping () -> Void) {
        self.record = record
        self.onSave = onSave
        _selectedType = State(initialValue: record.drinkType)
        _amountText = State(initialValue: String(Int(record.amount)))
    }
    
    private var amount: Double? {
        Double(amountText)
    }
    
    private var isValid: Bool {
        guard let val = amount else { return false }
        return val >= 50 && val <= 2000
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Drink Type Selector
                    VStack(alignment: .leading, spacing: 12) {
                        Text("饮品类型")
                            .font(.headline)
                        
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
                            ForEach(DrinkType.allCases) { type in
                                Button(action: {
                                    selectedType = type
                                }) {
                                    HStack(spacing: 6) {
                                        Text(type.icon)
                                            .font(.title3)
                                        Text(type.displayName)
                                            .font(.caption)
                                            .fontWeight(.medium)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(selectedType == type ? type.color.opacity(0.2) : Color.gray.opacity(0.05))
                                    .cornerRadius(10)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 10)
                                            .stroke(selectedType == type ? type.color : Color.clear, lineWidth: 1.5)
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    
                    // Amount Input
                    VStack(alignment: .leading, spacing: 12) {
                        Text("饮水量 (ml)")
                            .font(.headline)
                        
                        TextField("输入饮水量", text: $amountText)
                            .keyboardType(.numberPad)
                            .textFieldStyle(.roundedBorder)
                            .font(.title3)
                        
                        // Preset volumes
                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 5), spacing: 8) {
                            ForEach(PresetVolume.presets) { preset in
                                Button(action: {
                                    amountText = String(preset.value)
                                }) {
                                    Text(preset.label)
                                        .font(.caption)
                                        .fontWeight(.medium)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 8)
                                        .background(amountText == String(preset.value) ? Color.blue.opacity(0.2) : Color.gray.opacity(0.05))
                                        .cornerRadius(8)
                                        .foregroundColor(amountText == String(preset.value) ? .blue : .primary)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        
                        if showError {
                            Text(errorMessage)
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                    }
                    
                    // Time info
                    VStack(alignment: .leading, spacing: 8) {
                        Text("记录时间")
                            .font(.headline)
                        
                        HStack {
                            Image(systemName: "clock")
                                .foregroundColor(.secondary)
                            Text(record.timestamp, style: .date)
                            Text(record.timestamp, style: .time)
                        }
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    
                    // Save Button
                    Button(action: saveRecord) {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                            Text("保存修改")
                        }
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(isValid ? Color.blue : Color.gray)
                        .cornerRadius(16)
                    }
                    .disabled(!isValid)
                    .buttonStyle(.plain)
                }
                .padding()
            }
            .navigationTitle("编辑记录")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func saveRecord() {
        guard let amount = amount, amount >= 50, amount <= 2000 else {
            showError = true
            errorMessage = "请输入 50-2000 之间的数值"
            return
        }
        
        record.drinkType = selectedType
        record.amount = amount
        onSave()
        dismiss()
    }
}