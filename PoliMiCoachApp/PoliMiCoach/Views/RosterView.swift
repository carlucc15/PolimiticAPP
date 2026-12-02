import SwiftUI
import PhotosUI

struct RosterView: View {
    @ObservedObject private var dataStore = TeamDataStore.shared
    @ObservedObject private var auth = AuthManager.shared
    @State private var selectedCategory = "Tutte"
    let categories = ["Tutte", "Playmaker", "Guardie", "Ali", "Centri"]
    
    @State private var players: [Player] = [
        Player(number: 1, name: "Federica Compagnino", primaryRole: "Playmaker", secondaryRole: "Guardia", notes: ""),
        Player(number: 3, name: "Eleonora Dossi", primaryRole: "Guardia", secondaryRole: nil, notes: ""),
        Player(number: 8, name: "Ottavia Maurigi", primaryRole: "Guardia", secondaryRole: "Ala Piccola", notes: ""),
        Player(number: 10, name: "Elena Fadigato", primaryRole: "Playmaker", secondaryRole: nil, notes: ""),
        Player(number: 11, name: "Margherita Prati", primaryRole: "Centro", secondaryRole: nil, notes: ""),
        Player(number: 14, name: "Sara Orazzo", primaryRole: "Ala Grande", secondaryRole: nil, notes: ""),
        Player(number: 15, name: "Chiara Fordiani", primaryRole: "Ala Grande", secondaryRole: nil, notes: ""),
        Player(number: 16, name: "Ayla Van Den Bosch", primaryRole: "Ala Grande", secondaryRole: "Centro", notes: ""),
        Player(number: 18, name: "Alice Caliò", primaryRole: "Centro", secondaryRole: nil, notes: ""),
        Player(number: 23, name: "Vittoriana Papi", primaryRole: "Ala Piccola", secondaryRole: nil, notes: ""),
        Player(number: 24, name: "Matilde De Grenet", primaryRole: "Playmaker", secondaryRole: "Guardia", notes: ""),
        Player(number: 30, name: "Sophia D'Ippolito", primaryRole: "Playmaker", secondaryRole: "Guardia", notes: ""),
        Player(number: 31, name: "Nicole Rinaldi", primaryRole: "Guardia", secondaryRole: "Ala Piccola", notes: "")
    ]
    
    var filteredPlayers: [Player] {
        let sorted = players.sorted { $0.number < $1.number }
        if selectedCategory == "Tutte" { return sorted }
        return sorted.filter { $0.roleCategory == selectedCategory }
    }
    
