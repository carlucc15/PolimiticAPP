import Foundation
import SwiftUI
import Combine
import UIKit

// MARK: - Sfondo Solo Blu PoliMi (senza logo in trasparenza, per Login e Tutorial)
public struct PoliMiSolidBlueBackground: View {
    @Environment(\.colorScheme) private var colorScheme
    
    public init() {}
    
    public var body: some View {
        LinearGradient(
            colors: colorScheme == .dark
                ? [
                    Color(red: 0.02, green: 0.13, blue: 0.30),
                    Color(red: 0.00, green: 0.16, blue: 0.36),
                    Color(red: 0.04, green: 0.22, blue: 0.46)
                ]
                : [
                    Color(red: 0.06, green: 0.24, blue: 0.52),
                    Color(red: 0.01, green: 0.16, blue: 0.38),
                    Color(red: 0.09, green: 0.30, blue: 0.60)
                ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
}

// MARK: - Sfondo Condiviso "POLI Mitiche" Blu PoliMi (Visibile sia in Tema Chiaro che Scuro)
public struct PoliMiPageBackground: View {
    @Environment(\.colorScheme) private var colorScheme
    
    public init() {}
    
    public var body: some View {
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height) * 0.88
            
            ZStack {
                // Gradiente Blu PoliMi intenso ed elegante, calibrato sia per tema Chiaro sia per tema Scuro
                LinearGradient(
                    colors: colorScheme == .dark
                        ? [
                            Color(red: 0.02, green: 0.13, blue: 0.30),
                            Color(red: 0.00, green: 0.16, blue: 0.36),
                            Color(red: 0.04, green: 0.22, blue: 0.46)
                        ]
                        : [
                            Color(red: 0.10, green: 0.32, blue: 0.62),
                            Color(red: 0.02, green: 0.20, blue: 0.44),
                            Color(red: 0.14, green: 0.38, blue: 0.70)
                        ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                
                // Logo "POLI Mitiche" centrato e ben visibile, sfumato sui bordi nel blu
                Image("TeamLogo")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: size, height: size)
                    .clipShape(Circle())
                    .opacity(colorScheme == .dark ? 0.52 : 0.46)
                    .shadow(color: Color.black.opacity(0.25), radius: 16)
                
                // Velo di trasparenza graduato per far risaltare le card senza coprire il blu e il logo
                LinearGradient(
                    colors: colorScheme == .dark
                        ? [
                            Color.black.opacity(0.25),
                            Color.clear,
                            Color.black.opacity(0.30)
                        ]
                        : [
                            Color.white.opacity(0.22),
                            Color.white.opacity(0.05),
                            Color.white.opacity(0.25)
                        ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            }
            .ignoresSafeArea()
        }
    }
}

public struct Player: Identifiable, Codable {
    public var id = UUID()
    public var number: Int
    public var name: String
    public var primaryRole: String
    public var secondaryRole: String?
    public var notes: String
    
    public var roleCategory: String {
        switch primaryRole {
        case "Playmaker": return "Playmaker"
        case "Guardia": return "Guardie"
        case "Ala Piccola", "Ala Grande": return "Ali"
        case "Centro": return "Centri"
        default: return "Altro"
        }
    }
}

public struct TacticalPlay: Identifiable {
    public var id = UUID()
    public var name: String
    public var code: String
    public var type: String
    public var description: String
    public var phases: [PlayPhase]
}

public struct PlayPhase: Identifiable {
    public var id = UUID()
    public var phaseNumber: Int
    public var title: String
    public var details: String
    public var keyTeachingPoints: [String]
}

public struct ChatMessage: Identifiable {
    public var id = UUID()
    public var isUser: Bool
    public var text: String
    public var timestamp: Date = Date()
}

// Statistiche Semplificate Giocatrice: Punti, Tiri Liberi (Segnati/Sbagliati), Rimbalzi e Falli
public struct LivePlayerStat: Identifiable, Equatable, Codable {
    public var id: UUID
    public var number: Int
    public var name: String
    public var primaryRole: String
    public var points: Int = 0
    public var freeThrowsMade: Int = 0
    public var freeThrowsMissed: Int = 0
    public var rebounds: Int = 0
    public var fouls: Int = 0
    public var gamesPlayed: Int = 0
    
    enum CodingKeys: String, CodingKey {
        case id, number, name, primaryRole, points, freeThrowsMade, freeThrowsMissed, rebounds, fouls, gamesPlayed
    }
    
    public init(
        id: UUID = UUID(),
        number: Int,
        name: String,
        primaryRole: String,
        points: Int = 0,
        freeThrowsMade: Int = 0,
        freeThrowsMissed: Int = 0,
        rebounds: Int = 0,
        fouls: Int = 0,
        gamesPlayed: Int = 0
    ) {
        self.id = id
        self.number = number
        self.name = name
        self.primaryRole = primaryRole
        self.points = points
        self.freeThrowsMade = freeThrowsMade
        self.freeThrowsMissed = freeThrowsMissed
        self.rebounds = rebounds
        self.fouls = fouls
        self.gamesPlayed = gamesPlayed
    }
    
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try c.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        self.number = try c.decode(Int.self, forKey: .number)
        self.name = try c.decode(String.self, forKey: .name)
        self.primaryRole = try c.decodeIfPresent(String.self, forKey: .primaryRole) ?? ""
        self.points = try c.decodeIfPresent(Int.self, forKey: .points) ?? 0
        self.freeThrowsMade = try c.decodeIfPresent(Int.self, forKey: .freeThrowsMade) ?? 0
        self.freeThrowsMissed = try c.decodeIfPresent(Int.self, forKey: .freeThrowsMissed) ?? 0
        self.rebounds = try c.decodeIfPresent(Int.self, forKey: .rebounds) ?? 0
        self.fouls = try c.decodeIfPresent(Int.self, forKey: .fouls) ?? 0
        self.gamesPlayed = try c.decodeIfPresent(Int.self, forKey: .gamesPlayed) ?? 0
    }
    
    public var freeThrowsAttempted: Int {
        freeThrowsMade + freeThrowsMissed
    }
    
    public var ftPercentage: Double {
        guard freeThrowsAttempted > 0 else { return 0 }
        return (Double(freeThrowsMade) / Double(freeThrowsAttempted)) * 100.0
    }
    
    public var hasActiveActivity: Bool {
        points > 0 || freeThrowsAttempted > 0 || rebounds > 0 || fouls > 0
    }
    
    public var shortName: String {
        let parts = name.split(separator: " ")
        if parts.count > 1 {
            return parts.dropFirst().joined(separator: " ")
        }
        return name
    }
    
    public static let defaultPoliMiRoster: [LivePlayerStat] = [
        LivePlayerStat(number: 1, name: "Federica Compagnino", primaryRole: "Playmaker"),
        LivePlayerStat(number: 3, name: "Eleonora Dossi", primaryRole: "Guardia"),
        LivePlayerStat(number: 8, name: "Ottavia Maurigi", primaryRole: "Guardia"),
        LivePlayerStat(number: 10, name: "Elena Fadigato", primaryRole: "Playmaker"),
        LivePlayerStat(number: 11, name: "Margherita Prati", primaryRole: "Centro"),
        LivePlayerStat(number: 14, name: "Sara Orazzo", primaryRole: "Ala Grande"),
        LivePlayerStat(number: 15, name: "Chiara Fordiani", primaryRole: "Ala Grande"),
        LivePlayerStat(number: 16, name: "Ayla Van Den Bosch", primaryRole: "Ala Grande"),
        LivePlayerStat(number: 18, name: "Alice Caliò", primaryRole: "Centro"),
        LivePlayerStat(number: 23, name: "Vittoriana Papi", primaryRole: "Ala Piccola"),
        LivePlayerStat(number: 24, name: "Matilde De Grenet", primaryRole: "Playmaker"),
        LivePlayerStat(number: 30, name: "Sophia D'Ippolito", primaryRole: "Playmaker"),
        LivePlayerStat(number: 31, name: "Nicole Rinaldi", primaryRole: "Guardia")
    ]
}

// Statistiche Coach (Bestemmie & Falli Tecnici) per Carlo Simone e Niccolò Casoli
public struct CoachStat: Identifiable, Codable, Equatable {
    public var id: String { name }
    public var name: String
    public var bestemmie: Int = 0
    public var technicalFouls: Int = 0
    
    public init(name: String, bestemmie: Int = 0, technicalFouls: Int = 0) {
        self.name = name
        self.bestemmie = bestemmie
        self.technicalFouls = technicalFouls
    }
    
    public static let defaultCoaches: [CoachStat] = [
        CoachStat(name: "Carlo Simone"),
        CoachStat(name: "Niccolò Casoli")
    ]
}

// Singola nota/commento di un Coach su una partita (riconosce automaticamente Carlo Simone o Niccolò Casoli)
public struct MatchComment: Identifiable, Codable, Equatable {
    public var id: UUID
    public var author: String
    public var text: String
    public var timestamp: String
    
    public init(id: UUID = UUID(), author: String, text: String, timestamp: String) {
        self.id = id
        self.author = author
        self.text = text
        self.timestamp = timestamp
    }
}

// Partita del Calendario CUS con le proprie statistiche salvate, risultato finale e note firmate dai coach
public struct GameMatch: Identifiable, Codable, Equatable {
    public var id: UUID
    public var opponent: String
    public var dateString: String
    public var isHome: Bool
    public var notes: String // Impianto / Indirizzo palestra
    public var matchNotes: String // Legacy note testo libero
    public var comments: [MatchComment] // Commenti firmati automaticamente dal Coach (Carlo Simone / Niccolò Casoli)
    public var polimiScore: Int?
    public var opponentScore: Int?
    public var isCompleted: Bool
    public var convocateNumbers: [Int]
    public var playerStats: [LivePlayerStat]
    public var coachStats: [CoachStat]
    
    enum CodingKeys: String, CodingKey {
        case id, opponent, dateString, isHome, notes, matchNotes, comments, polimiScore, opponentScore, isCompleted, convocateNumbers, playerStats, coachStats
    }
    
    public init(
        id: UUID = UUID(),
        opponent: String,
        dateString: String,
        isHome: Bool,
        notes: String,
        matchNotes: String = "",
        comments: [MatchComment] = [],
        polimiScore: Int? = nil,
        opponentScore: Int? = nil,
        isCompleted: Bool = false,
        convocateNumbers: [Int]? = nil,
        playerStats: [LivePlayerStat]? = nil,
        coachStats: [CoachStat]? = nil
    ) {
        self.id = id
        self.opponent = opponent
        self.dateString = dateString
        self.isHome = isHome
        self.notes = notes
        self.matchNotes = matchNotes
        self.comments = comments
        self.polimiScore = polimiScore
        self.opponentScore = opponentScore
        self.isCompleted = isCompleted
        let sortedRoster = LivePlayerStat.defaultPoliMiRoster.sorted { $0.number < $1.number }
        self.convocateNumbers = convocateNumbers ?? sortedRoster.prefix(12).map { $0.number }
        self.playerStats = playerStats ?? sortedRoster
        self.coachStats = coachStats ?? CoachStat.defaultCoaches
    }
    
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try c.decode(UUID.self, forKey: .id)
        self.opponent = try c.decode(String.self, forKey: .opponent)
        self.dateString = try c.decode(String.self, forKey: .dateString)
        self.isHome = try c.decode(Bool.self, forKey: .isHome)
        self.notes = try c.decodeIfPresent(String.self, forKey: .notes) ?? ""
        self.matchNotes = try c.decodeIfPresent(String.self, forKey: .matchNotes) ?? ""
        self.comments = try c.decodeIfPresent([MatchComment].self, forKey: .comments) ?? []
        self.polimiScore = try c.decodeIfPresent(Int.self, forKey: .polimiScore)
        self.opponentScore = try c.decodeIfPresent(Int.self, forKey: .opponentScore)
        self.isCompleted = try c.decodeIfPresent(Bool.self, forKey: .isCompleted) ?? false
        let sortedRoster = LivePlayerStat.defaultPoliMiRoster.sorted { $0.number < $1.number }
        let decodedConvocate = try c.decodeIfPresent([Int].self, forKey: .convocateNumbers) ?? sortedRoster.prefix(12).map { $0.number }
        self.convocateNumbers = decodedConvocate.map { $0 == 45 ? 31 : $0 }
        var decodedStats = try c.decodeIfPresent([LivePlayerStat].self, forKey: .playerStats) ?? sortedRoster
        for i in decodedStats.indices {
            if decodedStats[i].number == 45 && decodedStats[i].name == "Nicole Rinaldi" {
                decodedStats[i].number = 31
            }
        }
        self.playerStats = decodedStats
        self.coachStats = try c.decodeIfPresent([CoachStat].self, forKey: .coachStats) ?? CoachStat.defaultCoaches
    }
    
    public var hasFinalScore: Bool {
        polimiScore != nil && opponentScore != nil
    }
    
    // Vittoria a tavolino (20-0): non incide su gare giocate né medie statistiche
    public var isForfeitWin: Bool {
        polimiScore == 20 && opponentScore == 0
    }
    
    public var isWin: Bool? {
        guard let p = polimiScore, let o = opponentScore else { return nil }
        if p == o { return nil }
        return p > o
    }
    
    public var outcomeLabel: String {
        guard let p = polimiScore, let o = opponentScore else { return "In programma" }
        if isForfeitWin {
            return "VINTA A TAVOLINO 20-0"
        }
        if p > o {
            return "VINTA \(p)-\(o)"
        } else if p < o {
            return "PERSA \(p)-\(o)"
        } else {
            return "PAREGGIO \(p)-\(o)"
        }
    }
    
    public var totalTeamRebounds: Int {
        playerStats.reduce(0) { $0 + $1.rebounds }
    }
    
    public var totalTeamFreeThrowsMade: Int {
        playerStats.reduce(0) { $0 + $1.freeThrowsMade }
    }
    
    public var totalTeamFreeThrowsAttempted: Int {
        playerStats.reduce(0) { $0 + $1.freeThrowsAttempted }
    }
    
    public var totalTeamFouls: Int {
        playerStats.reduce(0) { $0 + $1.fouls }
    }
    
    public var hasRecordedStats: Bool {
        isCompleted || hasFinalScore || playerStats.contains(where: { $0.hasActiveActivity })
    }
    
    public var matchTitle: String {
        isHome ? "Politecnico - \(opponent)" : "\(opponent) - Politecnico"
    }
    
    public var shortDateBadge: String {
        let firstPart = dateString.components(separatedBy: " ").first ?? dateString
        let parts = firstPart.split(separator: "/")
        if parts.count >= 2 {
            return "\(parts[0])/\(parts[1])"
        }
        return firstPart
    }
    
    public static let defaultCalendarMatches: [GameMatch] = [
        GameMatch(
            opponent: "Humanitas",
            dateString: "23/11/2026 • 21:30",
            isHome: true,
            notes: "C.S. Crespi - Via Carlo Valvassori Peroni, 48, Milano"
        ),
        GameMatch(
            opponent: "Bicocca",
            dateString: "27/01/2027 • 18:30",
            isHome: false,
            notes: "PalaBicocca - Edificio U26, Via Raffaello Giolli, 7, Milano"
        ),
        GameMatch(
            opponent: "Cattolica",
            dateString: "01/02/2027 • 19:30",
            isHome: true,
            notes: "C.S. Crespi - Via Carlo Valvassori Peroni, 48, Milano"
        ),
        GameMatch(
            opponent: "San Raffaele",
            dateString: "11/02/2027 • 19:30",
            isHome: false,
            notes: "C.S. Crespi - Via Carlo Valvassori Peroni, 48, Milano"
        ),
        GameMatch(
            opponent: "Bicocca",
            dateString: "22/02/2027 • 19:30",
            isHome: true,
            notes: "C.S. Crespi - Via Carlo Valvassori Peroni, 48, Milano"
        ),
        GameMatch(
            opponent: "IULM",
            dateString: "04/03/2027 • 21:15",
            isHome: false,
            notes: "Pala Barona, Via Ettore Ponti 13, Milano"
        ),
        GameMatch(
            opponent: "La Statale",
            dateString: "09/03/2027 • 19:30",
            isHome: true,
            notes: "C.S. Crespi - Via Carlo Valvassori Peroni, 48, Milano"
        ),
        GameMatch(
            opponent: "Humanitas",
            dateString: "01/04/2027 • 21:30",
            isHome: false,
            notes: "Palazzetto Viaquarterio, Via Viaquarterio 1, Pieve Emanuele"
        ),
        GameMatch(
            opponent: "San Raffaele",
            dateString: "12/04/2027 • 21:30",
            isHome: true,
            notes: "C.S. Crespi - Via Carlo Valvassori Peroni, 48, Milano"
        ),
        GameMatch(
            opponent: "Cattolica",
            dateString: "19/04/2027 • 18:45",
            isHome: false,
            notes: "C.S. Rino Fenaroli, Viale Giovanni Suzzani 279, Milano"
        )
    ]
}

// Store condiviso tra Calendario Partite, Partita Live e Roster Stagionale con Cloud Automatico
public final class TeamDataStore: ObservableObject {
    public static let shared = TeamDataStore()
    
    // Endpoint Cloud dedicato e verificato (30KB+, CORS *, zero auth) per PolimiticAPP (iPhone <-> Web / Android APK)
    public static let defaultAutoCloudURL = "https://textdb.dev/api/data/polimiticapp_cus_milano_2026_v1_8f3a9c2e"
    
    @Published public var matches: [GameMatch] {
        didSet {
            saveMatches()
            if !isApplyingRemoteUpdate {
                hasPendingLocalPush = true
                pushToCloud()
            }
        }
    }
    
    @Published public var selectedLiveMatchID: UUID? {
        didSet {
            if let id = selectedLiveMatchID {
                UserDefaults.standard.set(id.uuidString, forKey: selectedMatchKey)
            }
        }
    }
    
    @Published public var isSyncing: Bool = false
    @Published public var justSynced: Bool = false
    @Published public var customAvatars: [String: String] = [:]
    private var isApplyingRemoteUpdate: Bool = false
    private var hasPendingLocalPush: Bool = false
    
    public static let defaultAvatarsCloudURL = "https://textdb.dev/api/data/polimiticapp_cus_milano_2026_avatars_v1_9c4e2b7a"
    private let matchesStorageKey = "PoliMi_CalendarMatches_v6"
    private let selectedMatchKey = "PoliMi_SelectedLiveMatchID_v6"
    private let customAvatarsStorageKey = "PoliMi_CustomAvatars_v1"
    
    public init() {
        if let data = UserDefaults.standard.data(forKey: matchesStorageKey),
           let decoded = try? JSONDecoder().decode([GameMatch].self, from: data),
           !decoded.isEmpty {
            self.matches = decoded
        } else {
            self.matches = GameMatch.defaultCalendarMatches
        }
        
        if let savedIDString = UserDefaults.standard.string(forKey: selectedMatchKey),
           let savedUUID = UUID(uuidString: savedIDString),
           self.matches.contains(where: { $0.id == savedUUID }) {
            self.selectedLiveMatchID = savedUUID
        } else {
            self.selectedLiveMatchID = self.matches.first?.id
        }
        
        if let avData = UserDefaults.standard.data(forKey: customAvatarsStorageKey),
           let decodedAv = try? JSONDecoder().decode([String: String].self, from: avData) {
            self.customAvatars = decodedAv
        }
        
        // Scarica automaticamente gli ultimi aggiornamenti all'avvio
        pullFromCloud()
        pullAvatarsFromCloud()
    }
    
    // Chiamato premendo il tasto "Sync": scarica subito i risultati aggiornati (o invia se c'è una modifica locale in coda)
    public func syncNow() {
        isSyncing = true
        if hasPendingLocalPush {
            pushToCloud(thenPull: true)
        } else {
            pullFromCloud()
        }
        pullAvatarsFromCloud()
    }
    
    // MARK: - Gestione & Cloud Sync Avatar Personalizzati (tutti gli utenti possono cambiare la propria foto)
    public func hasCustomAvatar(forKey key: String) -> Bool {
        customAvatars[key] != nil
    }
    
    public func customAvatarImage(forKey key: String) -> UIImage? {
        guard let dataUrl = customAvatars[key] else { return nil }
        let base64Str: String
        if let range = dataUrl.range(of: "base64,") {
            base64Str = String(dataUrl[range.upperBound...])
        } else {
            base64Str = dataUrl
        }
        guard let data = Data(base64Encoded: base64Str, options: .ignoreUnknownCharacters) else { return nil }
        return UIImage(data: data)
    }
    
    public func setCustomAvatar(forKey key: String, rawImageData: Data) {
        guard let original = UIImage(data: rawImageData) else { return }
        let targetSize = CGSize(width: 360, height: 360)
        let renderer = UIGraphicsImageRenderer(size: targetSize)
        let squareImg = renderer.image { ctx in
            UIColor.white.setFill()
            ctx.fill(CGRect(origin: .zero, size: targetSize))
            let scale = max(targetSize.width / original.size.width, targetSize.height / original.size.height)
            let drawW = original.size.width * scale
            let drawH = original.size.height * scale
            let drawRect = CGRect(
                x: (targetSize.width - drawW) / 2.0,
                y: (targetSize.height - drawH) / 2.0,
                width: drawW,
                height: drawH
            )
            original.draw(in: drawRect)
        }
        guard let jpegData = squareImg.jpegData(compressionQuality: 0.78) else { return }
        let dataUrl = "data:image/jpeg;base64," + jpegData.base64EncodedString()
        persistCustomAvatarChange(key: key, dataUrl: dataUrl)
    }
    
    public func removeCustomAvatar(forKey key: String) {
        persistCustomAvatarChange(key: key, dataUrl: nil)
    }
    
    private func saveCustomAvatarsLocally() {
        if let encoded = try? JSONEncoder().encode(customAvatars) {
            UserDefaults.standard.set(encoded, forKey: customAvatarsStorageKey)
        }
    }
    
    public func pullAvatarsFromCloud() {
        guard let url = URL(string: Self.defaultAvatarsCloudURL + "?t=\(Int(Date().timeIntervalSince1970))") else { return }
        var request = URLRequest(url: url)
        request.cachePolicy = .reloadIgnoringLocalCacheData
        URLSession.shared.dataTask(with: request) { data, _, error in
            guard let data = data, error == nil,
                  let remote = try? JSONDecoder().decode([String: String].self, from: data) else { return }
            DispatchQueue.main.async {
                if self.customAvatars != remote {
                    self.customAvatars = remote
                    self.saveCustomAvatarsLocally()
                }
            }
        }.resume()
    }
    
    private func persistCustomAvatarChange(key: String, dataUrl: String?) {
        if let val = dataUrl {
            customAvatars[key] = val
        } else {
            customAvatars.removeValue(forKey: key)
        }
        saveCustomAvatarsLocally()
        
        guard let getURL = URL(string: Self.defaultAvatarsCloudURL + "?t=\(Int(Date().timeIntervalSince1970))"),
              let postURL = URL(string: Self.defaultAvatarsCloudURL) else { return }
        
        var getReq = URLRequest(url: getURL)
        getReq.cachePolicy = .reloadIgnoringLocalCacheData
        
        URLSession.shared.dataTask(with: getReq) { data, _, _ in
            var merged = self.customAvatars
            if let data = data,
               let remote = try? JSONDecoder().decode([String: String].self, from: data) {
                merged = remote
                if let val = dataUrl {
                    merged[key] = val
                } else {
                    merged.removeValue(forKey: key)
                }
            }
            guard let payload = try? JSONEncoder().encode(merged) else { return }
            var postReq = URLRequest(url: postURL)
            postReq.httpMethod = "POST"
            postReq.setValue("text/plain", forHTTPHeaderField: "Content-Type")
            postReq.httpBody = payload
            URLSession.shared.dataTask(with: postReq) { _, response, error in
                DispatchQueue.main.async {
                    self.customAvatars = merged
                    self.saveCustomAvatarsLocally()
                    if let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode), error == nil {
                        self.showSyncedConfirmation()
                    }
                }
            }.resume()
        }.resume()
    }
    
    public func pushToCloud(thenPull: Bool = false) {
        guard let url = URL(string: Self.defaultAutoCloudURL),
              let payload = try? JSONEncoder().encode(matches) else {
            isSyncing = false
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("text/plain", forHTTPHeaderField: "Content-Type")
        request.httpBody = payload
        
        URLSession.shared.dataTask(with: request) { _, response, error in
            DispatchQueue.main.async {
                if let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode), error == nil {
                    self.hasPendingLocalPush = false
                    self.showSyncedConfirmation()
                }
                if thenPull {
                    self.pullFromCloud()
                } else {
                    self.isSyncing = false
                }
            }
        }.resume()
    }
    
    public func pullFromCloud() {
        guard let url = URL(string: Self.defaultAutoCloudURL) else {
            isSyncing = false
            return
        }
        
        var request = URLRequest(url: url)
        request.cachePolicy = .reloadIgnoringLocalCacheData
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                self.isSyncing = false
                guard let data = data, error == nil else { return }
                
                if let remote = try? JSONDecoder().decode([GameMatch].self, from: data), !remote.isEmpty {
                    self.isApplyingRemoteUpdate = true
                    self.matches = remote
                    if let currentID = self.selectedLiveMatchID,
                       !remote.contains(where: { $0.id == currentID }) {
                        self.selectedLiveMatchID = remote.first?.id
                    }
                    self.isApplyingRemoteUpdate = false
                    self.showSyncedConfirmation()
                } else if self.matches.contains(where: { $0.hasRecordedStats || !$0.comments.isEmpty }) || AuthManager.shared.isCoach {
                    // Il cloud è ancora vuoto: carica subito i dati locali del Coach!
                    self.pushToCloud()
                }
            }
        }.resume()
    }
    
    private func showSyncedConfirmation() {
        justSynced = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.justSynced = false
        }
    }
    
    private func saveMatches() {
        if let encoded = try? JSONEncoder().encode(matches) {
            UserDefaults.standard.set(encoded, forKey: matchesStorageKey)
        }
    }
    
    public var currentLiveMatchIndex: Int? {
        guard let id = selectedLiveMatchID else { return matches.indices.first }
        return matches.firstIndex(where: { $0.id == id }) ?? matches.indices.first
    }
    
    public var currentLiveMatch: GameMatch? {
        guard let idx = currentLiveMatchIndex else { return nil }
        return matches[idx]
    }
    
    // Aggiorna i punti segnati da una giocatrice nella partita selezionata
    public func setPointsInSelectedMatch(playerNumber: Int, points: Int) {
        guard let mIdx = currentLiveMatchIndex,
              let pIdx = matches[mIdx].playerStats.firstIndex(where: { $0.number == playerNumber }) else { return }
        matches[mIdx].playerStats[pIdx].points = max(0, points)
    }
    
    // Aggiorna una statistica (TL segnato, TL sbagliato, Rimbalzo, Fallo) nella partita selezionata
    public func adjustStatInSelectedMatch(
        playerNumber: Int,
        ftMadeDelta: Int = 0,
        ftMissedDelta: Int = 0,
        reboundDelta: Int = 0,
        foulDelta: Int = 0
    ) {
        guard let mIdx = currentLiveMatchIndex,
              let pIdx = matches[mIdx].playerStats.firstIndex(where: { $0.number == playerNumber }) else { return }
        
        if ftMadeDelta != 0 {
            let oldMade = matches[mIdx].playerStats[pIdx].freeThrowsMade
            let newMade = max(0, oldMade + ftMadeDelta)
            let actualDelta = newMade - oldMade
            matches[mIdx].playerStats[pIdx].freeThrowsMade = newMade
            matches[mIdx].playerStats[pIdx].points = max(0, matches[mIdx].playerStats[pIdx].points + actualDelta)
        }
        if ftMissedDelta != 0 {
            matches[mIdx].playerStats[pIdx].freeThrowsMissed = max(0, matches[mIdx].playerStats[pIdx].freeThrowsMissed + ftMissedDelta)
        }
        if reboundDelta != 0 {
            matches[mIdx].playerStats[pIdx].rebounds = max(0, matches[mIdx].playerStats[pIdx].rebounds + reboundDelta)
        }
        if foulDelta != 0 {
            matches[mIdx].playerStats[pIdx].fouls = min(5, max(0, matches[mIdx].playerStats[pIdx].fouls + foulDelta))
        }
    }
    
    public func markSelectedMatchCompleted() {
        guard let mIdx = currentLiveMatchIndex else { return }
        matches[mIdx].isCompleted = true
    }
    
    public func saveFinalScoreForSelectedMatch(polimiScore: Int, opponentScore: Int) {
        guard let mIdx = currentLiveMatchIndex else { return }
        matches[mIdx].polimiScore = polimiScore
        matches[mIdx].opponentScore = opponentScore
        matches[mIdx].isCompleted = true
    }
    
    // Modifica post-partita dalla sezione Calendario (per una gara specifica via matchID)
    public func updateFinalScore(matchID: UUID, polimiScore: Int, opponentScore: Int) {
        guard let mIdx = matches.firstIndex(where: { $0.id == matchID }) else { return }
        matches[mIdx].polimiScore = max(0, polimiScore)
        matches[mIdx].opponentScore = max(0, opponentScore)
        matches[mIdx].isCompleted = true
    }
    
    public func setPoints(matchID: UUID, playerNumber: Int, points: Int) {
        guard let mIdx = matches.firstIndex(where: { $0.id == matchID }),
              let pIdx = matches[mIdx].playerStats.firstIndex(where: { $0.number == playerNumber }) else { return }
        matches[mIdx].playerStats[pIdx].points = max(0, points)
    }
    
    public func adjustStat(
        matchID: UUID,
        playerNumber: Int,
        ftMadeDelta: Int = 0,
        ftMissedDelta: Int = 0,
        reboundDelta: Int = 0,
        foulDelta: Int = 0
    ) {
        guard let mIdx = matches.firstIndex(where: { $0.id == matchID }),
              let pIdx = matches[mIdx].playerStats.firstIndex(where: { $0.number == playerNumber }) else { return }
        if ftMadeDelta != 0 {
            let oldMade = matches[mIdx].playerStats[pIdx].freeThrowsMade
            let newMade = max(0, oldMade + ftMadeDelta)
            let actualDelta = newMade - oldMade
            matches[mIdx].playerStats[pIdx].freeThrowsMade = newMade
            matches[mIdx].playerStats[pIdx].points = max(0, matches[mIdx].playerStats[pIdx].points + actualDelta)
        }
        if ftMissedDelta != 0 {
            matches[mIdx].playerStats[pIdx].freeThrowsMissed = max(0, matches[mIdx].playerStats[pIdx].freeThrowsMissed + ftMissedDelta)
        }
        if reboundDelta != 0 {
            matches[mIdx].playerStats[pIdx].rebounds = max(0, matches[mIdx].playerStats[pIdx].rebounds + reboundDelta)
        }
        if foulDelta != 0 {
            matches[mIdx].playerStats[pIdx].fouls = min(5, max(0, matches[mIdx].playerStats[pIdx].fouls + foulDelta))
        }
    }
    
    public func updateMatchNotes(matchID: UUID, notesText: String) {
        guard let mIdx = matches.firstIndex(where: { $0.id == matchID }) else { return }
        matches[mIdx].matchNotes = notesText
    }
    
    public func addMatchComment(matchID: UUID, author: String, text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              let mIdx = matches.firstIndex(where: { $0.id == matchID }) else { return }
        let formatter = DateFormatter()
        formatter.dateFormat = "dd/MM • HH:mm"
        let comment = MatchComment(author: author, text: trimmed, timestamp: formatter.string(from: Date()))
        matches[mIdx].comments.append(comment)
    }
    
    public func deleteMatchComment(matchID: UUID, commentID: UUID) {
        guard let mIdx = matches.firstIndex(where: { $0.id == matchID }) else { return }
        matches[mIdx].comments.removeAll { $0.id == commentID }
    }
    
    public func resetSelectedMatchStats() {
        guard let mIdx = currentLiveMatchIndex else { return }
        matches[mIdx].isCompleted = false
        matches[mIdx].polimiScore = nil
        matches[mIdx].opponentScore = nil
        for i in matches[mIdx].playerStats.indices {
            matches[mIdx].playerStats[i].freeThrowsMade = 0
            matches[mIdx].playerStats[i].freeThrowsMissed = 0
            matches[mIdx].playerStats[i].rebounds = 0
            matches[mIdx].playerStats[i].fouls = 0
        }
    }
    
    public func updateConvocateForSelectedMatch(_ numbers: [Int]) {
        guard let mIdx = currentLiveMatchIndex else { return }
        matches[mIdx].convocateNumbers = numbers.sorted()
    }
    
    // Calcola automaticamente le statistiche dell'intera stagione per una giocatrice sommando tutte le partite in calendario
    public func totalStats(forPlayerNumber number: Int) -> LivePlayerStat {
        let base = LivePlayerStat.defaultPoliMiRoster.first(where: { $0.number == number })
            ?? LivePlayerStat(number: number, name: "Giocatrice #\(number)", primaryRole: "")
        
        var seasonTotal = base
        for match in matches {
            if match.isForfeitWin { continue } // Partita vinta 20-0 a tavolino: statistiche invariate
            if let pStat = match.playerStats.first(where: { $0.number == number }) {
                seasonTotal.points += pStat.points
                seasonTotal.freeThrowsMade += pStat.freeThrowsMade
                seasonTotal.freeThrowsMissed += pStat.freeThrowsMissed
                seasonTotal.rebounds += pStat.rebounds
                seasonTotal.fouls += pStat.fouls
                if pStat.hasActiveActivity || (match.isCompleted && match.convocateNumbers.contains(number)) {
                    seasonTotal.gamesPlayed += 1
                }
            }
        }
        return seasonTotal
    }
    
    // Restituisce lo storico partita per partita di una giocatrice per le gare in calendario
    public func matchBreakdown(forPlayerNumber number: Int) -> [(match: GameMatch, stat: LivePlayerStat)] {
        var result: [(match: GameMatch, stat: LivePlayerStat)] = []
        for match in matches {
            if match.isForfeitWin { continue } // Esclude le vittorie 20-0 a tavolino dalle stats individuali
            if let pStat = match.playerStats.first(where: { $0.number == number }),
               (pStat.hasActiveActivity || match.isCompleted) {
                result.append((match: match, stat: pStat))
            }
        }
        return result
    }
    
    public func resetAllStats(forPlayerNumber number: Int) {
        for mIdx in matches.indices {
            if let pIdx = matches[mIdx].playerStats.firstIndex(where: { $0.number == number }) {
                matches[mIdx].playerStats[pIdx].freeThrowsMade = 0
                matches[mIdx].playerStats[pIdx].freeThrowsMissed = 0
                matches[mIdx].playerStats[pIdx].rebounds = 0
                matches[mIdx].playerStats[pIdx].fouls = 0
            }
        }
    }
    
    // Statistiche Coach (Bestemmie & Falli Tecnici) — medie per partita (esclude 20-0 a tavolino)
    public func totalCoachStat(forName name: String) -> (bestemmie: Int, technicalFouls: Int, gamesPlayed: Int) {
        var b = 0
        var tf = 0
        var gp = 0
        for match in matches {
            if match.isForfeitWin { continue }
            let c = match.coachStats.first(where: { $0.name == name })
            let cb = c?.bestemmie ?? 0
            let ctf = c?.technicalFouls ?? 0
            b += cb
            tf += ctf
            if cb > 0 || ctf > 0 || match.hasRecordedStats {
                gp += 1
            }
        }
        return (b, tf, gp)
    }
    
    // Restituisce lo storico partita per partita di un Coach (esclude 20-0 a tavolino)
    public func matchBreakdown(forCoachName name: String) -> [(match: GameMatch, stat: CoachStat)] {
        var result: [(match: GameMatch, stat: CoachStat)] = []
        for match in matches {
            if match.isForfeitWin { continue }
            let stat = match.coachStats.first(where: { $0.name == name }) ?? CoachStat(name: name)
            if stat.bestemmie > 0 || stat.technicalFouls > 0 || match.hasRecordedStats || match.isCompleted {
                result.append((match: match, stat: stat))
            }
        }
        return result
    }
    
    public func adjustCoachStatInSelectedMatch(name: String, bestemmieDelta: Int = 0, technicalFoulsDelta: Int = 0) {
        guard let mIdx = currentLiveMatchIndex else { return }
        adjustCoachStat(matchID: matches[mIdx].id, name: name, bestemmieDelta: bestemmieDelta, technicalFoulsDelta: technicalFoulsDelta)
    }
    
    public func adjustCoachStat(matchID: UUID, name: String, bestemmieDelta: Int = 0, technicalFoulsDelta: Int = 0) {
        guard let mIdx = matches.firstIndex(where: { $0.id == matchID }) else { return }
        if matches[mIdx].coachStats.isEmpty {
            matches[mIdx].coachStats = CoachStat.defaultCoaches
        }
        if let idx = matches[mIdx].coachStats.firstIndex(where: { $0.name == name }) {
            if bestemmieDelta != 0 {
                matches[mIdx].coachStats[idx].bestemmie = max(0, matches[mIdx].coachStats[idx].bestemmie + bestemmieDelta)
            }
            if technicalFoulsDelta != 0 {
                matches[mIdx].coachStats[idx].technicalFouls = max(0, matches[mIdx].coachStats[idx].technicalFouls + technicalFoulsDelta)
            }
        } else {
            matches[mIdx].coachStats.append(CoachStat(
                name: name,
                bestemmie: max(0, bestemmieDelta),
                technicalFouls: max(0, technicalFoulsDelta)
            ))
        }
    }
}

