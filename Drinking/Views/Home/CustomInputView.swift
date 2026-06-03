import SwiftUI
import SwiftData

struct CustomInputView: View {
    let onRecord: (DrinkType, Double) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var selectedType: DrinkType = .water
    @State private var inputText: String = ""
    @State private var showError = false
    @State private var errorMessage = ""
    
    private var amount: Double? {
        Double(inputText)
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
                    .padding()
                    .background(.ultraThinMaterial)
                    .cornerRadius(20)
                    
                    // Custom Input
                    VStack(alignment: .leading, spacing: 12) {
                        Text("自定义容量")
                            .font(.headline)
                        
                        Text("范围：50ml - 2000ml")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        HStack {
                            TextField("输入容量", text: $inputText)
                                .keyboardType(.decimalPad)
                                .font(.title2)
                                .fontWeight(.semibold)
                                .padding()
                                .background(Color.gray.opacity(0.05))
                                .cornerRadius(12)
                            
                            Text("ml")
                                .font(.title3)
                                .foregroundColor(.secondary)
                                .padding(.trailing, 8)
                        }
                        
                        if showError {
                            Text(errorMessage)
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                        
                        // Quick amount buttons
                        HStack(spacing: 8) {
                            QuickAmountButton(amount: 100, inputText: $inputText)
                            QuickAmountButton(amount: 250, inputText: $inputText)
                            QuickAmountButton(amount: 500, inputText: $inputText)
                            QuickAmountButton(amount: 1000, inputText: $inputText)
                        }
                    }
                    .padding()
                    .background(.ultraThinMaterial)
                    .cornerRadius(20)
                    
                    // Confirm Button
                    Button(action: {
                        guard let val = amount else {
                            showError = true
                            errorMessage = "请输入有效数字"
                            return
                        }
                        guard val >= 50 && val <= 2000 else {
                            showError = true
                            errorMessage = "容量范围为 50ml - 2000ml"
                            return
                        }
                        onRecord(selectedType, val)
                        dismiss()
                    }) {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                            Text("确认记录")
                                .fontWeight(.semibold)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            LinearGradient(
                                colors: [.blue, .cyan],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(16)
                        .shadow(color: .blue.opacity(0.3), radius: 8, y: 4)
                    }
                    .buttonStyle(.plain)
                    .disabled(!isValid)
                    .opacity(isValid ? 1.0 : 0.6)
                }
                .padding()
            }
            .background(
                LinearGradient(
                    colors: [Color.blue.opacity(0.03), Color.white],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .navigationTitle("自定义记录")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("取消") { dismiss() }
                }
            }
            .onChange(of: inputText) { _, _ in
                showError = false
            }
        }
    }
}

struct QuickAmountButton: View {
    let amount: Int
    @Binding var inputText: String
    
    var body: some View {
        Button(action: {
            inputText = "\(amount)"
        }) {
            Text("\(amount)")
                .font(.subheadline)
                .fontWeight(.medium)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(Color.blue.opacity(0.1))
                .cornerRadius(10)
                .foregroundColor(.blue)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Add Cup View
struct AddCupView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var cupName: String = ""
    @State private var capacityText: String = ""
    @State private var selectedIcon: String = "cup.and.saucer.fill"
    @State private var selectedColor: String = "#007AFF"
    
    private let icons = [
        "cup.and.saucer.fill",
        "mug.fill",
        "wineglass.fill",
        "waterbottle.fill",
        "takeoutbag.and.cup.and.straw.fill",
        "glass.fill"
    ]
    
    private let colors = [
        "#007AFF", "#34C759", "#FF9500", "#FF2D55",
        "#AF52DE", "#5856D6", "#FF3B30", "#00C7BE"
    ]
    
    private var isValid: Bool {
        !cupName.isEmpty && (Double(capacityText) ?? 0) > 0
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("杯子名称") {
                    TextField("例如：办公杯", text: $cupName)
                }
                
                Section("容量 (ml)") {
                    TextField("例如：500", text: $capacityText)
                        .keyboardType(.decimalPad)
                }
                
                Section("图标") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: 6), spacing: 16) {
                        ForEach(icons, id: \.self) { icon in
                            Button(action: { selectedIcon = icon }) {
                                Image(systemName: icon)
                                    .font(.title2)
                                    .frame(width: 44, height: 44)
                                    .background(selectedIcon == icon ? Color.blue.opacity(0.2) : Color.clear)
                                    .cornerRadius(10)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 10)
                                            .stroke(selectedIcon == icon ? Color.blue : Color.clear, lineWidth: 2)
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                
                Section("颜色") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 16), count: 8), spacing: 16) {
                        ForEach(colors, id: \.self) { colorHex in
                            Button(action: { selectedColor = colorHex }) {
                                Circle()
                                    .fill(Color(hex: colorHex))
                                    .frame(width: 36, height: 36)
                                    .overlay(
                                        Circle()
                                            .stroke(Color.white, lineWidth: selectedColor == colorHex ? 3 : 0)
                                    )
                                    .shadow(color: selectedColor == colorHex ? Color.black.opacity(0.2) : .clear, radius: 2)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .navigationTitle("添加水杯")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("取消") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("保存") {
                        saveCup()
                    }
                    .disabled(!isValid)
                }
            }
        }
    }
    
    private func saveCup() {
        guard let capacity = Double(capacityText), capacity > 0 else { return }
        let cup = CustomCup(
            name: cupName,
            capacity: capacity,
            icon: selectedIcon,
            colorHex: selectedColor
        )
        modelContext.insert(cup)
        try? modelContext.save()
        dismiss()
    }
}