    var loggedInPlayer: Player? {
        guard auth.isPlayer, let num = auth.selectedPlayerNumber else { return nil }
        return players.first(where: { $0.number == num })
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                PoliMiPageBackground()
                
                VStack(spacing: 10) {
                    if !auth.isPlayer {
                        Picker("Ruolo", selection: $selectedCategory) {
                            ForEach(categories, id: \.self) { cat in
                                Text(cat).tag(cat)
                            }
                        }
                        .pickerStyle(.segmented)
                        .padding(.horizontal)
                        .padding(.top, 4)
                    }
                    
                    ScrollView {
                        VStack(spacing: 14) {
                            // SEZIONE COACH ALL'INIZIO DEL ROSTER (Carlo Simone & Niccolò Casoli)
                            CoachesRosterSection()
                            
                            // MODALITÀ GIOCATRICE: In grande le SUE statistiche in alto, poi più piccole sotto le compagne
                            if let myPlayer = loggedInPlayer {
                                let myStats = dataStore.totalStats(forPlayerNumber: myPlayer.number)
                                
                                NavigationLink(destination: PlayerDetailView(player: myPlayer)) {
                                    PersonalHeroStatsCard(player: myPlayer, stats: myStats)
                                }
                                .buttonStyle(.plain)
                                
                                HStack {
                                    Text("RESTO DELLA SQUADRA")
                                        .font(.system(size: 11, weight: .bold, design: .rounded))
                                        .foregroundColor(.white.opacity(0.85))
                                        .tracking(0.8)
                                    Spacer()
                                }
                                .padding(.horizontal, 18)
                                .padding(.top, 6)
                                
                                ForEach(players.sorted { $0.number < $1.number }.filter { $0.number != myPlayer.number }) { teammate in
                                    let tStats = dataStore.totalStats(forPlayerNumber: teammate.number)
                                    NavigationLink(destination: PlayerDetailView(player: teammate)) {
                                        CompactTeammateRow(player: teammate, stats: tStats)
                                    }
                                    .buttonStyle(.plain)
                                }
                            } else {
                                // MODALITÀ COACH: Tutte le giocatrici con statistiche per partita (medie / gara)
                                ForEach(filteredPlayers) { player in
                                    let stats = dataStore.totalStats(forPlayerNumber: player.number)
                                    let avgPts = stats.gamesPlayed > 0 ? String(format: "%.1f", Double(stats.points) / Double(stats.gamesPlayed)) : "0.0"
                                    let avgReb = stats.gamesPlayed > 0 ? String(format: "%.1f", Double(stats.rebounds) / Double(stats.gamesPlayed)) : "0.0"
                                    let avgFouls = stats.gamesPlayed > 0 ? String(format: "%.1f", Double(stats.fouls) / Double(stats.gamesPlayed)) : "0.0"
                                    let ftPct = stats.freeThrowsAttempted > 0 ? "\(Int(stats.ftPercentage.rounded()))%" : "0%"
                                    
                                    NavigationLink(destination: PlayerDetailView(player: player)) {
                                        VStack(spacing: 12) {
                                            HStack(spacing: 14) {
                                                PlayerAvatarBadge(number: player.number, size: 50)
                                                
                                                VStack(alignment: .leading, spacing: 3) {
                                                    Text(player.name)
                                                        .font(.system(size: 18, weight: .bold, design: .rounded))
                                                        .foregroundColor(.primary)
                                                    
                                                    Text(player.secondaryRole != nil ? "\(player.primaryRole) • \(player.secondaryRole!)" : player.primaryRole)
                                                        .font(.system(size: 13, weight: .medium, design: .rounded))
                                                        .foregroundColor(.secondary)
                                                }
                                                
                                                Spacer()
                                                
                                                HStack(spacing: 4) {
                                                    Text("\(stats.gamesPlayed) G")
                                                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                                                        .foregroundColor(.secondary)
                                                    Image(systemName: "chevron.right")
                                                        .font(.system(size: 13, weight: .semibold))
                                                        .foregroundColor(.secondary.opacity(0.6))
                                                }
                                            }
                                            
                                            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                                                LargeRosterStatBox(
                                                    title: "PUNTI / G",
                                                    value: avgPts,
                                                    subtitle: "\(stats.points) tot",
                                                    accent: .yellow
                                                )
                                                
                                                LargeRosterStatBox(
                                                    title: "TIRI LIBERI",
                                                    value: ftPct,
                                                    subtitle: "\(stats.freeThrowsMade)/\(stats.freeThrowsAttempted) tot",
                                                    accent: .teal
                                                )
                                                
                                                LargeRosterStatBox(
                                                    title: "RIMBALZI / G",
                                                    value: avgReb,
                                                    subtitle: "\(stats.rebounds) tot",
                                                    accent: .blue
                                                )
                                                
                                                LargeRosterStatBox(
                                                    title: "FALLI / G",
                                                    value: avgFouls,
                                                    subtitle: "\(stats.fouls) tot",
                                                    accent: .orange
                                                )
                                            }
                                        }
                                        .padding(16)
                                        .background(.ultraThinMaterial)
                                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                                .stroke(Color.primary.opacity(0.08), lineWidth: 1)
                                        )
                                        .padding(.horizontal)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                        .padding(.vertical, 8)
                    }
                }
            }
            .navigationTitle(auth.isPlayer ? "PolimiticAPP • Statistiche" : (auth.selectedCoachName ?? "PolimiticAPP • Roster"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(action: {
                        auth.logout()
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                            Text("Esci")
                        }
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    OneTapSyncButton()
                }
            }
        }
    }
}

// MARK: - Sezione Coach in cima al Roster (solo lettura: medie per partita, avatar cliccabile a schermo intero)
struct CoachesRosterSection: View {
    @ObservedObject private var dataStore = TeamDataStore.shared
    @State private var fullscreenCoach: (asset: String?, customImg: UIImage?, name: String)? = nil
    
    let coachNames = ["Carlo Simone", "Niccolò Casoli"]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("COACH")
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundColor(.white.opacity(0.85))
                    .tracking(0.8)
                Spacer()
            }
            .padding(.horizontal, 18)
            