// MARK: - Avatar Personalizzati Giocatrici & Coach
public struct PlayerAvatarBadge: View {
    public let number: Int
    public let size: CGFloat
    public var showHash: Bool = true
    public var isHero: Bool = false
    @ObservedObject private var dataStore = TeamDataStore.shared
    
    public init(number: Int, size: CGFloat, showHash: Bool = true, isHero: Bool = false) {
        self.number = number
        self.size = size
        self.showHash = showHash
        self.isHero = isHero
    }
    
    public static func assetName(forPlayerNumber number: Int) -> String? {
        switch number {
        case 1: return "Avatar_1"     // Federica Compagnino (Rapunzel)
        case 3: return "Avatar_3"     // Eleonora Dossi (Dolly)
        case 10: return "Avatar_10"   // Elena Fadigato (Hiccup)
        case 11: return "Avatar_11"   // Margherita Prati (Barbie)
        case 14: return "Avatar_14"   // Sara Orazzo (Po)
        case 16: return "Avatar_16"   // Ayla Van Den Bosch
        case 23: return "Avatar_23"   // Vittoriana Papi (Papis)
        case 24: return "Avatar_24"   // Matilde De Grenet (Stitch)
        case 31: return "Avatar_31"   // Nicole Rinaldi (Sdentato)
        default: return nil
        }
    }
    
