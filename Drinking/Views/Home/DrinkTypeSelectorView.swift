import SwiftUI
import SwiftData

struct DrinkTypeSelectorView: View {
    @Binding var selectedType: DrinkType
    let onRecord: (DrinkType, Double) -> Void
    @Environment(\.dismiss) private var dismiss
    @Query private var profiles: [UserProfile]
    @State private var selectedVolume: Int = 250
    @State private var selectedSubtype: String?
    
    private var profile: UserProfile? { profiles.first }
    
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 3)
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Health Level Legend
                    healthLevelLegend
                    
                    // Drink Type Grid
                    drinkTypeGrid
                    
                    // Subtype selector (for tea/coffee)
                    if selectedType == .tea || selectedType == .coffee {
                        subtypeSelector
                    }
                    
                    // Volume Selection
                    volumeSelection
                    
                    // Confirm Button
                    confirmButton
                }
                .padding()
            }
            .background(
                LinearGradient(
                    colors: [selectedType.color.opacity(0.05), Color.white],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .navigationTitle("选择饮品")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("取消") { dismiss() }
                }
            }
        }
    }
    
    // MARK: - Health Level Legend
    private var healthLevelLegend: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("饮水金字塔 🏔️")
                .font(.headline)
            
            HStack(spacing: 12) {
                ForEach(HealthLevel.allCases, id: \.rawValue) { level in
                    HStack(spacing: 4) {
                        Circle()
                            .fill(level.color)
                            .frame(width: 8, height: 8)
                        Text(level.label)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(16)
    }
    
    // MARK: - Drink Type Grid
    private var drinkTypeGrid: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("饮品类型")
                .font(.headline)
            
            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(DrinkType.allCases) { type in
                    Button(action: {
                        withAnimation(.spring(response: 0.3)) {
                            selectedType = type
                            selectedSubtype = nil
                        }
                    }) {
                        VStack(spacing: 8) {
                            Text(type.icon)
                                .font(.title)
                            Text(type.displayName)
                                .font(.caption)
                                .fontWeight(.medium)
                            
                            // Health dots
                            HStack(spacing: 2) {
                                ForEach(0..<type.healthLevel.rawValue, id: \.self) { _ in
                                    Circle()
                                        .fill(type.healthLevel.color)
                                        .frame(width: 4, height: 4)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            selectedType == type
                                ? type.color.opacity(0.2)
                                : type.color.opacity(0.05)
                        )
                        .cornerRadius(14)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(selectedType == type ? type.color : Color.clear, lineWidth: 2)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(20)
    }
    
    // MARK: - Subtype Selector
    private var subtypeSelector: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("口味选择")
                .font(.headline)
            
            if selectedType == .tea {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(TeaSubtype.allCases) { subtype in
                            SubtypeChip(
                                label: subtype.rawValue,
                                isSelected: selectedSubtype == subtype.rawValue
                            ) {
                                selectedSubtype = subtype.rawValue
                            }
                        }
                    }
                }
            } else if selectedType == .coffee {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(CoffeeSubtype.allCases) { subtype in
                            SubtypeChip(
                                label: subtype.rawValue,
                                isSelected: selectedSubtype == subtype.rawValue
                            ) {
                                selectedSubtype = subtype.rawValue
                            }
                        }
                    }
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(20)
    }
    
    // MARK: - Volume Selection
    private var volumeSelection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("容量选择")
                .font(.headline)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
                ForEach(PresetVolume.presets) { preset in
                    Button(action: {
                        withAnimation(.spring(response: 0.2)) {
                            selectedVolume = preset.value
                        }
                    }) {
                        Text(preset.label)
                            .font(.subheadline)
                            .fontWeight(selectedVolume == preset.value ? .bold : .regular)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(
                                selectedVolume == preset.value
                                    ? selectedType.color.opacity(0.2)
                                    : Color.gray.opacity(0.08)
                            )
                            .foregroundColor(selectedVolume == preset.value ? selectedType.color : .primary)
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(selectedVolume == preset.value ? selectedType.color : Color.clear, lineWidth: 1.5)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .cornerRadius(20)
    }
    
    // MARK: - Confirm Button
    private var confirmButton: some View {
        Button(action: {
            onRecord(selectedType, Double(selectedVolume))
            dismiss()
        }) {
            HStack {
                Image(systemName: "checkmark.circle.fill")
                Text("记录 \(selectedVolume)ml \(selectedType.displayName)")
                    .fontWeight(.semibold)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                LinearGradient(
                    colors: [selectedType.color, selectedType.color.opacity(0.7)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(16)
            .shadow(color: selectedType.color.opacity(0.3), radius: 8, y: 4)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Subtype Chip
struct SubtypeChip: View {
    let label: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.subheadline)
                .fontWeight(isSelected ? .semibold : .regular)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.blue.opacity(0.2) : Color.gray.opacity(0.08))
                .foregroundColor(isSelected ? .blue : .primary)
                .cornerRadius(20)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
}