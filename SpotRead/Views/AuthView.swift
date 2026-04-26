import SwiftUI

struct AuthView: View {
    @EnvironmentObject private var appState: ADHDAppState
    @State private var email = ""
    @State private var password = ""
    @State private var isSubmitting = false
    @State private var showsRegister = false
    @FocusState private var focusedField: AuthField?

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Spacer()

                VStack(spacing: 10) {
                    Image(systemName: "person.crop.circle.badge.checkmark")
                        .font(.system(size: 58))
                        .foregroundStyle(.blue)
                    Text("登入")
                        .font(.largeTitle.bold())
                    Text("登入後直接進入書庫")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                VStack(spacing: 12) {
                    TextField("Email", text: $email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .textContentType(.username)
                        .autocorrectionDisabled()
                        .padding(12)
                        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .focused($focusedField, equals: .email)

                    PasswordInputField(
                        title: "Password",
                        text: $password,
                        textContentType: .password
                    )
                    .focused($focusedField, equals: .password)

                    Button("帳密登入") {
                        Task { await loginWithAccount() }
                    }
                    .buttonStyle(.borderedProminent)
                    .frame(maxWidth: .infinity)
                    .disabled(isSubmitting)
                }

                Button {
                    Task { await loginWithGoogle() }
                } label: {
                    HStack {
                        Image(systemName: "g.circle.fill")
                        Text("Google 登入")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                }
                .buttonStyle(.bordered)
                .disabled(isSubmitting)

                if let message = appState.authErrorMessage, !message.isEmpty {
                    Text(message)
                        .font(.caption)
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.center)
                }

                HStack(spacing: 22) {
                    Button("註冊") {
                        showsRegister = true
                    }
                    .font(.headline)

                    Button("忘記密碼") { }
                        .font(.headline)
                }
                .padding(.top, 6)

                Spacer()
            }
            .padding(20)
            .sheet(isPresented: $showsRegister) {
                RegisterView()
                    .environmentObject(appState)
            }
            .onAppear {
                focusedField = .email
            }
        }
    }

    private func loginWithAccount() async {
        isSubmitting = true
        defer { isSubmitting = false }
        _ = await appState.loginWithAccount(email: email, password: password)
    }

    private func loginWithGoogle() async {
        isSubmitting = true
        defer { isSubmitting = false }
        _ = await appState.loginWithGoogle()
    }
}

private enum AuthField: Hashable {
    case email
    case password
}

private struct RegisterView: View {
    @EnvironmentObject private var appState: ADHDAppState
    @Environment(\.dismiss) private var dismiss

    @State private var displayName = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var isSubmitting = false
    @State private var localError = ""
    @FocusState private var focusedField: RegisterField?

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 14) {
                    TextField("顯示名稱", text: $displayName)
                        .textContentType(.name)
                        .padding(12)
                        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .focused($focusedField, equals: .displayName)

                    TextField("Email", text: $email)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .textContentType(.username)
                        .autocorrectionDisabled()
                        .padding(12)
                        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .focused($focusedField, equals: .email)

                    PasswordInputField(
                        title: "Password",
                        text: $password,
                        textContentType: .newPassword
                    )
                    .focused($focusedField, equals: .password)

                    PasswordInputField(
                        title: "Confirm Password",
                        text: $confirmPassword,
                        textContentType: .newPassword
                    )
                    .focused($focusedField, equals: .confirmPassword)

                    Button("建立帳號") {
                        Task { await register() }
                    }
                    .buttonStyle(.borderedProminent)
                    .frame(maxWidth: .infinity)
                    .disabled(isSubmitting)

                    if !localError.isEmpty {
                        Text(localError)
                            .font(.caption)
                            .foregroundStyle(.red)
                            .multilineTextAlignment(.center)
                    } else if let message = appState.authErrorMessage, !message.isEmpty {
                        Text(message)
                            .font(.caption)
                            .foregroundStyle(.red)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(20)
            }
            .navigationTitle("註冊")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("關閉") { dismiss() }
                }
            }
            .onAppear {
                focusedField = .displayName
            }
        }
    }

    private func register() async {
        guard password == confirmPassword else {
            localError = "兩次密碼輸入不一致"
            return
        }

        localError = ""
        isSubmitting = true
        defer { isSubmitting = false }

        if await appState.registerAccount(displayName: displayName, email: email, password: password) {
            dismiss()
        }
    }
}

private enum RegisterField: Hashable {
    case displayName
    case email
    case password
    case confirmPassword
}

private struct PasswordInputField: View {
    let title: String
    @Binding var text: String
    let textContentType: UITextContentType?
    @State private var revealsText = false

    var body: some View {
        HStack(spacing: 10) {
            Group {
                if revealsText {
                    TextField(title, text: $text)
                } else {
                    SecureField(title, text: $text)
                }
            }
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .textContentType(textContentType)

            Button {
                revealsText.toggle()
            } label: {
                Image(systemName: revealsText ? "eye.slash" : "eye")
                    .foregroundStyle(.secondary)
            }
            .buttonStyle(.plain)
        }
        .padding(12)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

struct AuthView_Previews: PreviewProvider {
    static var previews: some View {
        AuthView()
            .environmentObject(previewAppState())
    }
}
