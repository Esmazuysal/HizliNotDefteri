import WidgetKit
import SwiftUI

let widgetAppGroupID = "group.com.esma.hizlinotdefteri"

//Veri Okuma
func kisaNotiOku() -> String {
    UserDefaults(suiteName: widgetAppGroupID)?.string(forKey: "kisaNot") ?? "Henüz not yok"
}

func uzunNotlariOku() -> [UzunNot] {
    guard let container = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: widgetAppGroupID) else { return [] }
    let dosya = container.appendingPathComponent("uzunNotlar.json")
    if let data = try? Data(contentsOf: dosya),
       let notlar = try? JSONDecoder().decode([UzunNot].self, from: data) {
        return notlar
    }
    return []
}

//Timeline & Provider
struct NotEntry: TimelineEntry {
    let date: Date
    let kisaNot: String
    let uzunNotlar: [UzunNot]
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> NotEntry {
        NotEntry(date: Date(), kisaNot: "Notunuz burada...", uzunNotlar: [])
    }
    func getSnapshot(in context: Context, completion: @escaping (NotEntry) -> Void) {
        completion(NotEntry(date: Date(), kisaNot: kisaNotiOku(), uzunNotlar: uzunNotlariOku()))
    }
    func getTimeline(in context: Context, completion: @escaping (Timeline<NotEntry>) -> Void) {
        // Güncel verileri alıyor
        let entry = NotEntry(
            date: Date(),
            kisaNot: kisaNotiOku(),
            uzunNotlar: uzunNotlariOku()
        )
        
        let timeline = Timeline(entries: [entry], policy: .never)
        
        completion(timeline)
    }}

//Widget Görünümü
struct NotWidgetEntryView: View {
    var entry: Provider.Entry
    @Environment(\.widgetFamily) var family

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "FFFFFF"), Color(hex: "F1F5F9")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            VStack {
                HStack {
                    Circle()
                        .fill(Color(hex: "7C3AED").opacity(0.1))
                        .frame(width: 80)
                        .blur(radius: 20)
                        .offset(x: -20, y: -20)
                    Spacer()
                }
                Spacer()
            }

            switch family {
            case .systemSmall:
                kucukWidget
            case .systemMedium:
                ortaWidget
            default:
                kucukWidget
            }
        }
    }

    //Küçük Widget
    var kucukWidget: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 4) {
                Image(systemName: "bolt.fill")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(Color(hex: "7C3AED"))
                Text("HIZLI NOT")
                    .font(.system(size: 10, weight: .heavy))
                    .foregroundColor(Color(hex: "7C3AED"))
                Spacer()
            }

            RoundedRectangle(cornerRadius: 1)
                .fill(Color(hex: "7C3AED").opacity(0.2))
                .frame(height: 1.5)

            Text(entry.kisaNot)
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(Color(hex: "1E293B"))
                .lineLimit(4)

            Spacer()

            Text(entry.date, style: .time)
                .font(.system(size: 8, weight: .bold))
                .foregroundColor(Color(hex: "94A3B8"))
        }
        .padding(14)
    }

    //Orta Widget
    var ortaWidget: some View {
        HStack(alignment: .top, spacing: 0) {

            // SOL: Kısa Not
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 4) {
                    Image(systemName: "bolt.circle.fill")
                        .font(.system(size: 12))
                        .foregroundColor(Color(hex: "7C3AED"))
                    Text("KISA NOT")
                        .font(.system(size: 9, weight: .black))
                        .foregroundColor(Color(hex: "7C3AED"))
                }

                Text(entry.kisaNot)
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundColor(Color(hex: "1E293B"))
                    .lineLimit(4)

                Spacer()

                Text("Son güncelleme: \(entry.date.formatted(date: .omitted, time: .shortened))")
                    .font(.system(size: 8))
                    .foregroundColor(Color(hex: "94A3B8"))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)

            // Dikey ayraç
            Rectangle()
                .fill(LinearGradient(
                    colors: [Color.clear, Color(hex: "7C3AED").opacity(0.2), Color.clear],
                    startPoint: .top,
                    endPoint: .bottom
                ))
                .frame(width: 1.5)
                .padding(.vertical, 12)

            // SAĞ: Uzun Notlar
            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: "note.text")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(Color(hex: "94A3B8"))

                VStack(alignment: .leading, spacing: 6) {
                    if entry.uzunNotlar.isEmpty {
                        Text("Not bulunamadı")
                            .font(.system(size: 11))
                            .foregroundColor(Color(hex: "94A3B8"))
                    } else {
                        ForEach(entry.uzunNotlar.prefix(3)) { not in
                            // İlk kelime(ler)i al, max 14 karakter
                            let ozet = String(not.icerik.prefix(14)).trimmingCharacters(in: .whitespaces)
                            let etiket = not.icerik.count > 14 ? ozet + "…" : ozet

                            Text(etiket)
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundColor(Color(hex: "5B21B6"))
                                .lineLimit(1)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(Color(hex: "7C3AED").opacity(0.08))
                                .overlay(
                                    Capsule()
                                        .stroke(Color(hex: "7C3AED").opacity(0.2), lineWidth: 1)
                                )
                                .clipShape(Capsule())
                        }
                    }
                }

                Spacer()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
        }
    }
}

//Widget Tanımı
@main
struct NotWidget: Widget {
    let kind: String = "NotWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            NotWidgetEntryView(entry: entry)
                .containerBackground(Color(hex: "F8FAFC"), for: .widget)
        }
        .configurationDisplayName("Hızlı Not")
        .description("Notlarınızı modern bir görünümle takip edin.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

//Hex Renk Uzantısı
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default: (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: Double(a) / 255)
    }
}