            ForEach(coachNames, id: \.self) { name in
                let stat = dataStore.totalCoachStat(forName: name)
                let isCarlo = name.lowercased().contains("carlo")
                let avgBestemmie = stat.gamesPlayed > 0 ? String(format: "%.1f", Double(stat.bestemmie) / Double(stat.gamesPlayed)) : "0.0"
                let avgTech = stat.gamesPlayed > 0 ? String(format: "%.1f", Double(stat.technicalFouls) / Double(stat.gamesPlayed)) : "0.0"
                
                NavigationLink(destination: CoachDetailView(coachName: name)) {
                    VStack(spacing: 10) {
                        HStack(spacing: 12) {
                            Button(action: {
                                let customImg = dataStore.customAvatarImage(forKey: "coach_\(name)")
                                let asset = CoachAvatarBadge.assetName(forCoachName: name)
                                if customImg != nil || asset != nil {
                                    fullscreenCoach = (asset, customImg, name)
                                }
                            }) {
                                CoachAvatarBadge(name: name, size: 46)
                            }
                            .buttonStyle(.plain)
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text(name)
                                    .font(.system(size: 17, weight: .bold, design: .rounded))
                                    .foregroundColor(.primary)
                                Text("Coach")
                                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                                    .foregroundColor(isCarlo ? .cyan : .orange)
                            }
                            Spacer()
                            HStack(spacing: 4) {
                                Text("\(stat.gamesPlayed) G")
                                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                                    .foregroundColor(.secondary)
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 13, weight: .semibold))
                                    .foregroundColor(.secondary.opacity(0.6))
                            }
                        }
                        
                        HStack(spacing: 10) {
                            LargeRosterStatBox(
                                title: "BESTEMMIE / G",
                                value: avgBestemmie,
                                subtitle: "\(stat.bestemmie) tot",
                                accent: .red
                            )
                            
                            LargeRosterStatBox(
                                title: "FALLI TECNICI / G",
                                value: avgTech,
                                subtitle: "\(stat.technicalFouls) tot",
                                accent: .orange
                            )
                        }
                    }
                    .padding(14)
                    .background(.ultraThinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke((isCarlo ? Color.cyan : Color.orange).opacity(0.25), lineWidth: 1)
                    )
                    .padding(.horizontal)
                }
                .buttonStyle(.plain)
            }
        }
        .fullScreenCover(isPresented: Binding(
            get: { fullscreenCoach != nil },
            set: { if !$0 { fullscreenCoach = nil } }
        )) {
            if let item = fullscreenCoach {
                FullscreenAvatarOverlay(assetName: item.asset, customImage: item.customImg, title: item.name)
            }
        }
    }
}

// MARK: - Hero Card Grande per le Statistiche Personali della Giocatrice Loggata
struct PersonalHeroStatsCard: View {
    let player: Player
    let stats: LivePlayerStat
    
    var avgPts: String {
        guard stats.gamesPlayed > 0 else { return "0.0" }
        return String(format: "%.1f", Double(stats.points) / Double(stats.gamesPlayed))
    }
    
    var avgReb: String {
        guard stats.gamesPlayed > 0 else { return "0.0" }
        return String(format: "%.1f", Double(stats.rebounds) / Double(stats.gamesPlayed))
    }
    
