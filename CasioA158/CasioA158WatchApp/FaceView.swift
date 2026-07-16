import SwiftUI
import WatchKit

// Colores del A158WA-1 (idénticos a art/casio-face.mjs)
enum CasioColor {
    static let plate = Color(hex: 0x0A0D13)
    static let plateSheen = Color(hex: 0x161B26)
    static let ring = Color(hex: 0x41678C)
    static let ringDark = Color(hex: 0x28425E)
    static let ringLight = Color(hex: 0x5A83A8)
    static let white = Color(hex: 0xE9EAE8)
    static let gold = Color(hex: 0xCDA43C)
    static let redDash = Color(hex: 0x7C2230)
    static let lcd = Color(hex: 0xC6CABB)
    static let lcdDark = Color(hex: 0xB4B8A9)
    static let seg = Color(hex: 0x181D1B)
    static let wrRed = Color(hex: 0x9E2832)
    static let wrBox = Color(hex: 0x33608E)
    static let wrBoxDark = Color(hex: 0x264A70)
    static let backlight = Color(hex: 0x7FE3C8)
}

extension Color {
    init(hex: UInt32) {
        self.init(red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255)
    }
}

struct FaceView: View {
    var settings = FaceSettings()
    @State private var backlightOn = false
    @State private var showSettings = false
    @Environment(\.isLuminanceReduced) private var isLuminanceReduced

    // Espacio de diseño: 410 x 502 (se escala a la pantalla de cada Watch)
    private let designSize = CGSize(width: 410, height: 502)

    var body: some View {
        NavigationView {
            GeometryReader { geo in
                TimelineView(.periodic(from: .now, by: 1)) { context in
                    faceContent(date: context.date)
                }
                .frame(width: designSize.width, height: designSize.height)
                .scaleEffect(x: geo.size.width / designSize.width,
                             y: geo.size.height / designSize.height,
                             anchor: .topLeading)
            }
            .ignoresSafeArea()
            .onTapGesture { triggerBacklight() }
            .onLongPressGesture(minimumDuration: 0.6) { showSettings = true }
            .sheet(isPresented: $showSettings) { SettingsView() }
            .navigationBarHidden(true)
        }
    }

    private func triggerBacklight() {
        guard !isLuminanceReduced else { return }
        withAnimation(.easeIn(duration: 0.12)) { backlightOn = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation(.easeOut(duration: 0.5)) { backlightOn = false }
        }
    }

    // MARK: - Cara completa

    @ViewBuilder
    private func faceContent(date: Date) -> some View {
        let cal = Calendar.current
        let hour = cal.component(.hour, from: date)
        let minute = cal.component(.minute, from: date)
        let second = cal.component(.second, from: date)
        let isPM = hour >= 12

        let hourText: String = {
            if settings.use24h { return String(format: "%02d", hour) }
            var h = hour % 12
            if h == 0 { h = 12 }
            return String(format: "%2d", h)
        }()
        let minuteText = String(format: "%02d", minute)
        let secondText = String(format: "%02d", second)
        let colonVisible = !settings.blinkColon || isLuminanceReduced
            || backlightOn || second % 2 == 0

        let centerText = SlotText.text(for: settings.slotCenter, date: date,
                                       language: settings.dayLanguage,
                                       tz2Offset: settings.tz2Offset)
        let rightText = SlotText.text(for: settings.slotRight, date: date,
                                      language: settings.dayLanguage,
                                      tz2Offset: settings.tz2Offset)

        ZStack(alignment: .topLeading) {
            // Placa
            RadialGradient(colors: [CasioColor.plateSheen, CasioColor.plate, Color(hex: 0x06080C)],
                           center: UnitPoint(x: 0.3, y: 0.12),
                           startRadius: 0, endRadius: 560)

            // Anillo azul acero
            RoundedRectangle(cornerRadius: 58)
                .strokeBorder(LinearGradient(colors: [CasioColor.ringLight, CasioColor.ring, CasioColor.ringDark],
                                             startPoint: .topLeading, endPoint: .bottomTrailing),
                              lineWidth: 11)
                .frame(width: 384, height: 476)
                .offset(x: 13, y: 13)
            RoundedRectangle(cornerRadius: 52)
                .strokeBorder(Color(hex: 0x0D1420).opacity(0.8), lineWidth: 2)
                .frame(width: 371, height: 463)
                .offset(x: 19.5, y: 19.5)

            brandingTexts
            lcdWindow
            lcdContent(hourText: hourText, minuteText: minuteText, secondText: secondText,
                       colonVisible: colonVisible, isPM: isPM,
                       centerText: centerText, rightText: rightText)
            bottomRow
        }
    }