    public var body: some View {
        let customImg = dataStore.customAvatarImage(forKey: "player_\(number)")
        let asset = Self.assetName(forPlayerNumber: number)
        if customImg != nil || asset != nil {
            ZStack(alignment: .bottomTrailing) {
                Group {
                    if let uiImg = customImg {
                        Image(uiImage: uiImg)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } else if let asset = asset {
                        Image(asset)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    }
                }
                .frame(width: size, height: size)
                .clipShape(Circle())
                .overlay(
                    Circle()
                        .stroke(Color.white.opacity(isHero ? 0.55 : 0.30), lineWidth: isHero ? 2 : 1.2)
                )
                .shadow(color: isHero ? .blue.opacity(0.35) : .black.opacity(0.22), radius: isHero ? 8 : 4)
                
                Text("#\(number)")
                    .font(.system(size: max(9, size * 0.21), weight: .black, design: .monospaced))
                    .foregroundColor(.white)
                    .padding(.horizontal, size >= 56 ? 6 : 4)
                    .padding(.vertical, size >= 56 ? 2 : 1.5)
                    .background(Color(red: 0.02, green: 0.14, blue: 0.34).opacity(0.95))
                    .clipShape(Capsule())
                    .overlay(
                        Capsule()
                            .stroke(Color.white.opacity(0.55), lineWidth: 1)
                    )
                    .offset(x: size >= 56 ? 4 : 3, y: size >= 56 ? 3 : 2)
            }
        } else {
            Text(showHash ? "#\(number)" : "\(number)")
                .font(.system(size: isHero ? 26 : (size <= 34 ? 12 : 18), weight: isHero ? .black : .bold, design: .monospaced))
                .frame(width: size, height: size)
                .background(isHero ? AnyShapeStyle(Color.blue.gradient) : AnyShapeStyle(Color.primary.opacity(0.08)))
                .foregroundColor(isHero ? .white : .primary)
                .clipShape(Circle())
                .shadow(color: isHero ? .blue.opacity(0.35) : .clear, radius: isHero ? 8 : 0)
        }
    }
}

