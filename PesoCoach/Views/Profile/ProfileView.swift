import SwiftUI

/// Pantalla 5 · Perfil (guia-diseño.md §4 Pantalla 5 y docs/design/05-perfil.png).
struct ProfileView: View {
    @Environment(\.services) private var services
    
    var onSignOut: () -> Void
    
    private var user: UserProfile {
        services.auth.currentUser ?? UserProfile.mockEduardo
    }
    
    @State private var isShowingDeleteAccountSheet: Bool = false
    @State private var isShowingSignOutDialog: Bool = false
    @State private var isExporting: Bool = false
    @State private var exportedItem: ExportFileItem?
    
    private var currentWeightValue: Double {
        services.weight.entries.last?.weightKg ?? user.currentWeight
    }
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                // Titular de pantalla
                SerifHeadline(text: "Tu *perfil*")
                    .padding(.top, 16)
                
                // Tarjeta Hero en Cristal
                VStack(spacing: 16) {
                    HStack(spacing: 16) {
                        // Avatar circular 64 pt con inicial en Serif Italic
                        ZStack {
                            Circle()
                                .fill(Palette.burgundy)
                                .frame(width: 64, height: 64)
                                .overlay {
                                    Circle()
                                        .strokeBorder(Palette.red.opacity(0.35), lineWidth: 1.5)
                                }
                            
                            Text(user.name.prefix(1))
                                .font(.screenHeadlineItalic(size: 34))
                                .foregroundStyle(Palette.blush)
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            Text(user.name)
                                .font(.sectionTitle)
                                .foregroundStyle(Palette.paper)
                            
                            Text("Entrenando desde sept 2024")
                                .font(.captionText)
                                .foregroundStyle(Palette.textSecondary)
                        }
                        
                        Spacer()
                    }
                    
                    MatteDivider()
                    
                    // 3 Cifras
                    HStack(spacing: 24) {
                        statColumn(value: "\(user.completedSessionsCount)", label: "sesiones")
                        statColumn(value: String(format: "%.1f kg", currentWeightValue).replacingOccurrences(of: ".", with: ","), label: "ahora")
                        statColumn(value: String(format: "%.1f kg", user.targetWeight).replacingOccurrences(of: ".", with: ","), label: "meta")
                    }
                    .frame(maxWidth: .infinity)
                }
                .glassCard(cornerRadius: 28, padding: 22)
                
                // Sección: Tu entrenamiento
                VStack(alignment: .leading, spacing: 10) {
                    Text("TU ENTRENAMIENTO")
                        .font(.labelTag)
                        .tracking(0.8)
                        .foregroundStyle(Palette.textSecondary)
                    
                    VStack(spacing: 0) {
                        profileRow(title: "Días por semana", value: "\(user.daysPerWeek) días")
                        MatteDivider()
                        profileRow(title: "Material", value: user.availableEquipment.joined(separator: ", "))
                        MatteDivider()
                        profileRow(title: "Objetivo", value: user.primaryGoal.rawValue)
                    }
                    .matteCard(cornerRadius: 20, padding: 14)
                }
                
                // Sección: Tus datos y privacidad
                VStack(alignment: .leading, spacing: 10) {
                    Text("TUS DATOS")
                        .font(.labelTag)
                        .tracking(0.8)
                        .foregroundStyle(Palette.textSecondary)
                    
                    VStack(spacing: 0) {
                        Button {
                            exportUserData()
                        } label: {
                            HStack {
                                Text("Exportar mis datos (RGPD)")
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundStyle(Palette.paper)
                                Spacer()
                                if isExporting {
                                    ProgressView()
                                        .scaleEffect(0.8)
                                        .tint(Palette.redText)
                                } else {
                                    Image(systemName: "square.and.arrow.up")
                                        .font(.system(size: 13))
                                        .foregroundStyle(Palette.textTertiary)
                                }
                            }
                            .padding(.vertical, 8)
                        }
                        .buttonStyle(.plain)
                        .disabled(isExporting)
                        
                        MatteDivider()
                        
                        Button {
                            isShowingSignOutDialog = true
                        } label: {
                            HStack {
                                Text("Cerrar sesión")
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundStyle(Palette.textSecondary)
                                Spacer()
                                Image(systemName: "rectangle.portrait.and.arrow.right")
                                    .font(.system(size: 14))
                                    .foregroundStyle(Palette.textTertiary)
                            }
                            .padding(.vertical, 8)
                        }
                        .buttonStyle(.plain)
                        .confirmationDialog(
                            "¿Cerrar sesión?",
                            isPresented: $isShowingSignOutDialog,
                            titleVisibility: .visible
                        ) {
                            Button("Cerrar sesión", role: .destructive) {
                                Task {
                                    try? await services.auth.signOut()
                                    onSignOut()
                                }
                            }
                            Button("Cancelar", role: .cancel) {}
                        } message: {
                            Text("Podrás volver a entrar con tu correo y contraseña en cualquier momento.")
                        }
                    }
                    .matteCard(cornerRadius: 20, padding: 14)
                }
                
