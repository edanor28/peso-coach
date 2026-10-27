import SwiftUI

/// Pantalla 5 · Perfil (guia-diseño.md §4 Pantalla 5 y docs/design/05-perfil.png).
struct ProfileView: View {
    @Environment(\.services) private var services
    
    var onSignOut: () -> Void
    
    private var user: UserProfile {
        if let current = services.auth.currentUser {
            return current
        }
        let email = services.auth.currentUserEmail ?? ""
        let defaultName = email.components(separatedBy: "@").first?.capitalized ?? "Usuario"
        return UserProfile(
            id: "guest",
            email: email,
            name: defaultName,
            currentWeight: 70.0,
            targetWeight: 65.0,
            heightCm: 175,
            age: 28,
            primaryGoal: .fatLoss,
            daysPerWeek: 3,
            experienceLevel: .intermediate,
            availableEquipment: ["Solo peso corporal"],
            completedSessionsCount: 0,
            memberSince: Date(),
            hasCompletedOnboarding: true,
            trainingEnvironment: .bodyweightHome,
            isSilentMode: false
        )
    }
    
    @State private var isShowingDeleteAccountSheet: Bool = false
    @State private var isShowingSignOutDialog: Bool = false
    @State private var isExporting: Bool = false
    @State private var exportedItem: ExportFileItem?
    @State private var errorMessage: String?
    @State private var isShowingErrorAlert: Bool = false
    
    private var currentWeightValue: Double {
        services.weight.entries.last?.weightKg ?? user.currentWeight
    }
    
    private var memberSinceDate: Date {
        services.auth.accountCreationDate ?? services.auth.currentUser?.memberSince ?? user.memberSince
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
                            
                            Text("Entrenando desde \(formattedMemberSince(memberSinceDate))")
                                .font(.captionText)
                                .foregroundStyle(Palette.textSecondary)
                        }
                        
                        Spacer()
                    }
                    
                    MatteDivider()
                    
                    // 3 Cifras
                    HStack(spacing: 12) {
                        statColumn(value: "\(user.completedSessionsCount)", label: "sesiones")
                        statColumn(value: String(format: "%.1f kg", currentWeightValue).replacingOccurrences(of: ".", with: ","), label: "ahora")
                        statColumn(value: String(format: "%.1f kg", user.targetWeight).replacingOccurrences(of: ".", with: ","), label: "meta")
                    }
                    .frame(maxWidth: .infinity)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                }
                .glassCard(cornerRadius: 28, padding: 22)
                
                // Sección: Tu entrenamiento
                VStack(alignment: .leading, spacing: 10) {
                    Text("TU ENTRENAMIENTO")
                        .font(.labelTag)
                        .tracking(0.8)
                        .foregroundStyle(Palette.textSecondary)
                    
                    VStack(spacing: 0) {
                        profileRow(title: "Entorno", value: user.trainingEnvironment.title)
                        MatteDivider()
                        profileRow(title: "Días por semana", value: "\(user.daysPerWeek) días")
                        MatteDivider()
                        profileRow(title: "Material", value: user.availableEquipment.joined(separator: ", "))
                        MatteDivider()
                        profileRow(title: "Objetivo", value: user.primaryGoal.rawValue)
                        MatteDivider()
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Modo vecinos abajo")
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundStyle(Palette.paper)
                                Text("Sin impactos ni saltos en el suelo")
                                    .font(.captionText)
                                    .foregroundStyle(Palette.textSecondary)
                            }
                            Spacer()
                            Text(user.isSilentMode ? "Activado" : "Desactivado")
                                .font(.system(size: 14, weight: .regular))
                                .foregroundStyle(user.isSilentMode ? Palette.redText : Palette.textSecondary)
                        }
                        .padding(.vertical, 8)
                    }
                    .matteCard(cornerRadius: 20, padding: 14)
                }
                
                // Sección: Notificaciones y Preferencias
                VStack(alignment: .leading, spacing: 10) {
                    Text("PREFERENCIAS")
                        .font(.labelTag)
                        .tracking(0.8)
                        .foregroundStyle(Palette.textSecondary)
                    
                    VStack(spacing: 0) {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Recordatorio diario")
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundStyle(Palette.paper)
                                Text("Aviso a las 09:00 para mantener tu rutina")
                                    .font(.captionText)
                                    .foregroundStyle(Palette.textSecondary)
                            }
                            Spacer()
                            Toggle("", isOn: Binding(
                                get: { services.notifications.dailyReminderEnabled },
                                set: { newValue in
                                    if newValue {
                                        Task {
                                            let granted = await services.notifications.requestAuthorization()
                                            if granted {
                                                services.notifications.setDailyReminderEnabled(true)
                                            } else {
                                                services.notifications.setDailyReminderEnabled(false)
                                            }
                                        }
                                    } else {
                                        services.notifications.setDailyReminderEnabled(false)
                                    }
                                }
                            ))
                            .labelsHidden()
                            .tint(Palette.redHi)
                        }
                        .padding(.vertical, 6)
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
                                    services.resetSessionState()
                                    do {
                                        try await services.auth.signOut()
                                    } catch {
                                        #if DEBUG
                                        print("Error al cerrar sesión: \(error.localizedDescription)")
                                        #endif
                                    }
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
        .topFade()
        .sheet(isPresented: $isShowingDeleteAccountSheet) {
            ConfirmDeleteAccountSheet(
                onCancel: {
                    isShowingDeleteAccountSheet = false
                },
                onConfirmDelete: {
                    isShowingDeleteAccountSheet = false
                    Task {
                        do {
                            services.resetSessionState()
                            try await services.auth.deleteAccount()
                            onSignOut()
                        } catch {
                            let appError = AppError.from(error)
                            errorMessage = appError.localizedDescription
                            isShowingErrorAlert = true
                        }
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
        .alert("Aviso", isPresented: $isShowingErrorAlert) {
            Button("Entendido", role: .cancel) {}
        } message: {
            Text(errorMessage ?? "Ha ocurrido un error inesperado.")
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
                    let appError = AppError.from(error)
                    self.errorMessage = appError.localizedDescription
                    self.isShowingErrorAlert = true
                }
            }
        }
    }
    
    private func statColumn(value: String, label: String) -> some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.statNumber(size: 24))
                .foregroundStyle(Palette.paper)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(label)
                .font(.captionText)
                .foregroundStyle(Palette.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .lineLimit(1)
        .minimumScaleFactor(0.6)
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
    
    private func formattedMemberSince(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "es_ES")
        formatter.dateFormat = "MMM yyyy"
        return formatter.string(from: date).lowercased()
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
