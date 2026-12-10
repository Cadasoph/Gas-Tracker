import SwiftUI

private enum AuthMode { case signIn, createAccount }

struct AuthView: View {
    @Environment(SessionStore.self) private var session
    @State private var mode: AuthMode = .signIn
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var isWorking = false
    @State private var errorMessage: String?
    @State private var statusMessage: String?

    var body: some View {
        ZStack {
            Style.bg.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 22) {
                    VStack(spacing: 12) {
                        Image(systemName: "fuelpump.fill")
                            .font(.system(size: 31, weight: .bold))
                            .foregroundStyle(.black)
                            .frame(width: 72, height: 72)
                            .background(Style.green, in: RoundedRectangle(cornerRadius: 22))
                        Text("GasTracker").font(.system(size: 30, weight: .bold, design: .rounded))
                        Text("Find better fuel prices on every drive.")
                            .font(.subheadline).foregroundStyle(Style.muted)
                    }
                    .padding(.top, 40)

                    VStack(spacing: 18) {
                        HStack(spacing: 8) {
                            modeButton("Sign In", selected: mode == .signIn) { setMode(.signIn) }
                            modeButton("Create Account", selected: mode == .createAccount) { setMode(.createAccount) }
                        }
                        VStack(spacing: 12) {
                            authField(icon: "envelope", placeholder: "Email", text: $email, isEmail: true)
                            authField(icon: "lock", placeholder: "Password", text: $password, isSecure: true)
                            if mode == .createAccount {
                                authField(icon: "lock.fill", placeholder: "Confirm password", text: $confirmPassword, isSecure: true)
                            }
                        }
                        if let errorMessage {
                            Text(errorMessage).font(.footnote).foregroundStyle(.red)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        if let statusMessage {
                            Text(statusMessage).font(.footnote).foregroundStyle(Style.green)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        Button(action: submit) {
                            HStack(spacing: 9) {
                                if isWorking { ProgressView().tint(.black) }
                                Text(isWorking ? "Please wait…" : (mode == .signIn ? "Sign In" : "Create Account"))
                                    .font(.headline)
                            }
                            .frame(maxWidth: .infinity).padding(15)
                            .background(Style.green, in: RoundedRectangle(cornerRadius: 14))
                            .foregroundStyle(.black)
                        }
                        .disabled(isWorking)
                    }
                    .padding(18)
                    .background(Style.card, in: RoundedRectangle(cornerRadius: 22))

                    Text("Your account is securely managed by Supabase.")
                        .font(.caption).foregroundStyle(Style.muted)
                    Spacer(minLength: 24)
                }
                .padding(.horizontal, 22)
                .frame(maxWidth: 500)
                .frame(maxWidth: .infinity)
            }
        }
    }

    private func modeButton(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(.subheadline.weight(.semibold))
                .foregroundStyle(selected ? .black : Style.muted)
                .frame(maxWidth: .infinity).padding(.vertical, 11)
                .background(selected ? Style.green : Color.clear, in: RoundedRectangle(cornerRadius: 11))
        }
        .buttonStyle(.plain)
    }

    private func authField(
        icon: String,
        placeholder: String,
        text: Binding<String>,
        isEmail: Bool = false,
        isSecure: Bool = false
    ) -> some View {
        HStack(spacing: 11) {
            Image(systemName: icon).foregroundStyle(Style.muted).frame(width: 20)
            Group {
                if isSecure {
                    SecureField(placeholder, text: text)
                        .textContentType(placeholder == "Password" ? .password : .newPassword)
                } else {
                    TextField(placeholder, text: text)
                        .keyboardType(isEmail ? .emailAddress : .default)
                        .textContentType(isEmail ? .emailAddress : nil)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled(isEmail)
                }
            }
        }
        .padding(14)
        .background(Style.bg, in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(.white.opacity(0.08)))
    }

    private func setMode(_ newMode: AuthMode) {
        mode = newMode
        errorMessage = nil
        statusMessage = nil
        confirmPassword = ""
    }

    private func submit() {
        errorMessage = nil
        statusMessage = nil
        let normalizedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard normalizedEmail.contains("@"), normalizedEmail.contains(".") else {
            errorMessage = "Enter a valid email address."
            return
        }
        guard !password.isEmpty else {
            errorMessage = "Enter your password."
            return
        }
        if mode == .createAccount && password != confirmPassword {
            errorMessage = "The passwords do not match."
            return
        }

        isWorking = true
        Task {
            defer { isWorking = false }
            do {
                if mode == .signIn {
                    try await session.signIn(email: normalizedEmail, password: password)
                } else {
                    let signedIn = try await session.createAccount(email: normalizedEmail, password: password)
                    if !signedIn {
                        setMode(.signIn)
                        password = ""
                        confirmPassword = ""
                        statusMessage = "Account created. Check your email to confirm it, then sign in."
                    }
                }
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}
