import SwiftUI

/// Pantalla 9 · Acceso (guia-diseño.md §4 Pantalla 9 y docs/design/09-acceso.png).
struct AuthView: View {
    @Environment(\.services) private var services
    
    @State private var isSignUp: Bool
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var isPasswordVisible: Bool = false
    @State private var isLoading: Bool = false
    @State private var errorMessage: String? = nil
    
    @FocusState private var focusedField: AuthField?
    
    private enum AuthField: Hashable {
        case email
        case password
    }
    
    var onLoginSuccess: () -> Void
    
    init(initialIsSignUp: Bool = false, onLoginSuccess: @escaping () -> Void) {
        _isSignUp = State(initialValue: initialIsSignUp)
        self.onLoginSuccess = onLoginSuccess
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                // Logo y Marca
                HStack(spacing: 8) {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [Palette.redHi, Palette.burgundy],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 32, height: 32)
                        
                        Image(systemName: "flame.fill")
                            .font(.system(size: 16))
                            .foregroundStyle(.white)
                    }
                    
                    Text("PesoCoach")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(Palette.paper)
                }
                .padding(.top, 40)
                
                // Titular de pantalla
                VStack(spacing: 8) {
                    SerifHeadline(text: "Entrena a *tu ritmo.*")
                    
                    Text("Planes que se adaptan a tu semana real.\nSin prisas, sin culpa.")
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
                    .background(Color.white.opacity(0.06), in: Capsule())
                    
                    // Campos
                    VStack(alignment: .leading, spacing: 14) {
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
                            .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 16))
                            .overlay {
                                RoundedRectangle(cornerRadius: 16)
                                    .strokeBorder(focusedField == .email ? Palette.redText.opacity(0.6) : Color.white.opacity(0.12), lineWidth: 1)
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
                            .background(Color.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 16))
                            .overlay {
                                RoundedRectangle(cornerRadius: 16)
                                    .strokeBorder(focusedField == .password ? Palette.redText.opacity(0.6) : Color.white.opacity(0.12), lineWidth: 1)
                            }
                        }
                    }
                    
                    // Olvidaste contraseña
                    if !isSignUp {
                        HStack {
                            Spacer()
                            Button("¿Olvidaste tu contraseña?") {}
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
                                .tint(.white)
                        } else {
                            Text(isSignUp ? "Crear cuenta" : "Entrar")
                        }
                    }
                    .buttonStyle(.primaryButton)
                    .disabled(isLoading)
                }
                .glassCard(cornerRadius: 28, padding: 22)
                
                // Botón Continuar con Apple
                Button {
                    handleAppleSignIn()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "apple.logo")
                            .font(.system(size: 18, weight: .semibold))
                        Text("Continuar con Apple")
                            .font(.buttonText)
                    }
                    .foregroundStyle(Palette.ink)
                    .padding(.vertical, 16)
                    .frame(maxWidth: .infinity)
                    .background(Palette.paper, in: Capsule())
                }
                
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
        .background {
            AmbientBackground(
                topSpotOffset: CGSize(width: -100, height: -280),
                bottomSpotOffset: CGSize(width: 120, height: 280)
            )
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
                            .fill(Color.white.opacity(0.12))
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
                    try await services.auth.signUp(email: cleanEmail, password: password)
                } else {
                    try await services.auth.signIn(email: cleanEmail, password: password)
                }
                isLoading = false
                onLoginSuccess()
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
    
    private func handleAppleSignIn() {
        errorMessage = nil
        isLoading = true
        Task {
            do {
                try await services.auth.signInWithApple()
                isLoading = false
                onLoginSuccess()
            } catch {
                isLoading = false
                errorMessage = "Acceso con Apple no disponible en este dispositivo."
            }
        }
    }
}

#Preview {
    AuthView(onLoginSuccess: {})
}