    var avgFouls: String {
        guard stats.gamesPlayed > 0 else { return "0.0" }
        return String(format: "%.1f", Double(stats.fouls) / Double(stats.gamesPlayed))
    }
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("LE TUE STATISTICHE")
                    .font(.system(size: 11, weight: .black, design: .rounded))
                    .foregroundColor(.cyan)
                    .tracking(1)
                Spacer()
                Text("\(stats.gamesPlayed) GARE GIOCATE")
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(Color.cyan.opacity(0.18))
                    .foregroundColor(.cyan)
                    .clipShape(Capsule())
            }
            
            HStack(spacing: 16) {
                PlayerAvatarBadge(number: player.number, size: 68, isHero: true)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(player.name)
                        .font(.system(size: 22, weight: .black, design: .rounded))
                        .foregroundColor(.primary)
                    Text(player.secondaryRole != nil ? "\(player.primaryRole) • \(player.secondaryRole!)" : player.primaryRole)
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(.secondary)
                }
                Spacer()
            }
            
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                VStack(spacing: 4) {
                    Text("PUNTI / G")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .foregroundColor(.yellow)
                    Text(avgPts)
                        .font(.system(size: 24, weight: .black, design: .monospaced))
                        .foregroundColor(.primary)
                    Text("\(stats.points) totali")
                        .font(.system(size: 10, weight: .semibold, design: .rounded))
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color.primary.opacity(0.06))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                
                VStack(spacing: 4) {
                    Text("TIRI LIBERI")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .foregroundColor(.teal)
                    Text(stats.freeThrowsAttempted > 0 ? "\(Int(stats.ftPercentage.rounded()))%" : "0%")
                        .font(.system(size: 24, weight: .black, design: .monospaced))
                        .foregroundColor(.primary)
                    Text("\(stats.freeThrowsMade)/\(stats.freeThrowsAttempted) tot")
                        .font(.system(size: 10, weight: .semibold, design: .rounded))
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color.primary.opacity(0.06))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                
                VStack(spacing: 4) {
                    Text("RIMBALZI / G")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .foregroundColor(.blue)
                    Text(avgReb)
                        .font(.system(size: 24, weight: .black, design: .monospaced))
                        .foregroundColor(.primary)
                    Text("\(stats.rebounds) totali")
                        .font(.system(size: 10, weight: .semibold, design: .rounded))
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color.primary.opacity(0.06))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                
                VStack(spacing: 4) {
                    Text("FALLI / G")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .foregroundColor(.orange)
                    Text(avgFouls)
                        .font(.system(size: 24, weight: .black, design: .monospaced))
                        .foregroundColor(.primary)
                    Text("\(stats.fouls) totali")
                        .font(.system(size: 10, weight: .semibold, design: .rounded))
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color.primary.opacity(0.06))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            
            HStack {
                Text("Tocca per vedere lo storico partita per partita")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundColor(.secondary)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(18)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .stroke(Color.cyan.opacity(0.45), lineWidth: 1.5)
        )
        .padding(.horizontal)
    }
}

// MARK: - Riga Compatta e più Piccola per il Resto della Squadra (Modalità Giocatrice)
struct CompactTeammateRow: View {
    let player: Player
    let stats: LivePlayerStat
    
    var avgPts: String {
        guard stats.gamesPlayed > 0 else { return "0.0" }
        return String(format: "%.1f", Double(stats.points) / Double(stats.gamesPlayed))
    }
    
    var avgReb: String {
        guard stats.gamesPlayed > 0 else { return "0.0" }
        return String(format: "%.1f", Double(stats.rebounds) / Double(stats.gamesPlayed))
    }
    
    var avgFouls: String {
        guard stats.gamesPlayed > 0 else { return "0.0" }
        return String(format: "%.1f", Double(stats.fouls) / Double(stats.gamesPlayed))
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                PlayerAvatarBadge(number: player.number, size: 34, showHash: false)
                
                VStack(alignment: .leading, spacing: 1) {
                    Text(player.name)
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundColor(.primary)
                    Text("\(player.primaryRole) • \(stats.gamesPlayed) G")
                        .font(.system(size: 10, design: .rounded))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.secondary.opacity(0.6))
            }
            
            HStack(spacing: 6) {
                MinimalStatPill(label: "PTS", value: avgPts, accent: .yellow)
                MinimalStatPill(label: "TL", value: stats.freeThrowsAttempted > 0 ? "\(Int(stats.ftPercentage.rounded()))%" : "0%", accent: .teal)
                MinimalStatPill(label: "R/g", value: avgReb, accent: .blue)
                MinimalStatPill(label: "F/g", value: avgFouls, accent: .orange)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.primary.opacity(0.06), lineWidth: 1)
        )
        .padding(.horizontal)
    }
}

struct LargeRosterStatBox: View {
    let title: String
    let value: String
    let subtitle: String
    let accent: Color
    
