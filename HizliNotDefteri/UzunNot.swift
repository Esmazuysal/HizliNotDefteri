import Foundation  //Uzun Not Modeli
// Hem ana uygulama hem widget bu modeli kullanır
struct UzunNot: Identifiable, Codable {
    var id: UUID = UUID()
    var icerik: String
    var tarih: Date
}