    // MARK: - Textos impresos de la placa

    private var brandingTexts: some View {
        ZStack(alignment: .topLeading) {
            Text("CASIO")
                .font(.system(size: 30, weight: .heavy))
                .kerning(0.5)
                .foregroundColor(CasioColor.white)
                .offset(x: 64, y: 30)
            Text("ALARM CHRONO")
                .font(.system(size: 19.5, weight: .heavy))
                .kerning(1.6)
                .foregroundColor(CasioColor.gold)
                .frame(width: 300, alignment: .trailing)
                .offset(x: 52, y: 36)
            Rectangle().fill(CasioColor.white.opacity(0.95))
                .frame(width: 338, height: 2.4)
                .offset(x: 36, y: 63)

            Rectangle().fill(CasioColor.redDash)
                .frame(width: 26, height: 9).offset(x: 56, y: 76)
            Text("LIGHT/LAP·RESET")
                .font(.system(size: 13, weight: .bold)).kerning(1.1)
                .foregroundColor(CasioColor.white)
                .offset(x: 92, y: 74)
            Rectangle().fill(CasioColor.redDash)
                .frame(width: 26, height: 9).offset(x: 56, y: 98)
            Text("MODE")
                .font(.system(size: 13, weight: .bold)).kerning(1.1)
                .foregroundColor(CasioColor.white)
                .offset(x: 92, y: 96)
            Text("Lithium")
                .font(.system(size: 16.5, weight: .bold))
                .italic()
                .foregroundColor(CasioColor.gold)
                .frame(width: 300, alignment: .trailing)
                .offset(x: 52, y: 70)
            Text("START·STOP/12·24H")
                .font(.system(size: 13, weight: .bold)).kerning(1.1)
                .foregroundColor(CasioColor.white)
                .frame(width: 300, alignment: .trailing)
                .offset(x: 22, y: 96)
            Rectangle().fill(CasioColor.redDash)
                .frame(width: 26, height: 9).offset(x: 330, y: 98)
        }
    }

    // MARK: - Ventana LCD