    var body: some View {
        VStack(spacing: 3) {
            Text(title)
                .font(.system(size: 9, weight: .bold, design: .rounded))
                .foregroundColor(accent)
            
            Text(value)
                .font(.system(size: 19, weight: .bold, design: .monospaced))
                .foregroundColor(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            
            Text(subtitle)
                .font(.system(size: 10, weight: .medium, design: .rounded))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 9)
        .padding(.horizontal, 6)
        .background(Color.primary.opacity(0.04))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

struct MinimalStatPill: View {
    let label: String
    let value: String
    let accent: Color
    
    var body: some View {
        HStack(spacing: 3) {
            Text(value)
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundColor(.primary)
            Text(label)
                .font(.system(size: 9, weight: .bold, design: .rounded))
                .foregroundColor(accent)
        }
        .padding(.horizontal, 7)
        .padding(.vertical, 4)
        .background(accent.opacity(0.12))
        .clipShape(Capsule())
    }
}

struct PlayerDetailView: View {
    let player: Player
    @ObservedObject private var dataStore = TeamDataStore.shared
    @ObservedObject private var auth = AuthManager.shared
    @State private var showingFullscreenAvatar = false
    @State private var selectedPhotoItem: PhotosPickerItem? = nil
    
    var avatarKey: String { "player_\(player.number)" }
    var canEditPhoto: Bool {
        auth.isCoach || (auth.isPlayer && auth.selectedPlayerNumber == player.number)
    }
    var hasAnyAvatar: Bool {
        dataStore.customAvatarImage(forKey: avatarKey) != nil || PlayerAvatarBadge.assetName(forPlayerNumber: player.number) != nil
    }
    
    var stats: LivePlayerStat {
        dataStore.totalStats(forPlayerNumber: player.number)
    }
    
    var perMatchBreakdown: [(match: GameMatch, stat: LivePlayerStat)] {
        dataStore.matchBreakdown(forPlayerNumber: player.number)
    }
    
    var gamesCount: Int {
        max(1, stats.gamesPlayed)
    }
    
    var pointsPerGame: String {
        guard stats.gamesPlayed > 0 else { return "0.0" }
        return String(format: "%.1f", Double(stats.points) / Double(gamesCount))
    }
    
    var reboundsPerGame: String {
        guard stats.gamesPlayed > 0 else { return "0.0" }
        return String(format: "%.1f", Double(stats.rebounds) / Double(gamesCount))
    }
    
    var foulsPerGame: String {
        guard stats.gamesPlayed > 0 else { return "0.0" }
        return String(format: "%.1f", Double(stats.fouls) / Double(gamesCount))
    }
    
    var body: some View {
        ZStack {
            PoliMiPageBackground()
            
            ScrollView {
                VStack(spacing: 16) {
                    // Header Grande Giocatrice (tocca la foto per vederla a schermo intero in HD)
                    VStack(spacing: 12) {
                        HStack(spacing: 16) {
                            Button(action: {
                                if hasAnyAvatar {
                                    showingFullscreenAvatar = true
                                }
                            }) {
                                PlayerAvatarBadge(number: player.number, size: 64, isHero: true)
                            }
                            .buttonStyle(.plain)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(player.name)
                                    .font(.system(size: 22, weight: .bold, design: .rounded))
                                Text(player.secondaryRole != nil ? "\(player.primaryRole) • \(player.secondaryRole!)" : player.primaryRole)
                                    .font(.system(size: 14, weight: .medium, design: .rounded))
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                            
                            VStack(alignment: .trailing, spacing: 2) {
                                Text("\(stats.gamesPlayed)")
                                    .font(.system(size: 22, weight: .bold, design: .monospaced))
                                Text("GARE")
                                    .font(.system(size: 10, weight: .bold, design: .rounded))
                                    .foregroundColor(.secondary)
                            }
                        }
                        
                        if canEditPhoto {
                            Divider()
                            HStack(spacing: 10) {
                                PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                                    HStack(spacing: 6) {
                                        Image(systemName: "camera.fill")
                                        Text(hasAnyAvatar ? "Cambia Foto" : "Aggiungi Foto")
                                    }
                                    .font(.system(size: 13, weight: .bold, design: .rounded))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 9)
                                    .background(Color.cyan.opacity(0.18))
                                    .foregroundColor(.cyan)
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                }
                                
                                if dataStore.hasCustomAvatar(forKey: avatarKey) {
                                    Button(action: {
                                        dataStore.removeCustomAvatar(forKey: avatarKey)
                                    }) {
                                        HStack(spacing: 4) {
                                            Image(systemName: "arrow.uturn.backward")
                                            Text("Ripristina")
                                        }
                                        .font(.system(size: 12, weight: .bold, design: .rounded))
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 9)
                                        .background(Color.red.opacity(0.14))
                                        .foregroundColor(.red)
                                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                    }
                                }
                            }
                        }
                    }
                    .padding(18)
                    .background(.ultraThinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(Color.primary.opacity(0.08), lineWidth: 1)
                    )
                    .padding(.horizontal)
                    
                    // 1. MEDIE A PARTITA & TOTALI STAGIONALI
                    VStack(alignment: .leading, spacing: 12) {
                        Text("MEDIE A PARTITA & TOTALI")
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .foregroundColor(.secondary)
                            .tracking(0.8)
                        
                        LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                            SummaryStatBox(
                                title: "PUNTI / G",
                                mainValue: pointsPerGame,
                                subValue: "\(stats.points) totali",
                                color: .yellow
                            )
                            
                            SummaryStatBox(
                                title: "TIRI LIBERI",
                                mainValue: stats.freeThrowsAttempted > 0 ? String(format: "%.0f%%", stats.ftPercentage) : "0%",
                                subValue: "\(stats.freeThrowsMade)/\(stats.freeThrowsAttempted) (\(stats.freeThrowsMissed) sbagl.)",
                                color: .teal
                            )
                            
                            SummaryStatBox(
                                title: "RIMBALZI / G",
                                mainValue: reboundsPerGame,
                                subValue: "\(stats.rebounds) totali",
                                color: .blue
                            )
                            
                            SummaryStatBox(
                                title: "FALLI / G",
                                mainValue: foulsPerGame,
                                subValue: "\(stats.fouls) totali",
                                color: .orange
                            )
                        }
                    }
                    .padding(18)
                    .background(.ultraThinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(Color.primary.opacity(0.08), lineWidth: 1)
                    )
                    .padding(.horizontal)
                    
                    // 2. STORICO PARTITA PER PARTITA DAL CALENDARIO
                    VStack(alignment: .leading, spacing: 12) {
                        Text("DETTAGLIO PARTITA X PARTITA")
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .foregroundColor(.secondary)
                            .tracking(0.8)
                        
                        if perMatchBreakdown.isEmpty {
                            Text("Nessuna statistica registrata finora nelle partite in calendario.")
                                .font(.system(size: 14, design: .rounded))
                                .foregroundColor(.secondary)
                                .padding(.vertical, 6)
                        } else {
                            ForEach(perMatchBreakdown, id: \.match.id) { item in
                                VStack(alignment: .leading, spacing: 8) {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(item.match.matchTitle)
                                                .font(.system(size: 15, weight: .semibold, design: .rounded))
                                            Text(item.match.dateString)
                                                .font(.system(size: 12, design: .rounded))
                                                .foregroundColor(.secondary)
                                        }
                                        
                                        Spacer()
                                        
                                        if let pScore = item.match.polimiScore, let oScore = item.match.opponentScore {
                                            let won = pScore > oScore
                                            Text("\(won ? "VINTA" : "PERSA") \(pScore)-\(oScore)")
                                                .font(.system(size: 10, weight: .bold, design: .rounded))
                                                .padding(.horizontal, 8)
                                                .padding(.vertical, 4)
                                                .background((won ? Color.green : Color.red).opacity(0.18))
                                                .foregroundColor(won ? .green : .red)
                                                .clipShape(Capsule())
                                        }
                                    }
                                    
                                    HStack(spacing: 6) {
                                        MinimalStatPill(
                                            label: "PTS",
                                            value: "\(item.stat.points)",
                                            accent: .yellow
                                        )
                                        MinimalStatPill(
                                            label: "TL",
                                            value: "\(item.stat.freeThrowsMade)/\(item.stat.freeThrowsAttempted)",
                                            accent: .teal
                                        )
                                        MinimalStatPill(
                                            label: "RIMB",
                                            value: "\(item.stat.rebounds)",
                                            accent: .blue
                                        )
                                        MinimalStatPill(
                                            label: "FALLI",
                                            value: "\(item.stat.fouls)",
                                            accent: .orange
                                        )
                                    }
                                }
                                .padding(.vertical, 6)
                                Divider()
                            }
                        }
                    }
                    .padding(18)
                    .background(.ultraThinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(Color.primary.opacity(0.08), lineWidth: 1)
                    )
                    .padding(.horizontal)
                }
                .padding(.vertical, 12)
            }
        }
        .navigationTitle(player.name)
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(isPresented: $showingFullscreenAvatar) {
            FullscreenAvatarOverlay(
                assetName: PlayerAvatarBadge.assetName(forPlayerNumber: player.number),
                customImage: dataStore.customAvatarImage(forKey: avatarKey),
                title: "\(player.name) (#\(player.number))"
            )
        }
        .onChange(of: selectedPhotoItem) { newItem in
            guard let item = newItem else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self) {
                    await MainActor.run {
                        dataStore.setCustomAvatar(forKey: avatarKey, rawImageData: data)
                        selectedPhotoItem = nil
                    }
                }
            }
        }
    }
}