                // Botón Destructivo (Abre Pantalla 17 ConfirmDeleteAccountSheet)
                VStack(spacing: 8) {
                    Button("Eliminar cuenta y todos mis datos") {
                        isShowingDeleteAccountSheet = true
                    }
                    .buttonStyle(.destructiveButton)
                    
                    Text("Se borra todo de forma definitiva. No se puede deshacer.")
                        .font(.captionText)
                        .foregroundStyle(Palette.textTertiary)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                }
                .padding(.top, 8)
                
                // Espaciador inferior mínimo para scroll limpio
                Spacer().frame(height: 20)
            }
            .padding(.horizontal, 20)
        }
        .safeAreaInset(edge: .top, spacing: 0) {
            Color.clear
                .frame(height: 8)
                .background {
                    Rectangle()
                        .fill(.ultraThinMaterial)
                        .overlay {
                            LinearGradient(
                                colors: [
                                    Palette.ink.opacity(0.95),
                                    Palette.ink.opacity(0.50),
                                    Palette.ink.opacity(0.0)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        }
                        .ignoresSafeArea(edges: .top)
                }
        }
        .sheet(isPresented: $isShowingDeleteAccountSheet) {
            ConfirmDeleteAccountSheet(
                onCancel: {
                    isShowingDeleteAccountSheet = false
                },
                onConfirmDelete: {
                    isShowingDeleteAccountSheet = false
                    Task {
                        try? await services.auth.deleteAccount()
                        onSignOut()
                    }
                },
                onExportData: {
                    isShowingDeleteAccountSheet = false
                    exportUserData()
                }
            )
        }
        .sheet(item: $exportedItem) { item in
            ShareSheet(items: [item.url])
        }
    }
    
    private func exportUserData() {
        guard !isExporting else { return }
        isExporting = true
        Task {
            do {
                let json = try await services.auth.exportUserData()
                let tempDir = FileManager.default.temporaryDirectory
                let fileURL = tempDir.appendingPathComponent("PesoCoach_MisDatos_RGPD.json")
                try json.write(to: fileURL, atomically: true, encoding: .utf8)
                await MainActor.run {
                    self.isExporting = false
                    self.exportedItem = ExportFileItem(url: fileURL)
                }
            } catch {
                await MainActor.run {
                    self.isExporting = false
                }
            }
        }
    }
    
    private func statColumn(value: String, label: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.statNumber(size: 24))
                .foregroundStyle(Palette.paper)
            Text(label)
                .font(.captionText)
                .foregroundStyle(Palette.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }
    
    private func profileRow(title: String, value: String) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(Palette.paper)
            Spacer()
            Text(value)
                .font(.system(size: 14, weight: .regular))
                .foregroundStyle(Palette.textSecondary)
        }
        .padding(.vertical, 8)
    }
    
    private func navigableRow(title: String) -> some View {
        Button {} label: {
            HStack {
                Text(title)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(Palette.paper)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 13))
                    .foregroundStyle(Palette.textTertiary)
            }
            .padding(.vertical, 8)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    ZStack {
        AmbientBackground()
        ProfileView(onSignOut: {})
    }
}

struct ExportFileItem: Identifiable {
    let id = UUID()
    let url: URL
}

struct ShareSheet: UIViewControllerRepresentable {
    var items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