public struct CoachAvatarBadge: View {
    public let name: String
    public let size: CGFloat
    @ObservedObject private var dataStore = TeamDataStore.shared
    
    public init(name: String, size: CGFloat = 44) {
        self.name = name
        self.size = size
    }
    
    var isCarlo: Bool {
        name.lowercased().contains("carlo")
    }
    
    public static func assetName(forCoachName name: String) -> String? {
        let lower = name.lowercased()
        if lower.contains("carlo") {
            return "Avatar_carlo"   // Carlo Simone (Fabulous Trimone)
        }
        if lower.contains("niccol") {
            return "Avatar_niccolo" // Niccolò Casoli (Coach Carter)
        }
        return nil
    }
    
    var avatarAsset: String? {
        Self.assetName(forCoachName: name)
    }
    
    public var body: some View {
        let customImg = dataStore.customAvatarImage(forKey: "coach_\(name)")
        if customImg != nil || avatarAsset != nil {
            Group {
                if let uiImg = customImg {
                    Image(uiImage: uiImg)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } else if let asset = avatarAsset {
                    Image(asset)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                }
            }
            .frame(width: size, height: size)
            .clipShape(Circle())
            .overlay(
                Circle()
                    .stroke((isCarlo ? Color.cyan : Color.orange).opacity(0.55), lineWidth: 1.5)
            )
            .shadow(color: .black.opacity(0.25), radius: 4)
        } else {
            Text(isCarlo ? "CS" : "NC")
                .font(.system(size: size * 0.36, weight: .black, design: .monospaced))
                .frame(width: size, height: size)
                .background((isCarlo ? Color.blue : Color.orange).opacity(0.25))
                .foregroundColor(isCarlo ? .cyan : .orange)
                .clipShape(Circle())
        }
    }
}