struct CoachDetailView: View {
    let coachName: String
    @ObservedObject private var dataStore = TeamDataStore.shared
    @ObservedObject private var auth = AuthManager.shared
    @State private var showingFullscreenAvatar = false
    @State private var selectedPhotoItem: PhotosPickerItem? = nil
    
    var avatarKey: String { "coach_\(coachName)" }
    var hasAnyAvatar: Bool {
        dataStore.customAvatarImage(forKey: avatarKey) != nil || CoachAvatarBadge.assetName(forCoachName: coachName) != nil
    }
    
    var isCarlo: Bool {
        coachName.lowercased().contains("carlo")
    }
    
    var stats: (bestemmie: Int, technicalFouls: Int, gamesPlayed: Int) {
        dataStore.totalCoachStat(forName: coachName)
    }
    
    var perMatchBreakdown: [(match: GameMatch, stat: CoachStat)] {
        dataStore.matchBreakdown(forCoachName: coachName)
    }
    
    var avgBestemmie: String {
        guard stats.gamesPlayed > 0 else { return "0.0" }
        return String(format: "%.1f", Double(stats.bestemmie) / Double(stats.gamesPlayed))
    }
    
    var avgTech: String {
        guard stats.gamesPlayed > 0 else { return "0.0" }
        return String(format: "%.1f", Double(stats.technicalFouls) / Double(stats.gamesPlayed))
    }
    
