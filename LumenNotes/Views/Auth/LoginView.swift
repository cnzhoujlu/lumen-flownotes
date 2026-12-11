import SwiftUI
import UIKit

struct LoginView: View {
    @Environment(AuthStore.self) private var auth
    @Environment(\.dismiss) private var dismiss
    @Environment(\.lumenAccent) private var accent

    @State private var phone = ""
    @State private var code = ""
    @State private var agreedToTerms = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                header
                appleButton
                divider
                phoneCard
                legalFooter
                guestButton
            }
            .frame(maxWidth: 520)
            .padding(.horizontal, 28)
            .padding(.top, 12)
            .padding(.bottom, 36)
            .frame(maxWidth: .infinity)
        }
        .scrollDismissesKeyboard(.interactively)
        .navigationTitle("登录 Lumen")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("关闭") {
                    auth.isLoginPresented = false
                    dismiss()
                }
            }
        }
        .lumenPageBackground()
        .onAppear {
            auth.clearError()
        }
        .onChange(of: auth.isSignedIn) { _, signedIn in
            if signedIn {
                auth.isLoginPresented = false
                dismiss()
            }
        }
        .onChange(of: code) { _, value in
            if value.count >= 6 {
                hideKeyboard()
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline, spacing: 5) {
                Text("Lumen")
                    .font(.system(size: 38, weight: .bold))
                    .foregroundStyle(.primary)

                Circle()
                    .fill(accent)
                    .frame(width: 7, height: 7)
                    .offset(y: -3)
            }

            Text("用主 App 账号继续")
                .font(.title3.weight(.semibold))
                .foregroundStyle(.primary)

            Text(
                APIConfiguration.current.isMock
                    ? "课程与账户来自 Lumen 主 App。当前为演示模式，不会发起真实网络请求。"
                    : "课程与账户来自 Lumen 主 App。"
            )
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var appleButton: some View {
        Button {
            Task { await auth.signInWithApple() }
        } label: {
            HStack(spacing: 10) {
                if auth.isBusy {
                    ProgressView()
                        .tint(.white)
                } else {
                    Image(systemName: "apple.logo")
                        .font(.system(size: 19, weight: .medium))
                    Text("通过 Apple 继续")
                        .font(.headline)
                }
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(Color.black, in: Capsule())
        }
        .buttonStyle(.plain)
        .disabled(auth.isBusy || !agreedToTerms)
        .accessibilityIdentifier("login.apple")
    }

    private var divider: some View {
        HStack(spacing: 12) {
            Rectangle()
                .fill(Color.primary.opacity(0.10))
                .frame(height: 0.5)
            Text("或使用手机号")
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize()
            Rectangle()
                .fill(Color.primary.opacity(0.10))
                .frame(height: 0.5)
        }
    }

    private var phoneCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("手机号验证码")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.primary)

            TextField("手机号", text: $phone)
                .keyboardType(.numberPad)
                .textContentType(.telephoneNumber)
                .padding(.horizontal, 14)
                .frame(height: 48)
                .background(Color.primary.opacity(0.04), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .strokeBorder(Color.primary.opacity(0.08), lineWidth: 0.5)
                }
                .accessibilityIdentifier("login.phone")

            HStack(spacing: 10) {
                TextField("6 位验证码", text: $code)
                    .keyboardType(.numberPad)
                    .textContentType(.oneTimeCode)
                    .padding(.horizontal, 14)
                    .frame(height: 48)
                    .background(Color.primary.opacity(0.04), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .strokeBorder(Color.primary.opacity(0.08), lineWidth: 0.5)
                    }
                    .accessibilityIdentifier("login.code")

                Button {
                    Task { await auth.requestCode(phone: phone) }
                } label: {
                    Text(auth.debugCode == nil ? "获取验证码" : "重新发送")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(accent)
                        .frame(width: 94, height: 48)
                        .background(accent.opacity(0.10), in: Capsule())
                }
                .buttonStyle(.plain)
                .disabled(auth.isBusy || phone.count != 11 || !agreedToTerms)
                .accessibilityIdentifier("login.send")
            }

            if let debugCode = auth.debugCode {
                Text("演示验证码：\(debugCode)")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }

            if let error = auth.errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .accessibilityIdentifier("login.error")
            }

            Button {
                Task { _ = await auth.signIn(phone: phone, code: code) }
            } label: {
                Group {
                    if auth.isBusy {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Text("登录 / 注册")
                            .font(.headline)
                    }
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, minHeight: 50)
                .background(canSubmitPhone ? accent : Color.secondary.opacity(0.35), in: Capsule())
            }
            .buttonStyle(.plain)
            .disabled(!canSubmitPhone || auth.isBusy || !agreedToTerms)
            .accessibilityIdentifier("login.submit")
        }
        .padding(16)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(Color.white.opacity(0.14), lineWidth: 1)
        }
    }

    private var legalFooter: some View {
        Button {
            agreedToTerms.toggle()
        } label: {
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: agreedToTerms ? "checkmark.square.fill" : "square")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(agreedToTerms ? accent : Color.secondary)

                Text("我已阅读并同意使用 Lumen 主 App 的账户体系。当前版本只读取课程元数据，不上传本地笔记。")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("login.consent")
    }

    private var guestButton: some View {
        Button {
            auth.isLoginPresented = false
            dismiss()
        } label: {
            Text("暂不登录，先浏览本地笔记")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, minHeight: 44)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("login.skip")
    }

    private var canSubmitPhone: Bool {
        AuthValidation.isValidPhone(phone) && code.count == 6
    }

    private func hideKeyboard() {
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder),
            to: nil,
            from: nil,
            for: nil
        )
    }
}