// MARK: - Visualizzatore Avatar a Schermo Intero (HD)
public struct FullscreenAvatarOverlay: View {
    public let assetName: String?
    public let customImage: UIImage?
    public let title: String
    @Environment(\.dismiss) private var dismiss
    
    public init(assetName: String? = nil, customImage: UIImage? = nil, title: String) {
        self.assetName = assetName
        self.customImage = customImage
        self.title = title
    }
    
    public var body: some View {
        ZStack {
            Color.black.opacity(0.94).ignoresSafeArea()
            
            VStack(spacing: 20) {
                HStack {
                    Text(title)
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    Spacer()
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 28))
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                
                Spacer()
                
                Group {
                    if let uiImg = customImage {
                        Image(uiImage: uiImg)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                    } else if let asset = assetName {
                        Image(asset)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .shadow(color: .black.opacity(0.5), radius: 24)
                .padding(.horizontal, 16)
                
                Spacer()
                
                Text("Tocca ovunque per chiudere")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.55))
                    .padding(.bottom, 24)
            }
        }
        .onTapGesture {
            dismiss()
        }
    }
}

// MARK: - Pulsante Sync Istantaneo a 1 Tocco (Nessuna configurazione richiesta)
public struct OneTapSyncButton: View {
    @ObservedObject private var dataStore = TeamDataStore.shared
    
