import SwiftUI
import WidgetKit


let appGroupID = "group.com.esma.hizlinotdefteri"

struct ContentView: View {

    @AppStorage("kisaNot", store: UserDefaults(suiteName: appGroupID))
    var kisaNot: String = ""
    
    @State private var uzunNotlar: [UzunNot] = []
    @State private var yeniUzunNot: String = ""
    @State private var secilenSekme: Int = 0
    
    var body: some View {
        ZStack {
            //Arka Plan
            LinearGradient(
                colors: [Color(hex: "F8FAFC"), Color(hex: "E2E8F0"), Color(hex: "F1F5F9")],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack {
                Circle()
                    .fill(Color(hex: "A78BFA").opacity(0.15))
                    .frame(width: 300)
                    .blur(radius: 80)
                    .offset(x: -100, y: -100)
                Spacer()
                Circle()
                    .fill(Color(hex: "60A5FA").opacity(0.15))
                    .frame(width: 300)
                    .blur(radius: 80)
                    .offset(x: 100, y: 100)
            }
            
            VStack(spacing: 0) {
                //Üst Başlık
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Hızlı Not")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundColor(Color(hex: "1E293B"))
                        Text("Defteri")
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundColor(Color(hex: "7C3AED"))
                    }
                    Spacer()
                    
                    //Profil/İkon Alanı
                    ZStack {
                        BlurView(style: .systemUltraThinMaterialLight)
                            .frame(width: 54, height: 54)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Color.white.opacity(0.5), lineWidth: 1))
                        
                        Image(systemName: "note.text")
                            .font(.system(size: 24))
                            .foregroundColor(Color(hex: "7C3AED"))
                    }
                    .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)
                .padding(.bottom, 24)
                
