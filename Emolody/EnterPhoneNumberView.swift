import SwiftUI

/// شاشة إدخال رقم الجوال - تربط مع Twilio عبر OTPAPI.start
struct EnterPhoneNumberView: View {
    @State private var phoneNumber: String = ""
    @State private var sending = false
    @State private var errorMsg: String?

    // للتنقّل إلى شاشة التحقق
    @State private var goToVerify = false
    @State private var normalizedPhone = ""

    /// يُستدعى بعد نجاح التحقق النهائي
    var onContinue: (String) -> Void

    var body: some View {
        ZStack {
            AppScreenBackground()

            VStack(spacing: 20) {
                // الشعار
                HStack {
                    Text("Emo").foregroundColor(Brand.primary)
                        .font(.system(size: 34, weight: .bold))
                    Text("lody").foregroundColor(.black)
                        .font(.system(size: 34, weight: .bold))
                    Image(systemName: "music.note")
                        .foregroundColor(Brand.primary)
                        .font(.system(size: 24))
                }
                .padding(.bottom, 40)

                // إدخال رقم الهاتف
                VStack(alignment: .leading, spacing: 8) {
                    Text("Phone Number")
                        .font(.headline)
                        .foregroundStyle(Brand.textPrimary)

                    TextField("+9665XXXXXXXX", text: $phoneNumber)
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(10)
                        .keyboardType(.phonePad)
                        .textContentType(.telephoneNumber)
                        .textInputAutocapitalization(.never)
                }
                .padding(.horizontal)

                // إرسال OTP عبر Twilio
                Button(action: { Task { await sendOTP() } }) {
                    ZStack {
                        Text("Send OTP")
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .opacity(sending ? 0 : 1)

                        if sending { ProgressView().tint(.white) }
                    }
                    .background(Brand.primary.opacity(phoneNumber.isEmpty ? 0.3 : 1))
                    .cornerRadius(10)
                }
                .disabled(phoneNumber.isEmpty || sending)

                // فاصل
                HStack {
                    Rectangle().frame(height: 1).foregroundColor(.gray.opacity(0.3))
                    Text("or continue with").foregroundColor(.gray).font(.subheadline)
                    Rectangle().frame(height: 1).foregroundColor(.gray.opacity(0.3))
                }
                .padding(.vertical, 10)

                Button("Continue with Spotify") { /* TODO */ }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.black)
                    .cornerRadius(10)

                Button("Continue with Apple Music") { /* TODO */ }
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.white)
                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.gray.opacity(0.3), lineWidth: 1))

                Spacer()
            }
            .padding()
        }
        .navigationBarBackButtonHidden(true)
        .navigationTitle("")
        .alert("Error", isPresented: .constant(errorMsg != nil), actions: {
            Button("OK") { errorMsg = nil }
        }, message: { Text(errorMsg ?? "") })

        // الانتقال إلى شاشة التحقق بعد نجاح الإرسال
        .background(
            NavigationLink(
                destination: VerifyCodeView(
                    phone: normalizedPhone,
                    onVerified: { onContinue(normalizedPhone) }   // عند نجاح التحقق نكمل التدفق
                ),
                isActive: $goToVerify
            ) { EmptyView() }
        )
    }

    // MARK: - Actions

    private func sendOTP() async {
        errorMsg = nil
        sending = true
        defer { sending = false }

        let normalized = normalize(phoneNumber)
        guard isValid(normalized) else {
            errorMsg = "Please enter a valid phone number (e.g. +9665XXXXXXXX)."
            return
        }

        do {
            try await OTPAPI.start(phone: normalized) // يستدعي /otp/start على السيرفر
            normalizedPhone = normalized
            goToVerify = true
        } catch {
            errorMsg = error.localizedDescription
        }
    }

    // MARK: - Helpers

    /// يزيل المسافات ويضيف +966 لو بدأ بـ 0
    private func normalize(_ raw: String) -> String {
        let digits = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: " ", with: "")
        if digits.hasPrefix("+") { return digits }
        if digits.hasPrefix("0") { return "+966" + String(digits.dropFirst()) }
        return digits
    }

    /// تحقّق بسيط لصيغة دولية E.164
    private func isValid(_ phone: String) -> Bool {
        let pattern = #"^\+[1-9]\d{7,14}$"#
        return phone.range(of: pattern, options: .regularExpression) != nil
    }
}