    public init() {}
    
    public var body: some View {
        Button(action: {
            dataStore.syncNow()
        }) {
            HStack(spacing: 4) {
                Image(systemName: dataStore.justSynced ? "checkmark.circle.fill" : "arrow.triangle.2.circlepath")
                    .font(.system(size: 12, weight: .bold))
                Text(dataStore.justSynced ? "Aggiornato" : (dataStore.isSyncing ? "..." : "Sync"))
                    .font(.system(size: 12, weight: .bold, design: .rounded))
            }
            .foregroundColor(dataStore.justSynced ? .green : .primary)
        }
    }
}

// MARK: - Gestione Accesso & Ruoli (Coach vs Giocatrice)
public enum UserRole: String, Codable {
    case coach
    case player
}

public final class AuthManager: ObservableObject {
    public static let shared = AuthManager()
    public static let availableCoaches: [String] = ["Carlo Simone", "Niccolò Casoli"]
    
    @Published public var role: UserRole? {
        didSet {
            if let r = role {
                UserDefaults.standard.set(r.rawValue, forKey: roleKey)
            } else {
                UserDefaults.standard.removeObject(forKey: roleKey)
            }
        }
    }
    
    @Published public var selectedPlayerNumber: Int? {
        didSet {
            if let num = selectedPlayerNumber {
                UserDefaults.standard.set(num, forKey: playerNumKey)
            } else {
                UserDefaults.standard.removeObject(forKey: playerNumKey)
            }
        }
    }
    