                //Sekme Seçici
                HStack(spacing: 8) {
                    SekmeButonu(
                        baslik: "Kısa Not",
                        ikon: "bolt.fill",
                        secili: secilenSekme == 0,
                        renk: Color(hex: "7C3AED")
                    ) { withAnimation(.spring()) { secilenSekme = 0 } }
                    
                    SekmeButonu(
                        baslik: "Uzun Notlar",
                        ikon: "doc.text.fill",
                        secili: secilenSekme == 1,
                        renk: Color(hex: "7C3AED")
                    ) { withAnimation(.spring()) { secilenSekme = 1 } }
                }
                .padding(6)
                .background(BlurView(style: .systemUltraThinMaterialLight).opacity(0.8))
                .cornerRadius(16)
                .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.white.opacity(0.5), lineWidth: 1))
                .padding(.horizontal, 24)
                .padding(.bottom, 25)
                
                // İçerik
                if secilenSekme == 0 {
                    kisaNotEkrani
                        .transition(.move(edge: .leading).combined(with: .opacity))
                } else {
                    uzunNotlarEkrani
                        .transition(.move(edge: .trailing).combined(with: .opacity))
                }
            }
        }
        .onAppear { uzunNotlariYukle() }
    }
    
    //Kısa Not Ekranı
    var kisaNotEkrani: some View {
        VStack(spacing: 20) {
            VStack(alignment: .leading, spacing: 15) {
                HStack {
                    Image(systemName: "bolt.circle.fill")
                        .foregroundColor(Color(hex: "7C3AED"))
                    Text("Widget Canlı Yayını")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color(hex: "475569"))
                    Spacer()
                    Circle()
                        .fill(Color.green)
                        .frame(width: 6, height: 6)
                    Text("Senkronize")
                        .font(.system(size: 11))
                        .foregroundColor(Color(hex: "94A3B8"))
                }
                
                TextEditor(text: $kisaNot)
                    .frame(minHeight: 220)
                    .scrollContentBackground(.hidden)
                    .foregroundColor(Color(hex: "1E293B"))
                    .font(.system(size: 17, weight: .regular, design: .rounded))
                    .onChange(of: kisaNot) {
                        //reloadAllTimeLines
                        WidgetCenter.shared.reloadAllTimelines()
                    }            }
            .padding(24)
            .background(BlurView(style: .systemUltraThinMaterialLight))
            .cornerRadius(28)
            .overlay(
                RoundedRectangle(cornerRadius: 28)
                    .stroke(LinearGradient(colors: [.white.opacity(0.6), .white.opacity(0.2)], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1.5)
            )
            .shadow(color: Color.black.opacity(0.05), radius: 20, x: 0, y: 10)
            .padding(.horizontal, 24)
            
            Spacer()
        }
    }
    
    //Uzun Notlar Ekranı
    var uzunNotlarEkrani: some View {
        VStack(spacing: 20) {
            // Yeni Not Girişi
            VStack(spacing: 12) {
                TextEditor(text: $yeniUzunNot)
                    .frame(height: 100)
                    .scrollContentBackground(.hidden)
                    .background(Color.black.opacity(0.03))
                    .cornerRadius(12)
                    .foregroundColor(Color(hex: "1E293B"))
                
                Button(action: uzunNotuKaydet) {
                    Text("Notu Ekle")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            LinearGradient(colors: [Color(hex: "7C3AED"), Color(hex: "A78BFA")], startPoint: .leading, endPoint: .trailing)
                        )
                        .cornerRadius(14)
                        .shadow(color: Color(hex: "7C3AED").opacity(0.3), radius: 10, y: 5)
                }
            }
            .padding(20)
            .background(BlurView(style: .systemUltraThinMaterialLight))
            .cornerRadius(24)
            .overlay(RoundedRectangle(cornerRadius: 24).stroke(Color.white.opacity(0.6), lineWidth: 1))
            .padding(.horizontal, 24)
            
            // Liste
            ScrollView(showsIndicators: false) {
                VStack(spacing: 12) {
                    ForEach(uzunNotlar) { not in
                        HStack {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(not.icerik)
                                    .font(.system(size: 15))
                                    .foregroundColor(Color(hex: "1E293B"))
                                    .lineLimit(2)
                                Text(not.tarih.formatted(date: .abbreviated, time: .shortened))
                                    .font(.system(size: 11))
                                    .foregroundColor(Color(hex: "94A3B8"))
                            }
                            Spacer()
                            Button(action: { notiSilByID(not.id) }) {
                                Image(systemName: "trash.fill")
                                    .font(.system(size: 14))
                                    .foregroundColor(Color(hex: "EF4444").opacity(0.7))
                                    .padding(10)
                                    .background(Color.red.opacity(0.05))
                                    .clipShape(Circle())
                            }
                        }
                        .padding(18)
                        .background(BlurView(style: .systemUltraThinMaterialLight).opacity(0.5))
                        .cornerRadius(20)
                        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.white.opacity(0.4), lineWidth: 1))
                    }
                }
                .padding(.horizontal, 24)
            }
        }
    }
    
    //Yardımcı Fonksiyonlar
    
    // App Group içindeki JSON dosya yolunu döndürür
    func dosyaYolu() -> URL {
        let container = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: appGroupID)!
        return container.appendingPathComponent("uzunNotlar.json")
    }
    
    // Yeni notu ekler, kaydeder ve widget’ı günceller
    func uzunNotuKaydet() {
        guard !yeniUzunNot.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        uzunNotlar.insert(UzunNot(icerik: yeniUzunNot, tarih: Date()), at: 0)
        yeniUzunNot = ""
        notlariDosyayaYaz()
        WidgetCenter.shared.reloadAllTimelines()
    }
    
    // Notları JSON olarak dosyaya yazar
    func notlariDosyayaYaz() {
        if let data = try? JSONEncoder().encode(uzunNotlar) {
            try? data.write(to: dosyaYolu())
        }
    }
    
    // Notları dosyadan yükler
    func uzunNotlariYukle() {
        if let data = try? Data(contentsOf: dosyaYolu()),
           let yuklenen = try? JSONDecoder().decode([UzunNot].self, from: data) {
            uzunNotlar = yuklenen
        }
    }
    
    // ID’ye göre notu siler ve günceller
    func notiSilByID(_ id: UUID) {
        uzunNotlar.removeAll { $0.id == id }
        notlariDosyayaYaz()
        WidgetCenter.shared.reloadAllTimelines()
    }
}

//BlurView
struct BlurView: UIViewRepresentable {
    var style: UIBlurEffect.Style
    func makeUIView(context: Context) -> UIVisualEffectView {
        return UIVisualEffectView(effect: UIBlurEffect(style: style))
    }
    func updateUIView(_ uiView: UIVisualEffectView, context: Context) {}
}

//Sekme Butonu
struct SekmeButonu: View {
    let baslik: String
    let ikon: String
    let secili: Bool
    let renk: Color
    let aksiyon: () -> Void
    
    var body: some View {
        Button(action: aksiyon) {
            HStack(spacing: 6) {
                Image(systemName: ikon)
                    .font(.system(size: 14, weight: .bold))
                Text(baslik)
                    .font(.system(size: 14, weight: .bold))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(secili ? renk : Color.clear)
            .foregroundColor(secili ? .white : Color(hex: "64748B"))
            .cornerRadius(12)
            .shadow(color: secili ? renk.opacity(0.3) : .clear, radius: 8, y: 4)
        }
    }
}

//Renk Uzantısı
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
