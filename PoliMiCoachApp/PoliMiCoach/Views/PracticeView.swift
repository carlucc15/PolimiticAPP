import SwiftUI

struct PracticeView: View {
    @ObservedObject private var dataStore = TeamDataStore.shared
    
    @State private var selectedPlayerNumberForSheet: Int? = nil
    @State private var showingConvocatePicker: Bool = false
    @State private var showingSavedToast: Bool = false
    @State private var showingFinalScoreCompiler: Bool = false
    @State private var polimiFinalScoreInput: String = ""
    @State private var opponentFinalScoreInput: String = ""
    
    var currentMatch: GameMatch? {
        dataStore.currentLiveMatch
    }
    
    var isMatchLocked: Bool {
        currentMatch?.hasFinalScore == true
    }
    
    // Le 12 giocatrici convocate per questa partita in calendario, ordinate per numero
    var active12Players: [LivePlayerStat] {
        guard let match = currentMatch else { return [] }
        return match.playerStats
            .filter { match.convocateNumbers.contains($0.number) }
            .sorted { $0.number < $1.number }
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                PoliMiPageBackground()
                
                VStack(spacing: 0) {
                    // 1. Selettore Minimal delle sole Partite in Calendario
                    calendarMatchSelectorBar
                    
                    ScrollView {
                        VStack(spacing: 14) {
                            // Riepilogo della partita selezionata
                            if let match = currentMatch {
                                matchSummaryHeader(match: match)
                            }
                            
                            if showingSavedToast {
                                HStack(spacing: 6) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundColor(.green)
                                    Text("Statistiche salvate per questa gara e per la stagione")
                                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                                        .foregroundColor(.green)
                                    Spacer()
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 10)
                                .background(Color.green.opacity(0.14))
                                .clipShape(Capsule())
                                .padding(.horizontal)
                            }
                            
                            if isMatchLocked {
                                HStack(spacing: 8) {
                                    Image(systemName: "lock.fill")
                                        .foregroundColor(.cyan)
                                    Text("Partita conclusa • Statistiche salvate e bloccate")
                                        .font(.system(size: 12, weight: .bold, design: .rounded))
                                        .foregroundColor(.cyan)
                                    Spacer()
                                }
                                .padding(.horizontal, 14)
                                .padding(.vertical, 9)
                                .background(Color.cyan.opacity(0.14))
                                .clipShape(Capsule())
                                .padding(.horizontal)
                            }
                            
                            // 1.5. Sezione Coach in Partita Live (Bestemmie & Falli Tecnici — modificabili solo live)
                            if let match = currentMatch {
                                ForEach(match.coachStats) { coach in
                                    LiveCoachCard(
                                        coach: coach,
                                        isLocked: isMatchLocked,
                                        onAdjustBestemmie: { delta in
                                            guard !isMatchLocked else { return }
                                            dataStore.adjustCoachStatInSelectedMatch(name: coach.name, bestemmieDelta: delta)
                                        },
                                        onAdjustTechFoul: { delta in
                                            guard !isMatchLocked else { return }
                                            dataStore.adjustCoachStatInSelectedMatch(name: coach.name, technicalFoulsDelta: delta)
                                        }
                                    )
                                }
                            }
                            
                            // 2. Card Grandi per ciascuna delle 12 giocatrici in ordine di numero
                            ForEach(active12Players) { player in
                                LargeLivePlayerCard(
                                    player: player,
                                    isLocked: isMatchLocked,
                                    onSetPoints: { pts in
                                        guard !isMatchLocked else { return }
                                        dataStore.setPointsInSelectedMatch(playerNumber: player.number, points: pts)
                                    },
                                    onAdjustFTMade: { delta in
                                        guard !isMatchLocked else { return }
                                        dataStore.adjustStatInSelectedMatch(playerNumber: player.number, ftMadeDelta: delta)
                                    },
                                    onAdjustFTMissed: { delta in
                                        guard !isMatchLocked else { return }
                                        dataStore.adjustStatInSelectedMatch(playerNumber: player.number, ftMissedDelta: delta)
                                    },
                                    onAdjustRebound: { delta in
                                        guard !isMatchLocked else { return }
                                        dataStore.adjustStatInSelectedMatch(playerNumber: player.number, reboundDelta: delta)
                                    },
                                    onAdjustFoul: { delta in
                                        guard !isMatchLocked else { return }
                                        dataStore.adjustStatInSelectedMatch(playerNumber: player.number, foulDelta: delta)
                                    },
                                    onOpenEditSheet: {
                                        guard !isMatchLocked else { return }
                                        selectedPlayerNumberForSheet = player.number
                                    }
                                )
                            }
                            
                            // 3. Box & Tasto "Inserisci il risultato finale" in fondo alla pagina Partita Live
                            if let match = currentMatch {
                                finalScoreSection(match: match)
                            }
                        }
                        .padding(.vertical, 12)
                    }
                }
            }
            .navigationTitle("Statistiche Partita")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    OneTapSyncButton()
                }
                ToolbarItem(placement: .topBarTrailing) {
                    if !isMatchLocked {
                        Button(action: {
                            showingConvocatePicker = true
                        }) {
                            HStack(spacing: 4) {
                                Image(systemName: "person.2")
                                Text("\(active12Players.count)/12")
                            }
                            .font(.system(size: 13, weight: .bold, design: .rounded))
                        }
                    }
                }
            }
            .sheet(isPresented: Binding(
                get: { selectedPlayerNumberForSheet != nil },
                set: { if !$0 { selectedPlayerNumberForSheet = nil } }
            )) {
                if let num = selectedPlayerNumberForSheet,
                   let match = currentMatch,
                   let livePlayer = match.playerStats.first(where: { $0.number == num }) {
                    MinimalPlayerEditSheet(
                        player: livePlayer,
                        matchOpponent: match.opponent,
                        onAdjustFTMade: { delta in
                            dataStore.adjustStatInSelectedMatch(playerNumber: num, ftMadeDelta: delta)
                        },
                        onAdjustFTMissed: { delta in
                            dataStore.adjustStatInSelectedMatch(playerNumber: num, ftMissedDelta: delta)
                        },
                        onAdjustRebound: { delta in
                            dataStore.adjustStatInSelectedMatch(playerNumber: num, reboundDelta: delta)
                        },
                        onAdjustFoul: { delta in
                            dataStore.adjustStatInSelectedMatch(playerNumber: num, foulDelta: delta)
                        }
                    )
                    .presentationDetents([.height(390)])
                }
            }
            .sheet(isPresented: $showingConvocatePicker) {
                if let match = currentMatch {
                    MinimalConvocatePickerSheet(
                        allPlayers: match.playerStats.sorted { $0.number < $1.number },
                        selectedNumbers: Binding(
                            get: { currentMatch?.convocateNumbers ?? [] },
                            set: { dataStore.updateConvocateForSelectedMatch($0) }
                        )
                    )
                }
            }
        }
    }
    
    // MARK: - Barra Selettore Partite in Calendario
    private var calendarMatchSelectorBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(dataStore.matches) { match in
                    let isSelected = match.id == currentMatch?.id
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            dataStore.selectedLiveMatchID = match.id
                            showingSavedToast = false
                            showingFinalScoreCompiler = false
                        }
                    }) {
                        HStack(spacing: 6) {
                            Circle()
                                .fill(match.hasRecordedStats ? Color.green : Color.secondary.opacity(0.35))
                                .frame(width: 7, height: 7)
                            
                            Text("\(match.opponent) • \(match.shortDateBadge)")
                                .font(.system(size: 13, weight: isSelected ? .bold : .medium, design: .rounded))
                                .lineLimit(1)
                            
                            Text(match.isHome ? "C" : "T")
                                .font(.system(size: 9, weight: .black, design: .rounded))
                                .padding(.horizontal, 5)
                                .padding(.vertical, 2)
                                .background(isSelected ? Color(.systemBackground).opacity(0.2) : Color.secondary.opacity(0.12))
                                .clipShape(Capsule())
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(
                            isSelected
                                ? AnyShapeStyle(Color.primary)
                                : AnyShapeStyle(.ultraThinMaterial)
                        )
                        .foregroundColor(isSelected ? Color(.systemBackground) : .primary)
                        .clipShape(Capsule())
                        .overlay(
                            Capsule()
                                .stroke(Color.primary.opacity(isSelected ? 0 : 0.08), lineWidth: 1)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 10)
        }
    }
    
    // MARK: - Header Partita Selezionata
    private func matchSummaryHeader(match: GameMatch) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(match.matchTitle)
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .lineLimit(1)
                    if match.hasFinalScore {
                        Text(match.outcomeLabel)
                            .font(.system(size: 10, weight: .black, design: .rounded))
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background((match.isWin == true ? Color.green : Color.red).opacity(0.18))
                            .foregroundColor(match.isWin == true ? .green : .red)
                            .clipShape(Capsule())
                    } else if match.isCompleted {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.caption)
                            .foregroundColor(.green)
                    }
                }
                Text("\(match.dateString) • \(match.notes)")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
            
            Spacer()
            
            // Totali squadra nella gara corrente
            HStack(spacing: 12) {
                VStack(spacing: 1) {
                    Text("TL")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .foregroundColor(.secondary)
                    Text("\(match.totalTeamFreeThrowsMade)/\(match.totalTeamFreeThrowsAttempted)")
                        .font(.system(size: 14, weight: .bold, design: .monospaced))
                        .foregroundColor(.teal)
                }
                
                VStack(spacing: 1) {
                    Text("RIMB")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .foregroundColor(.secondary)
                    Text("\(match.totalTeamRebounds)")
                        .font(.system(size: 14, weight: .bold, design: .monospaced))
                        .foregroundColor(.blue)
                }
                
                VStack(spacing: 1) {
                    Text("FALLI")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .foregroundColor(.secondary)
                    Text("\(match.totalTeamFouls)")
                        .font(.system(size: 14, weight: .bold, design: .monospaced))
                        .foregroundColor(.orange)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.primary.opacity(0.08), lineWidth: 1)
        )
        .padding(.horizontal)
    }
    
    // MARK: - Box Risultato Finale & Calcolo Automatico Vittoria / Sconfitta
    @ViewBuilder
    private func finalScoreSection(match: GameMatch) -> some View {
        VStack(spacing: 12) {
            // Se il risultato finale è già salvato e il compilatore è chiuso, mostra il riepilogo VINTA / PERSA
            if match.hasFinalScore && !showingFinalScoreCompiler,
               let pScore = match.polimiScore,
               let oScore = match.opponentScore {
                let won = pScore > oScore
                VStack(spacing: 10) {
                    HStack {
                        Text("RISULTATO FINALE")
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .foregroundColor(.secondary)
                            .tracking(0.8)
                        Spacer()
                        Text(won ? "PARTITA VINTA" : (pScore < oScore ? "PARTITA PERSA" : "PAREGGIO"))
                            .font(.system(size: 12, weight: .black, design: .rounded))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background((won ? Color.green : Color.red).opacity(0.18))
                            .foregroundColor(won ? .green : .red)
                            .clipShape(Capsule())
                    }
                    
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Politecnico")
                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                                .foregroundColor(.secondary)
                            Text("\(pScore)")
                                .font(.system(size: 32, weight: .bold, design: .monospaced))
                                .foregroundColor(won ? .green : .primary)
                        }
                        Spacer()
                        Text("—")
                            .font(.title2)
                            .foregroundColor(.secondary)
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            Text(match.opponent)
                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                                .foregroundColor(.secondary)
                            Text("\(oScore)")
                                .font(.system(size: 32, weight: .bold, design: .monospaced))
                                .foregroundColor(!won && pScore != oScore ? .red : .primary)
                        }
                    }
                }
                .padding(16)
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke((won ? Color.green : Color.red).opacity(0.35), lineWidth: 1.5)
                )
                .padding(.horizontal)
            }
            
            // Tasto "Inserisci il risultato finale" (quando il compilatore non è aperto e non c'è ancora risultato)
            if !showingFinalScoreCompiler && !match.hasFinalScore {
                Button(action: {
                    polimiFinalScoreInput = match.polimiScore.map { "\($0)" } ?? ""
                    opponentFinalScoreInput = match.opponentScore.map { "\($0)" } ?? ""
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        showingFinalScoreCompiler = true
                    }
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: "trophy.fill")
                        Text("Inserisci il risultato finale")
                    }
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.primary)
                    .foregroundColor(Color(.systemBackground))
                    .clipShape(Capsule())
                }
                .padding(.horizontal)
                .padding(.top, 4)
            }
            
            // Compilatore Risultato Finale con calcolo automatico VINTA / PERSA
            if showingFinalScoreCompiler {
                let parsedPoli = Int(polimiFinalScoreInput)
                let parsedOpp = Int(opponentFinalScoreInput)
                
                VStack(spacing: 14) {
                    HStack {
                        Label("Compilatore Risultato Finale", systemImage: "flag.checkered")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                        Spacer()
                        Button(action: {
                            withAnimation {
                                showingFinalScoreCompiler = false
                            }
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    HStack(spacing: 12) {
                        // Punti Politecnico
                        VStack(alignment: .leading, spacing: 6) {
                            Text("POLITECNICO")
                                .font(.system(size: 10, weight: .bold, design: .rounded))
                                .foregroundColor(.cyan)
                            TextField("0", text: $polimiFinalScoreInput)
                                .keyboardType(.numberPad)
                                .font(.system(size: 26, weight: .bold, design: .monospaced))
                                .multilineTextAlignment(.center)
                                .padding(.vertical, 10)
                                .background(Color.primary.opacity(0.06))
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                        
                        Text("vs")
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(.secondary)
                            .padding(.top, 16)
                        
                        // Punti Avversaria
                        VStack(alignment: .leading, spacing: 6) {
                            Text(match.opponent.uppercased())
                                .font(.system(size: 10, weight: .bold, design: .rounded))
                                .foregroundColor(.orange)
                                .lineLimit(1)
                            TextField("0", text: $opponentFinalScoreInput)
                                .keyboardType(.numberPad)
                                .font(.system(size: 26, weight: .bold, design: .monospaced))
                                .multilineTextAlignment(.center)
                                .padding(.vertical, 10)
                                .background(Color.primary.opacity(0.06))
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                        }
                    }
                    
                    // Esito calcolato automaticamente in tempo reale
                    if let p = parsedPoli, let o = parsedOpp {
                        let isVictory = p > o
                        HStack(spacing: 6) {
                            Image(systemName: isVictory ? "checkmark.seal.fill" : "exclamationmark.circle.fill")
                            Text(isVictory ? "ESITO CALCOLATO: PARTITA VINTA (\(p)-\(o))" : (p < o ? "ESITO CALCOLATO: PARTITA PERSA (\(p)-\(o))" : "PAREGGIO (\(p)-\(o))"))
                                .font(.system(size: 12, weight: .black, design: .rounded))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background((isVictory ? Color.green : Color.red).opacity(0.16))
                        .foregroundColor(isVictory ? .green : .red)
                        .clipShape(Capsule())
                    }
                    
                    Button(action: {
                        guard let p = parsedPoli, let o = parsedOpp else { return }
                        dataStore.saveFinalScoreForSelectedMatch(polimiScore: p, opponentScore: o)
                        withAnimation {
                            showingFinalScoreCompiler = false
                            showingSavedToast = true
                        }
                    }) {
                        Text("Salva Risultato Finale")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .background((parsedPoli != nil && parsedOpp != nil) ? Color.primary : Color.gray.opacity(0.3))
                            .foregroundColor((parsedPoli != nil && parsedOpp != nil) ? Color(.systemBackground) : .secondary)
                            .clipShape(Capsule())
                    }
                    .disabled(parsedPoli == nil || parsedOpp == nil)
                }
                .padding(16)
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .stroke(Color.primary.opacity(0.10), lineWidth: 1)
                )
                .padding(.horizontal)
            }
        }
    }
}

// MARK: - Scheda Coach per Partita Live & Modifica Post-Partita (Bestemmie & Falli Tecnici)
struct LiveCoachCard: View {
    let coach: CoachStat
    let isLocked: Bool
    let onAdjustBestemmie: (Int) -> Void
    let onAdjustTechFoul: (Int) -> Void
    
    var isCarlo: Bool {
        coach.name.lowercased().contains("carlo")
    }
    
    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 12) {
                Text(isCarlo ? "CS" : "NC")
                    .font(.system(size: 16, weight: .black, design: .monospaced))
                    .frame(width: 44, height: 44)
                    .background((isCarlo ? Color.blue : Color.orange).opacity(0.25))
                    .foregroundColor(isCarlo ? .cyan : .orange)
                    .clipShape(Circle())
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(coach.name)
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                    Text("Coach")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundColor(isCarlo ? .cyan : .orange)
                }
                Spacer()
            }
            
            HStack(spacing: 10) {
                VStack(spacing: 8) {
                    Text("BESTEMMIE")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .foregroundColor(.red)
                    Text("\(coach.bestemmie)")
                        .font(.system(size: 22, weight: .bold, design: .monospaced))
                        .foregroundColor(.primary)
                    if !isLocked {
                        HStack(spacing: 6) {
                            Button(action: { onAdjustBestemmie(-1) }) {
                                Image(systemName: "minus")
                                    .font(.system(size: 11, weight: .bold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 7)
                                    .background(Color.primary.opacity(0.08))
                                    .foregroundColor(coach.bestemmie > 0 ? .primary : .secondary.opacity(0.35))
                                    .clipShape(Capsule())
                            }
                            .disabled(coach.bestemmie == 0)
                            
                            Button(action: { onAdjustBestemmie(1) }) {
                                Image(systemName: "plus")
                                    .font(.system(size: 11, weight: .bold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 7)
                                    .background(Color.red.opacity(0.20))
                                    .foregroundColor(.red)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .padding(.horizontal, 8)
                .background(Color.primary.opacity(0.04))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                
                VStack(spacing: 8) {
                    Text("FALLI TECNICI")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .foregroundColor(.orange)
                    Text("\(coach.technicalFouls)")
                        .font(.system(size: 22, weight: .bold, design: .monospaced))
                        .foregroundColor(.primary)
                    if !isLocked {
                        HStack(spacing: 6) {
                            Button(action: { onAdjustTechFoul(-1) }) {
                                Image(systemName: "minus")
                                    .font(.system(size: 11, weight: .bold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 7)
                                    .background(Color.primary.opacity(0.08))
                                    .foregroundColor(coach.technicalFouls > 0 ? .primary : .secondary.opacity(0.35))
                                    .clipShape(Capsule())
                            }
                            .disabled(coach.technicalFouls == 0)
                            
                            Button(action: { onAdjustTechFoul(1) }) {
                                Image(systemName: "plus")
                                    .font(.system(size: 11, weight: .bold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 7)
                                    .background(Color.orange.opacity(0.20))
                                    .foregroundColor(.orange)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .padding(.horizontal, 8)
                .background(Color.primary.opacity(0.04))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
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
}

// MARK: - Scheda Giocatrice Grande, Moderna & Minimal (Modificabile live, bloccata a partita conclusa)
struct LargeLivePlayerCard: View {
    let player: LivePlayerStat
    let isLocked: Bool
    let onSetPoints: (Int) -> Void
    let onAdjustFTMade: (Int) -> Void
    let onAdjustFTMissed: (Int) -> Void
    let onAdjustRebound: (Int) -> Void
    let onAdjustFoul: (Int) -> Void
    let onOpenEditSheet: () -> Void
    
    @State private var pointsText: String = ""
    
    var foulDotColor: Color {
        if player.fouls >= 5 { return .red }
        if player.fouls == 4 { return .orange }
        if player.fouls == 3 { return .yellow }
        return .primary.opacity(0.75)
    }
    
    var body: some View {
        VStack(spacing: 12) {
            // Riga Superiore Grande: Numero + Nome Completo + Ruolo + 5 Pallini Falli
            Button(action: onOpenEditSheet) {
                HStack(spacing: 12) {
                    Text("#\(player.number)")
                        .font(.system(size: 18, weight: .bold, design: .monospaced))
                        .frame(width: 48, height: 48)
                        .background(Color.primary.opacity(0.08))
                        .foregroundColor(.primary)
                        .clipShape(Circle())
                    
                    VStack(alignment: .leading, spacing: 3) {
                        Text(player.name)
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundColor(.primary)
                            .lineLimit(1)
                        
                        Text(player.primaryRole)
                            .font(.system(size: 12, weight: .medium, design: .rounded))
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    // Pallini falli grandi + icona modifica
                    VStack(alignment: .trailing, spacing: 5) {
                        HStack(spacing: 4) {
                            ForEach(1...5, id: \.self) { i in
                                Circle()
                                    .fill(i <= player.fouls ? foulDotColor : Color.primary.opacity(0.14))
                                    .frame(width: 8, height: 8)
                            }
                        }
                        if !isLocked {
                            Text("Tocca per modificare")
                                .font(.system(size: 10, weight: .medium, design: .rounded))
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
            .buttonStyle(.plain)
            
            // Riga PUNTI: tasti rapidi +2, +3, -1 (+1 automatico quando segna un Tiro Libero)
            HStack(spacing: 10) {
                HStack(spacing: 6) {
                    Text("PUNTI")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundColor(.yellow)
                        .tracking(0.6)
                    Text("\(player.points)")
                        .font(.system(size: 22, weight: .black, design: .monospaced))
                        .foregroundColor(.primary)
                }
                
                Spacer()
                
                if !isLocked {
                    HStack(spacing: 6) {
                        Button(action: { onSetPoints(max(0, player.points - 1)) }) {
                            Text("-1")
                                .font(.system(size: 12, weight: .bold, design: .rounded))
                                .padding(.horizontal, 11)
                                .padding(.vertical, 7)
                                .background(Color.primary.opacity(0.08))
                                .foregroundColor(player.points > 0 ? .primary : .secondary.opacity(0.35))
                                .clipShape(Capsule())
                        }
                        .disabled(player.points == 0)
                        
                        Button(action: { onSetPoints(player.points + 2) }) {
                            Text("+2")
                                .font(.system(size: 13, weight: .black, design: .rounded))
                                .padding(.horizontal, 13)
                                .padding(.vertical, 7)
                                .background(Color.yellow.opacity(0.22))
                                .foregroundColor(.yellow)
                                .clipShape(Capsule())
                        }
                        
                        Button(action: { onSetPoints(player.points + 3) }) {
                            Text("+3")
                                .font(.system(size: 13, weight: .black, design: .rounded))
                                .padding(.horizontal, 13)
                                .padding(.vertical, 7)
                                .background(Color.green.opacity(0.22))
                                .foregroundColor(.green)
                                .clipShape(Capsule())
                        }
                    }
                } else {
                    Text("PTS")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundColor(.secondary)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.primary.opacity(0.04))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            
            // 3 Grandi Box Interattivi: TIRI LIBERI (Segnati & Sbagliati), RIMBALZI, FALLI
            HStack(spacing: 10) {
                // BOX 1: TIRI LIBERI (Schiaccia per aggiungere/togliere Segnati o Sbagliati)
                VStack(spacing: 8) {
                    Button(action: onOpenEditSheet) {
                        VStack(spacing: 2) {
                            Text("TIRI LIBERI")
                                .font(.system(size: 10, weight: .bold, design: .rounded))
                                .foregroundColor(.teal)
                            Text("\(player.freeThrowsMade)/\(player.freeThrowsAttempted)")
                                .font(.system(size: 22, weight: .bold, design: .monospaced))
                                .foregroundColor(.primary)
                            Text(player.freeThrowsAttempted > 0 ? "\(Int(player.ftPercentage.rounded()))%" : "0%")
                                .font(.system(size: 10, weight: .semibold, design: .rounded))
                                .foregroundColor(.secondary)
                        }
                    }
                    .buttonStyle(.plain)
                    
                    // Pulsanti diretti: +Segnato / +Sbagliato (nascosti a partita conclusa)
                    if !isLocked {
                        HStack(spacing: 6) {
                            Button(action: { onAdjustFTMade(1) }) {
                                HStack(spacing: 2) {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 10, weight: .black))
                                    Text("+1")
                                        .font(.system(size: 11, weight: .bold, design: .rounded))
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 7)
                                .background(Color.green.opacity(0.18))
                                .foregroundColor(.green)
                                .clipShape(Capsule())
                            }
                            
                            Button(action: { onAdjustFTMissed(1) }) {
                                HStack(spacing: 2) {
                                    Image(systemName: "xmark")
                                        .font(.system(size: 10, weight: .black))
                                    Text("+1")
                                        .font(.system(size: 11, weight: .bold, design: .rounded))
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 7)
                                .background(Color.orange.opacity(0.18))
                                .foregroundColor(.orange)
                                .clipShape(Capsule())
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .padding(.horizontal, 8)
                .background(Color.primary.opacity(0.04))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                
                // BOX 2: RIMBALZI (Schiaccia - o + per modificare)
                VStack(spacing: 8) {
                    Button(action: onOpenEditSheet) {
                        VStack(spacing: 2) {
                            Text("RIMBALZI")
                                .font(.system(size: 10, weight: .bold, design: .rounded))
                                .foregroundColor(.blue)
                            Text("\(player.rebounds)")
                                .font(.system(size: 22, weight: .bold, design: .monospaced))
                                .foregroundColor(.primary)
                            Text("totali")
                                .font(.system(size: 10, weight: .medium, design: .rounded))
                                .foregroundColor(.secondary)
                        }
                    }
                    .buttonStyle(.plain)
                    
                    if !isLocked {
                        HStack(spacing: 6) {
                            Button(action: { onAdjustRebound(-1) }) {
                                Image(systemName: "minus")
                                    .font(.system(size: 11, weight: .bold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 8)
                                    .background(Color.primary.opacity(0.08))
                                    .foregroundColor(player.rebounds > 0 ? .primary : .secondary.opacity(0.35))
                                    .clipShape(Capsule())
                            }
                            .disabled(player.rebounds == 0)
                            
                            Button(action: { onAdjustRebound(1) }) {
                                Image(systemName: "plus")
                                    .font(.system(size: 11, weight: .bold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 8)
                                    .background(Color.blue.opacity(0.18))
                                    .foregroundColor(.blue)
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .padding(.horizontal, 8)
                .background(Color.primary.opacity(0.04))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                
                // BOX 3: FALLI (Schiaccia - o + per modificare)
                VStack(spacing: 8) {
                    Button(action: onOpenEditSheet) {
                        VStack(spacing: 2) {
                            Text("FALLI")
                                .font(.system(size: 10, weight: .bold, design: .rounded))
                                .foregroundColor(player.fouls >= 4 ? .red : .orange)
                            Text("\(player.fouls)/5")
                                .font(.system(size: 22, weight: .bold, design: .monospaced))
                                .foregroundColor(player.fouls >= 4 ? .red : .primary)
                            Text(player.fouls >= 5 ? "uscita" : "commessi")
                                .font(.system(size: 10, weight: .medium, design: .rounded))
                                .foregroundColor(player.fouls >= 5 ? .red : .secondary)
                        }
                    }
                    .buttonStyle(.plain)
                    
                    if !isLocked {
                        HStack(spacing: 6) {
                            Button(action: { onAdjustFoul(-1) }) {
                                Image(systemName: "minus")
                                    .font(.system(size: 11, weight: .bold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 8)
                                    .background(Color.primary.opacity(0.08))
                                    .foregroundColor(player.fouls > 0 ? .primary : .secondary.opacity(0.35))
                                    .clipShape(Capsule())
                            }
                            .disabled(player.fouls == 0)
                            
                            Button(action: { onAdjustFoul(1) }) {
                                Image(systemName: "plus")
                                    .font(.system(size: 11, weight: .bold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 8)
                                    .background(player.fouls >= 5 ? Color.gray.opacity(0.15) : Color.orange.opacity(0.20))
                                    .foregroundColor(player.fouls >= 5 ? .secondary : .orange)
                                    .clipShape(Capsule())
                            }
                            .disabled(player.fouls >= 5)
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .padding(.horizontal, 8)
                .background(Color.primary.opacity(0.04))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
        }
        .padding(14)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(Color.primary.opacity(0.08), lineWidth: 1)
        )
        .padding(.horizontal)
    }
}

// MARK: - Sheet Minimal di Modifica (+ / -) per tutti i valori della Giocatrice
struct MinimalPlayerEditSheet: View {
    let player: LivePlayerStat
    let matchOpponent: String
    let onAdjustFTMade: (Int) -> Void
    let onAdjustFTMissed: (Int) -> Void
    let onAdjustRebound: (Int) -> Void
    let onAdjustFoul: (Int) -> Void
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 14) {
                HStack {
                    Text("#\(player.number) \(player.name)")
                        .font(.system(size: 19, weight: .bold, design: .rounded))
                    Spacer()
                    Text("vs \(matchOpponent)")
                        .font(.system(size: 13, weight: .semibold, design: .rounded))
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal)
                .padding(.top, 8)
                
                VStack(spacing: 10) {
                    minimalStepperRow(
                        title: "Tiri Liberi Segnati",
                        value: player.freeThrowsMade,
                        accent: .green,
                        onMinus: { onAdjustFTMade(-1) },
                        onPlus: { onAdjustFTMade(1) }
                    )
                    
                    minimalStepperRow(
                        title: "Tiri Liberi Sbagliati",
                        value: player.freeThrowsMissed,
                        accent: .orange,
                        onMinus: { onAdjustFTMissed(-1) },
                        onPlus: { onAdjustFTMissed(1) }
                    )
                    
                    minimalStepperRow(
                        title: "Rimbalzi",
                        value: player.rebounds,
                        accent: .blue,
                        onMinus: { onAdjustRebound(-1) },
                        onPlus: { onAdjustRebound(1) }
                    )
                    
                    minimalStepperRow(
                        title: "Falli (max 5)",
                        value: player.fouls,
                        accent: .red,
                        onMinus: { onAdjustFoul(-1) },
                        onPlus: { onAdjustFoul(1) }
                    )
                }
                .padding(.horizontal)
                
                Spacer()
            }
            .navigationTitle("Modifica Statistiche")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Fatto") {
                        dismiss()
                    }
                    .bold()
                }
            }
        }
    }
    
    private func minimalStepperRow(
        title: String,
        value: Int,
        accent: Color,
        onMinus: @escaping () -> Void,
        onPlus: @escaping () -> Void
    ) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 15, weight: .medium, design: .rounded))
            Spacer()
            HStack(spacing: 16) {
                Button(action: onMinus) {
                    Image(systemName: "minus")
                        .font(.system(size: 13, weight: .bold))
                        .frame(width: 34, height: 34)
                        .background(Color.primary.opacity(0.08))
                        .foregroundColor(.primary)
                        .clipShape(Circle())
                }
                .disabled(value == 0)
                
                Text("\(value)")
                    .font(.system(size: 18, weight: .bold, design: .monospaced))
                    .frame(width: 32, alignment: .center)
                
                Button(action: onPlus) {
                    Image(systemName: "plus")
                        .font(.system(size: 13, weight: .bold))
                        .frame(width: 34, height: 34)
                        .background(accent.opacity(0.18))
                        .foregroundColor(accent)
                        .clipShape(Circle())
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(Color(.secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

// MARK: - Selettore Minimal 12 Convocate per la Partita
struct MinimalConvocatePickerSheet: View {
    let allPlayers: [LivePlayerStat]
    @Binding var selectedNumbers: [Int]
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            List {
                Section(header: Text("Convocate per questa partita (\(selectedNumbers.count)/12)")) {
                    ForEach(allPlayers) { player in
                        let isSelected = selectedNumbers.contains(player.number)
                        Button(action: {
                            if isSelected {
                                selectedNumbers.removeAll { $0 == player.number }
                            } else if selectedNumbers.count < 12 {
                                selectedNumbers.append(player.number)
                            }
                        }) {
                            HStack {
                                Text("#\(player.number)")
                                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                                    .foregroundColor(.secondary)
                                    .frame(width: 36, alignment: .leading)
                                Text(player.name)
                                    .font(.system(size: 15, weight: .medium, design: .rounded))
                                    .foregroundColor(.primary)
                                Spacer()
                                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                                    .foregroundColor(isSelected ? .primary : .secondary.opacity(0.35))
                            }
                        }
                    }
                }
            }
            .navigationTitle("Convocate (12)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Fatto") {
                        dismiss()
                    }
                    .bold()
                }
            }
        }
    }
}