    private var lcdWindow: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 24)
                .strokeBorder(CasioColor.white.opacity(0.92), lineWidth: 2.4)
                .frame(width: 350, height: 244)
                .offset(x: 30, y: 122)
            RoundedRectangle(cornerRadius: 16)
                .fill(LinearGradient(colors: [CasioColor.lcdDark, CasioColor.lcd,
                                              CasioColor.lcd, CasioColor.lcdDark],
                                     startPoint: .top, endPoint: UnitPoint(x: 0.25, y: 1)))
                .frame(width: 332, height: 226)
                .offset(x: 39, y: 131)
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.black.opacity(0.10))
                .frame(width: 332, height: 10)
                .offset(x: 39, y: 131)
            if backlightOn {
                RoundedRectangle(cornerRadius: 16)
                    .fill(RadialGradient(colors: [CasioColor.backlight.opacity(0.95),
                                                  CasioColor.backlight.opacity(0.72),
                                                  CasioColor.backlight.opacity(0.45)],
                                         center: .center, startRadius: 0, endRadius: 240))
                    .opacity(0.85)
                    .frame(width: 332, height: 226)
                    .offset(x: 39, y: 131)
                    .transition(.opacity)
            }
        }
    }

    // MARK: - Contenido del LCD

    @ViewBuilder
    private func lcdContent(hourText: String, minuteText: String, secondText: String,
                            colonVisible: Bool, isPM: Bool,
                            centerText: String, rightText: String) -> some View {
        let seg = CasioColor.seg
        let center2 = centerText.padded2
        let right2 = rightText.padded2

        ZStack(alignment: .topLeading) {
            if settings.showSignal { signalIcon }
            if settings.showBell { bellIcon }
            if !settings.use24h && isPM {
                Text("PM")
                    .font(.system(size: 26, weight: .heavy)).kerning(1)
                    .foregroundColor(seg).opacity(0.9)
                    .offset(x: 52, y: 192)
            }

            // Slot central (día de la semana en el original)
            SegmentCell(char: center2[0], kind: .fourteen, origin: CGPoint(x: 160, y: 148),
                        cellWidth: 36, cellHeight: 52, thickness: 8.5, gap: 1.1, color: seg)
            SegmentCell(char: center2[1], kind: .fourteen, origin: CGPoint(x: 206, y: 148),
                        cellWidth: 36, cellHeight: 52, thickness: 8.5, gap: 1.1, color: seg)

            // Slot derecho (fecha en el original; siempre numérico → 7 segmentos)
            SegmentCell(char: right2[0], kind: .seven, origin: CGPoint(x: 288, y: 148),
                        cellWidth: 36, cellHeight: 52, thickness: 8.5, gap: 1.1, color: seg)
            SegmentCell(char: right2[1], kind: .seven, origin: CGPoint(x: 330, y: 148),
                        cellWidth: 36, cellHeight: 52, thickness: 8.5, gap: 1.1, color: seg)

            // Hora principal
            SegmentCell(char: hourText.padded2[0], kind: .seven, origin: CGPoint(x: 51, y: 226),
                        cellWidth: 48, cellHeight: 106, thickness: 14, gap: 1.4, color: seg)
            SegmentCell(char: hourText.padded2[1], kind: .seven, origin: CGPoint(x: 108, y: 226),
                        cellWidth: 48, cellHeight: 106, thickness: 14, gap: 1.4, color: seg)
            if colonVisible {
                Rectangle().fill(seg).frame(width: 13, height: 13).offset(x: 161.5, y: 252)
                Rectangle().fill(seg).frame(width: 13, height: 13).offset(x: 161.5, y: 292)
            }
            SegmentCell(char: minuteText.padded2[0], kind: .seven, origin: CGPoint(x: 180, y: 226),
                        cellWidth: 48, cellHeight: 106, thickness: 14, gap: 1.4, color: seg)
            SegmentCell(char: minuteText.padded2[1], kind: .seven, origin: CGPoint(x: 237, y: 226),
                        cellWidth: 48, cellHeight: 106, thickness: 14, gap: 1.4, color: seg)

            // Segundos (ocultos en pantalla siempre activa para no mostrar datos viejos)
            if !isLuminanceReduced {
                SegmentCell(char: secondText.padded2[0], kind: .seven, origin: CGPoint(x: 293, y: 268),
                            cellWidth: 30, cellHeight: 64, thickness: 9, gap: 1.1, color: seg)
                SegmentCell(char: secondText.padded2[1], kind: .seven, origin: CGPoint(x: 328, y: 268),
                            cellWidth: 30, cellHeight: 64, thickness: 9, gap: 1.1, color: seg)
            }
        }
    }

    private var signalIcon: some View {
        ZStack(alignment: .topLeading) {
            // Semicírculo sólido
            Path { p in
                p.move(to: CGPoint(x: 57, y: 160))
                p.addArc(center: CGPoint(x: 57, y: 171.5), radius: 11.5,
                         startAngle: .degrees(-90), endAngle: .degrees(90), clockwise: false)
                p.closeSubpath()
            }
            .fill(CasioColor.seg)
            // Arcos
            ForEach(0..<4, id: \.self) { i in
                let x = 66.0 + Double(i) * 8.5
                let r = 10.0 + Double(i) * 1.2
                Path { p in
                    p.move(to: CGPoint(x: x, y: 171.5 - r))
                    p.addArc(center: CGPoint(x: x, y: 171.5), radius: r,
                             startAngle: .degrees(-90), endAngle: .degrees(90), clockwise: false)
                }
                .stroke(CasioColor.seg, lineWidth: 4)
            }
        }
        .opacity(0.9)
    }

    private var bellIcon: some View {
        ZStack(alignment: .topLeading) {
            Rectangle().fill(CasioColor.seg)
                .frame(width: 5, height: 6).offset(x: 123.5, y: 146)
            Path { p in
                p.move(to: CGPoint(x: 126, y: 151))
                p.addCurve(to: CGPoint(x: 113.5, y: 166),
                           control1: CGPoint(x: 117, y: 151), control2: CGPoint(x: 113.5, y: 158))
                p.addLine(to: CGPoint(x: 113.5, y: 172))
                p.addLine(to: CGPoint(x: 109, y: 178))
                p.addLine(to: CGPoint(x: 143, y: 178))
                p.addLine(to: CGPoint(x: 138.5, y: 172))
                p.addLine(to: CGPoint(x: 138.5, y: 166))
                p.addCurve(to: CGPoint(x: 126, y: 151),
                           control1: CGPoint(x: 138.5, y: 158), control2: CGPoint(x: 135, y: 151))
            }
            .stroke(CasioColor.seg, style: StrokeStyle(lineWidth: 4.4, lineJoin: .round))
            Circle().fill(CasioColor.seg)
                .frame(width: 6.8, height: 6.8).offset(x: 122.6, y: 179.1)
        }
        .opacity(0.9)
    }

    // MARK: - Fila inferior

    private var bottomRow: some View {
        ZStack(alignment: .topLeading) {
            Rectangle().fill(CasioColor.white.opacity(0.95))
                .frame(width: 338, height: 2.4)
                .offset(x: 36, y: 384)
            RoundedRectangle(cornerRadius: 3)
                .fill(LinearGradient(colors: [CasioColor.wrBox, CasioColor.wrBoxDark],
                                     startPoint: .top, endPoint: .bottom))
                .frame(width: 212, height: 40)
                .offset(x: 58, y: 402)
            Text("WATER RESIST")
                .font(.system(size: 19, weight: .heavy)).kerning(2.4)
                .foregroundColor(CasioColor.gold)
                .frame(width: 212, alignment: .center)
                .offset(x: 58, y: 409)
            // Escudo WR
            Path { p in
                p.move(to: CGPoint(x: 302, y: 401))
                p.addLine(to: CGPoint(x: 352, y: 401))
                p.addLine(to: CGPoint(x: 364, y: 413))
                p.addLine(to: CGPoint(x: 362, y: 434))
                p.addLine(to: CGPoint(x: 348, y: 445))
                p.addLine(to: CGPoint(x: 306, y: 445))
                p.addLine(to: CGPoint(x: 292, y: 434))
                p.addLine(to: CGPoint(x: 290, y: 413))
                p.closeSubpath()
            }
            .fill(CasioColor.plate)
            Path { p in
                p.move(to: CGPoint(x: 302, y: 401))
                p.addLine(to: CGPoint(x: 352, y: 401))
                p.addLine(to: CGPoint(x: 364, y: 413))
                p.addLine(to: CGPoint(x: 362, y: 434))
                p.addLine(to: CGPoint(x: 348, y: 445))
                p.addLine(to: CGPoint(x: 306, y: 445))
                p.addLine(to: CGPoint(x: 292, y: 434))
                p.addLine(to: CGPoint(x: 290, y: 413))
                p.closeSubpath()
            }
            .stroke(CasioColor.wrRed, style: StrokeStyle(lineWidth: 5, lineJoin: .round))
            Text("WR")
                .font(.system(size: 25, weight: .black))
                .italic()
                .foregroundColor(CasioColor.wrRed)
                .frame(width: 74, alignment: .center)
                .offset(x: 290, y: 410)
        }
    }
}

private extension String {
    /// Siempre dos caracteres (recorta o rellena con espacios).
    var padded2: [Character] {
        let padded = self.count >= 2 ? String(self.prefix(2)) : String(repeating: " ", count: 2 - self.count) + self
        return Array(padded)
    }
}

#Preview {
    FaceView()
}