    var body: some View {
        ZStack {
            PoliMiPageBackground()
            
            ScrollView {
                VStack(spacing: 16) {
                    // Header Grande Coach (tocca la foto per vederla a schermo intero in HD)
                    VStack(spacing: 12) {
                        HStack(spacing: 16) {
                            Button(action: {
                                if hasAnyAvatar {
                                    showingFullscreenAvatar = true
                                }
                            }) {
                                CoachAvatarBadge(name: coachName, size: 64)
                            }
                            .buttonStyle(.plain)
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(coachName)
                                    .font(.system(size: 22, weight: .bold, design: .rounded))
                                Text("Coach • PoliMi Basket Femminile")
                                    .font(.system(size: 14, weight: .medium, design: .rounded))
                                    .foregroundColor(isCarlo ? .cyan : .orange)
                            }
                            
                            Spacer()
                            
                            VStack(alignment: .trailing, spacing: 2) {
                                Text("\(stats.gamesPlayed)")
                                    .font(.system(size: 22, weight: .bold, design: .monospaced))
                                Text("GARE")
                                    .font(.system(size: 10, weight: .bold, design: .rounded))
                                    .foregroundColor(.secondary)
                            }
                        }
                        
                        if auth.isCoach {
                            Divider()
                            HStack(spacing: 10) {
                                PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                                    HStack(spacing: 6) {
                                        Image(systemName: "camera.fill")
                                        Text(hasAnyAvatar ? "Cambia Foto" : "Aggiungi Foto")
                                    }
                                    .font(.system(size: 13, weight: .bold, design: .rounded))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 9)
                                    .background(Color.cyan.opacity(0.18))
                                    .foregroundColor(.cyan)
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                }
                                
                                if dataStore.hasCustomAvatar(forKey: avatarKey) {
                                    Button(action: {
                                        dataStore.removeCustomAvatar(forKey: avatarKey)
                                    }) {
                                        HStack(spacing: 4) {
                                            Image(systemName: "arrow.uturn.backward")
                                            Text("Ripristina")
                                        }
                                        .font(.system(size: 12, weight: .bold, design: .rounded))
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 9)
                                        .background(Color.red.opacity(0.14))
                                        .foregroundColor(.red)
                                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                    }
                                }
                            }
                        }
                    }
                    .padding(18)
                    .background(.ultraThinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke((isCarlo ? Color.cyan : Color.orange).opacity(0.25), lineWidth: 1)
                    )
                    .padding(.horizontal)
                    