    @Published public var selectedCoachName: String? {
        didSet {
            if let name = selectedCoachName {
                UserDefaults.standard.set(name, forKey: coachNameKey)
            } else {
                UserDefaults.standard.removeObject(forKey: coachNameKey)
            }
        }
    }
    
    @Published public var hasCompletedOnboarding: Bool {
        didSet {
            UserDefaults.standard.set(hasCompletedOnboarding, forKey: onboardingKey)
        }
    }
    
    private let roleKey = "PolimiticAPP_UserRole_v1"
    private let playerNumKey = "PolimiticAPP_SelectedPlayerNumber_v1"
    private let coachNameKey = "PolimiticAPP_SelectedCoachName_v1"
    private let onboardingKey = "PolimiticAPP_HasCompletedOnboarding_v1"
    
    public init() {
        if let savedRole = UserDefaults.standard.string(forKey: roleKey),
           let parsed = UserRole(rawValue: savedRole) {
            self.role = parsed
        } else {
            self.role = nil
        }
        
        if UserDefaults.standard.object(forKey: playerNumKey) != nil {
            self.selectedPlayerNumber = UserDefaults.standard.integer(forKey: playerNumKey)
        } else {
            self.selectedPlayerNumber = nil
        }
        
        self.selectedCoachName = UserDefaults.standard.string(forKey: coachNameKey)
        self.hasCompletedOnboarding = UserDefaults.standard.bool(forKey: onboardingKey)
    }
    
