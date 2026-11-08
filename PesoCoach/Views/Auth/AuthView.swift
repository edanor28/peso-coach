import SwiftUI

/// Pantalla 9 · Acceso (guia-diseño.md §4 Pantalla 9 y docs/design/09-acceso.png).
struct AuthView: View {
    @Environment(\.services) private var services
    
    @State private var isSignUp: Bool
    @State private var name: String = ""
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var isPasswordVisible: Bool = false
    @State private var isLoading: Bool = false
    @State private var errorMessage: String? = nil
    
    @State private var isShowingResetPasswordSheet: Bool = false
    @State private var resetEmail: String = ""
    @State private var resetPasswordSuccess: Bool = false
    @State private var resetPasswordErrorMessage: String? = nil
    @State private var isSendingReset: Bool = false
    
    @FocusState private var focusedField: AuthField?
    
    private enum AuthField: Hashable {
        case name
        case email
        case password
    }
    
    var onLoginSuccess: (Bool) -> Void
    
    init(initialIsSignUp: Bool = false, onLoginSuccess: @escaping (Bool) -> Void) {
        _isSignUp = State(initialValue: initialIsSignUp)
        self.onLoginSuccess = onLoginSuccess
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                // Logo y Marca KINETIQ
                HStack(spacing: 10) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 9, style: .continuous)
                            .fill(Palette.matte)
                            .frame(width: 36, height: 36)
                            .overlay {
                                RoundedRectangle(cornerRadius: 9, style: .continuous)
                                    .strokeBorder(
                                        LinearGradient(
                                            colors: [Palette.paper.opacity(0.35), Palette.surfaceElevated],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        ),
                                        lineWidth: 1
                                    )
                            }
                        