                    // 1. MEDIE A PARTITA & TOTALI STAGIONALI
                    VStack(alignment: .leading, spacing: 12) {
                        Text("MEDIE A PARTITA & TOTALI")
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .foregroundColor(.secondary)
                            .tracking(0.8)
                        
                        LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                            SummaryStatBox(
                                title: "BESTEMMIE / G",
                                mainValue: avgBestemmie,
                                subValue: "\(stats.bestemmie) totali",
                                color: .red
                            )
                            
                            SummaryStatBox(
                                title: "FALLI TECNICI / G",
                                mainValue: avgTech,
                                subValue: "\(stats.technicalFouls) totali",
                                color: .orange
                            )
                        }
                    }
                    .padding(18)
                    .background(.ultraThinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(Color.primary.opacity(0.08), lineWidth: 1)
                    )
                    .padding(.horizontal)
                    
                    // 2. STORICO PARTITA PER PARTITA DAL CALENDARIO
                    VStack(alignment: .leading, spacing: 12) {
                        Text("DETTAGLIO PARTITA X PARTITA")
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .foregroundColor(.secondary)
                            .tracking(0.8)
                        
                        if perMatchBreakdown.isEmpty {
                            Text("Nessuna statistica registrata finora nelle partite in calendario.")
                                .font(.system(size: 14, design: .rounded))
                                .foregroundColor(.secondary)
                                .padding(.vertical, 6)
                        } else {
                            ForEach(perMatchBreakdown, id: \.match.id) { item in
                                VStack(alignment: .leading, spacing: 8) {
                                    HStack {
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(item.match.matchTitle)
                                                .font(.system(size: 15, weight: .semibold, design: .rounded))
                                            Text(item.match.dateString)
                                                .font(.system(size: 12, design: .rounded))
                                                .foregroundColor(.secondary)
                                        }
                                        
                                        Spacer()
                                        
                                        if let pScore = item.match.polimiScore, let oScore = item.match.opponentScore {
                                            let won = pScore > oScore
                                            Text("\(won ? "VINTA" : "PERSA") \(pScore)-\(oScore)")
                                                .font(.system(size: 10, weight: .bold, design: .rounded))
                                                .padding(.horizontal, 8)
                                                .padding(.vertical, 4)
                                                .background((won ? Color.green : Color.red).opacity(0.18))
                                                .foregroundColor(won ? .green : .red)
                                                .clipShape(Capsule())
                                        }
                                    }
                                    
                                    HStack(spacing: 6) {
                                        MinimalStatPill(
                                            label: "BESTEMMIE",
                                            value: "\(item.stat.bestemmie)",
                                            accent: .red
                                        )
                                        MinimalStatPill(
                                            label: "FALLI TECNICI",
                                            value: "\(item.stat.technicalFouls)",
                                            accent: .orange
                                        )
                                    }
                                }
                                .padding(.vertical, 6)
                                Divider()
                            }
                        }
                    }
                    .padding(18)
                    .background(.ultraThinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(Color.primary.opacity(0.08), lineWidth: 1)
                    )
                    .padding(.horizontal)
                }
                .padding(.vertical, 12)
            }
        }
        .navigationTitle(coachName)
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(isPresented: $showingFullscreenAvatar) {
            FullscreenAvatarOverlay(
                assetName: CoachAvatarBadge.assetName(forCoachName: coachName),
                customImage: dataStore.customAvatarImage(forKey: avatarKey),
                title: coachName
            )
        }
        .onChange(of: selectedPhotoItem) { newItem in
            guard let item = newItem else { return }
            Task {
                if let data = try? await item.loadTransferable(type: Data.self) {
                    await MainActor.run {
                        dataStore.setCustomAvatar(forKey: avatarKey, rawImageData: data)
                        selectedPhotoItem = nil
                    }
                }
            }
        }
    }
}

struct SummaryStatBox: View {
    let title: String
    let mainValue: String
    let subValue: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .foregroundColor(.secondary)
            
            Text(mainValue)
                .font(.system(size: 24, weight: .bold, design: .monospaced))
                .foregroundColor(color)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            
            Text(subValue)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundColor(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color.primary.opacity(0.04))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}