    public var isCoach: Bool {
        role == .coach
    }
    
    public var isPlayer: Bool {
        role == .player
    }
    
    // Credenziali:
    // - Coach: username "coach" (oppure "carlo" / "niccolo") / password "polimi2026"
    // - Giocatrici: username personalizzato "nomenumero" (es. "federica1", "elena10", "nicole31") / password "ilcoachhasempreragione"
    //   (Supportato anche username generico "mitiche" con password "ilcoachhasempreragione" per scegliere dalla lista)
    @discardableResult
    public func login(username: String, password: String) -> Bool {
        let user = username.trimmingCharacters(in: .whitespacesAndNewlines).lowercased().replacingOccurrences(of: " ", with: "")
        let pass = password.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        
        if pass == "polimi2026" {
            if user == "coach" {
                self.role = .coach
                self.selectedPlayerNumber = nil
                self.selectedCoachName = nil
                return true
            } else if user == "carlo" || user == "carlosimone" {
                self.role = .coach
                self.selectedPlayerNumber = nil
                self.selectedCoachName = "Carlo Simone"
                return true
            } else if user == "niccolo" || user == "niccolò" || user == "niccolocasoli" {
                self.role = .coach
                self.selectedPlayerNumber = nil
                self.selectedCoachName = "Niccolò Casoli"
                return true
            }
        }
        
        if pass == "ilcoachhasempreragione" {
            // Controllo username personalizzato "nomenumero" (es. federica1, eleonora3, elena10, ...)
            for p in LivePlayerStat.defaultPoliMiRoster {
                let firstName = p.name.split(separator: " ").first.map { String($0).lowercased() } ?? ""
                let expectedUsername = "\(firstName)\(p.number)"
                if user == expectedUsername {
                    self.role = .player
                    self.selectedPlayerNumber = p.number
                    self.selectedCoachName = nil
                    self.hasCompletedOnboarding = false
                    return true
                }
            }
            // Fallback generico
            if user == "mitiche" || user == "giocatrice" {
                self.role = .player
                self.selectedPlayerNumber = nil
                self.selectedCoachName = nil
                self.hasCompletedOnboarding = false
                return true
            }
        }
        
        return false
    }
    
    public func selectPlayer(number: Int) {
        self.selectedPlayerNumber = number
        self.hasCompletedOnboarding = false
    }
    
    public func selectCoach(name: String) {
        self.selectedCoachName = name
        self.hasCompletedOnboarding = true
    }
    
    public func completeOnboarding() {
        self.hasCompletedOnboarding = true
    }
    
    public func logout() {
        self.role = nil
        self.selectedPlayerNumber = nil
        self.selectedCoachName = nil
        self.hasCompletedOnboarding = false
    }
}