                        Image(systemName: "waveform.path.ecg")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Palette.redHi, Palette.red],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .shadow(color: Palette.red.opacity(0.6), radius: 6, x: 0, y: 0)
                    }
                    
                    HStack(spacing: 6) {
                        Text("KINETIQ")
                            .font(.system(size: 20, weight: .black))
                            .tracking(2.0)
                            .foregroundStyle(Palette.paper)
                        
                        Text("PRO")
                            .font(.system(size: 9, weight: .bold))
                            .tracking(1.0)
                            .foregroundStyle(Palette.champagne)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background {
                                Capsule()
                                    .fill(Palette.chipChampagneBackground)
                            }
                            .overlay {
                                Capsule()
                                    .strokeBorder(Palette.chipChampagneBorder, lineWidth: 1)
                            }
                    }
                }
                .padding(.top, 40)
                
                // Titular de pantalla
                VStack(spacing: 8) {
                    SerifHeadline(text: "Fuerza inteligente, *tu ritmo.*")
                    
                    Text("Entrenamiento adaptativo y recomposición con IA.\nSin prisas, con precisión.")
                        .font(.bodyText)
                        .foregroundStyle(Palette.textSecondary)
                        .multilineTextAlignment(.center)
                        .lineSpacing(3)
                }
                
                // Tarjeta de cristal con formulario
                VStack(spacing: 20) {
                    // Selector Entrar / Crear cuenta
                    HStack(spacing: 4) {
                        tabSelectorButton("Entrar", active: !isSignUp) {
                            isSignUp = false
                            errorMessage = nil
                        }
                        tabSelectorButton("Crear cuenta", active: isSignUp) {
                            isSignUp = true
                            errorMessage = nil
                        }
                    }
                    .padding(4)
                    .background(Palette.surfaceElevated, in: Capsule())
                    
                    // Campos
                    VStack(alignment: .leading, spacing: 14) {
                        // Campo Nombre (solo en Crear cuenta)
                        if isSignUp {
                            VStack(alignment: .leading, spacing: 6) {
                                Text("NOMBRE")
                                    .font(.labelTag)
                                    .tracking(0.8)
                                    .foregroundStyle(Palette.textSecondary)
                                
                                HStack(spacing: 12) {
                                    Image(systemName: "person")
                                        .font(.system(size: 15))
                                        .foregroundStyle(Palette.textSecondary)
                                        .frame(width: 20)
                                    
                                    TextField("Tu nombre", text: $name)
                                        .font(.bodyText)
                                        .foregroundStyle(Palette.paper)
                                        .autocorrectionDisabled(true)
                                        .textInputAutocapitalization(.words)
                                        .focused($focusedField, equals: .name)
                                        .submitLabel(.next)
                                        .onSubmit {
                                            focusedField = .email
                                        }
                                }
                                .padding(.horizontal, 14)
                                .padding(.vertical, 14)
                                .background(Palette.surfaceElevated, in: RoundedRectangle(cornerRadius: 16))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 16)
                                        .strokeBorder(focusedField == .name ? Palette.redText.opacity(0.6) : Palette.borderSubtle, lineWidth: 1)
                                }
                            }
                        }
                        
                        // Campo Correo Electrónico
                        VStack(alignment: .leading, spacing: 6) {
                            Text("CORREO ELECTRÓNICO")
                                .font(.labelTag)
                                .tracking(0.8)
                                .foregroundStyle(Palette.textSecondary)
                            
                            HStack(spacing: 12) {
                                Image(systemName: "envelope")
                                    .font(.system(size: 15))
                                    .foregroundStyle(Palette.textSecondary)
                                    .frame(width: 20)
                                
                                TextField("tu@email.com", text: $email)
                                    .font(.bodyText)
                                    .foregroundStyle(Palette.paper)
                                    .keyboardType(.emailAddress)
                                    .textContentType(.emailAddress)
                                    .autocorrectionDisabled(true)
                                    .textInputAutocapitalization(.never)
                                    .focused($focusedField, equals: .email)
                                    .submitLabel(.next)
                                    .onSubmit {
                                        focusedField = .password
                                    }
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 14)
                            .background(Palette.surfaceElevated, in: RoundedRectangle(cornerRadius: 16))
                            .overlay {
                                RoundedRectangle(cornerRadius: 16)
                                    .strokeBorder(focusedField == .email ? Palette.redText.opacity(0.6) : Palette.borderSubtle, lineWidth: 1)
                            }
                        }
                        
                        // Campo Contraseña
                        VStack(alignment: .leading, spacing: 6) {
                            Text("CONTRASEÑA")
                                .font(.labelTag)
                                .tracking(0.8)
                                .foregroundStyle(Palette.textSecondary)
                            
                            HStack(spacing: 12) {
                                Image(systemName: "lock")
                                    .font(.system(size: 15))
                                    .foregroundStyle(Palette.textSecondary)
                                    .frame(width: 20)
                                
                                if isPasswordVisible {
                                    TextField("Mínimo 8 caracteres", text: $password)
                                        .font(.bodyText)
                                        .foregroundStyle(Palette.paper)
                                        .autocorrectionDisabled(true)
                                        .textInputAutocapitalization(.never)
                                        .focused($focusedField, equals: .password)
                                        .submitLabel(.go)
                                        .onSubmit {
                                            handleAuthAction()
                                        }
                                } else {
                                    SecureField("Mínimo 8 caracteres", text: $password)
                                        .font(.bodyText)
                                        .foregroundStyle(Palette.paper)
                                        .textContentType(isSignUp ? .newPassword : .password)
                                        .focused($focusedField, equals: .password)
                                        .submitLabel(.go)
                                        .onSubmit {
                                            handleAuthAction()
                                        }
                                }
                                
                                Button {
                                    isPasswordVisible.toggle()
                                } label: {
                                    Image(systemName: isPasswordVisible ? "eye.slash" : "eye")
                                        .font(.system(size: 14))
                                        .foregroundStyle(Palette.textSecondary)
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 14)
                            .background(Palette.surfaceElevated, in: RoundedRectangle(cornerRadius: 16))
                            .overlay {
                                RoundedRectangle(cornerRadius: 16)
                                    .strokeBorder(focusedField == .password ? Palette.redText.opacity(0.6) : Palette.borderSubtle, lineWidth: 1)
                            }
                        }
                    }
                    
                    // Olvidaste contraseña
                    if !isSignUp {
                        HStack {
                            Spacer()
                            Button("¿Olvidaste tu contraseña?") {
                                resetEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
                                resetPasswordErrorMessage = nil
                                resetPasswordSuccess = false
                                isShowingResetPasswordSheet = true
                            }
                            .font(.captionText)
                            .foregroundStyle(Palette.redText)
                        }
                    }
                    
                    if let error = errorMessage {
                        HStack(spacing: 6) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.system(size: 12))
                            Text(error)
                                .font(.captionText)
                        }
                        .foregroundStyle(Palette.redText)
                        .padding(.top, 2)
                    }
                    
                    // Botón primario
                    Button {
                        handleAuthAction()
                    } label: {
                        if isLoading {
                            ProgressView()
                                .tint(Palette.paper)
                        } else {
                            Text(isSignUp ? "Crear cuenta" : "Entrar")
                        }
                    }
                    .buttonStyle(.primaryButton)
                    .disabled(isLoading)
                }
                .glassCard(cornerRadius: 28, padding: 22)
                

                // Aviso legal
                Text("Al continuar aceptas los Términos de uso y la Política de privacidad.")
                    .font(.captionText)
                    .foregroundStyle(Palette.textTertiary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
            }
            .padding(.horizontal, 20)
        }
        .scrollDismissesKeyboard(.interactively)
        .onChange(of: email) { _, _ in
            if errorMessage != nil { errorMessage = nil }
        }
        .onChange(of: password) { _, _ in
            if errorMessage != nil { errorMessage = nil }
        }
        .onChange(of: name) { _, _ in
            if errorMessage != nil { errorMessage = nil }
        }
        .background {
            AmbientBackground(
                topSpotOffset: CGSize(width: -100, height: -280),
                bottomSpotOffset: CGSize(width: 120, height: 280)
            )
        }
        .sheet(isPresented: $isShowingResetPasswordSheet) {
            resetPasswordSheet
        }
    }
    
    // MARK: - Subvistas y Helpers
    
    private func tabSelectorButton(_ title: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: active ? .semibold : .medium))
                .foregroundStyle(active ? Palette.paper : Palette.textSecondary)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity)
                .background {
                    if active {
                        Capsule()
                            .fill(Palette.borderSubtle)
                    }
                }
        }
        .buttonStyle(.plain)
    }
    
    private func handleAuthAction() {
        errorMessage = nil
        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard cleanEmail.contains("@"), cleanEmail.contains(".") else {
            errorMessage = "Introduce un correo electrónico válido."
            return
        }
        guard password.count >= 8 else {
            errorMessage = "La contraseña debe tener al menos 8 caracteres."
            return
        }
        
        isLoading = true
        Task {
            do {
                if isSignUp {
                    try await services.auth.signUp(email: cleanEmail, password: password, name: name)
                } else {
                    try await services.auth.signIn(email: cleanEmail, password: password)
                }
                if let uid = services.auth.currentUser?.id {
                    services.weight.startObserving(userId: uid)
                    services.plan.startObserving(userId: uid)
                }
                isLoading = false
                onLoginSuccess(services.auth.hasCompletedOnboarding)
            } catch {
                isLoading = false
                if isSignUp {
                    errorMessage = "No pudimos crear la cuenta. Revisa los datos o si el correo ya existe."
                } else {
                    errorMessage = "No pudimos iniciar sesión. Revisa tu correo y contraseña."
                }
            }
        }
    }
    

    // MARK: - Recuperación de contraseña
    
    private var resetPasswordSheet: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Cabecera modal
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: "key.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(Palette.blush)
                    Text("Recuperar contraseña")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(Palette.paper)
                }
                Spacer()
                Button {
                    isShowingResetPasswordSheet = false
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Palette.paper)
                        .frame(width: 32, height: 32)
                        .background(Palette.surfaceElevated, in: Circle())
                }
                .buttonStyle(.plain)
            }
            .padding(.top, 8)
            
            if resetPasswordSuccess {
                VStack(spacing: 14) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 44))
                        .foregroundStyle(Palette.redHi)
                    
                    Text("Correo enviado")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(Palette.paper)
                    
                    Text("Hemos enviado un enlace de recuperación a \(resetEmail). Revisa tu bandeja de entrada o spam para restablecer tu contraseña.")
                        .font(.bodyText)
                        .foregroundStyle(Palette.textSecondary)
                        .multilineTextAlignment(.center)
                        .lineSpacing(3)
                    
                    Button("Entendido") {
                        isShowingResetPasswordSheet = false
                    }
                    .buttonStyle(.primaryButton)
                    .padding(.top, 10)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
            } else {
                Text("Introduce tu correo electrónico asociado y te enviaremos las instrucciones para restablecer tu contraseña.")
                    .font(.bodyText)
                    .foregroundStyle(Palette.textSecondary)
                    .lineSpacing(3)
                
                VStack(alignment: .leading, spacing: 6) {
                    Text("CORREO ELECTRÓNICO")
                        .font(.labelTag)
                        .tracking(0.8)
                        .foregroundStyle(Palette.textSecondary)
                    
                    HStack(spacing: 12) {
                        Image(systemName: "envelope")
                            .font(.system(size: 15))
                            .foregroundStyle(Palette.textSecondary)
                            .frame(width: 20)
                        
                        TextField("tu@email.com", text: $resetEmail)
                            .font(.bodyText)
                            .foregroundStyle(Palette.paper)
                            .keyboardType(.emailAddress)
                            .textContentType(.emailAddress)
                            .autocorrectionDisabled(true)
                            .textInputAutocapitalization(.never)
                            .submitLabel(.send)
                            .onSubmit {
                                handleSendPasswordReset()
                            }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 14)
                    .background(Palette.surfaceElevated, in: RoundedRectangle(cornerRadius: 16))
                    .overlay {
                        RoundedRectangle(cornerRadius: 16)
                            .strokeBorder(Palette.borderSubtle, lineWidth: 1)
                    }
                }
                
                if let err = resetPasswordErrorMessage {
                    HStack(spacing: 6) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 12))
                        Text(err)
                            .font(.captionText)
                    }
                    .foregroundStyle(Palette.redText)
                }
                
                Button {
                    handleSendPasswordReset()
                } label: {
                    if isSendingReset {
                        ProgressView()
                            .tint(Palette.paper)
                    } else {
                        Text("Enviar enlace")
                    }
                }
                .buttonStyle(.primaryButton)
                .disabled(isSendingReset || resetEmail.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .padding(.top, 4)
            }
            
            Spacer()
        }
        .padding(24)
        .presentationBackground(Palette.ink)
        .presentationDetents([.fraction(0.50), .medium])
        .presentationCornerRadius(32)
    }
    
    private func handleSendPasswordReset() {
        let cleanEmail = resetEmail.trimmingCharacters(in: .whitespacesAndNewlines)
        guard cleanEmail.contains("@"), cleanEmail.contains(".") else {
            resetPasswordErrorMessage = "Introduce un correo electrónico válido."
            return
        }
        
        resetPasswordErrorMessage = nil
        isSendingReset = true
        Task {
            do {
                try await services.auth.sendPasswordReset(email: cleanEmail)
                isSendingReset = false
                resetPasswordSuccess = true
            } catch {
                isSendingReset = false
                resetPasswordErrorMessage = "No pudimos enviar el correo. Comprueba que la dirección esté bien escrita."
            }
        }
    }
}

#Preview {
    AuthView(onLoginSuccess: { _ in })
}
