import SwiftUI

struct GamesView: View {
    @ObservedObject private var dataStore = TeamDataStore.shared
    @ObservedObject private var auth = AuthManager.shared
    @State private var showingAddMatchSheet = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                PoliMiPageBackground()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("CALENDARIO CUS MILANO")
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .foregroundColor(.secondary)
                            .tracking(0.8)
                            .padding(.horizontal)
                            .padding(.top, 6)
                        
                        ForEach(dataStore.matches) { match in
                            NavigationLink(destination: MatchStatsDetailView(matchID: match.id)) {
                                VStack(alignment: .leading, spacing: 10) {
                                    HStack {
                                        Text(match.isHome ? "CASA" : "TRASFERTA")
                                            .font(.system(size: 10, weight: .bold, design: .rounded))
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 3)
                                            .background(Color.primary.opacity(0.07))
                                            .foregroundColor(.primary)
                                            .clipShape(Capsule())
                                        
                                        Text(match.dateString)
                                            .font(.system(size: 12, weight: .medium, design: .rounded))
                                            .foregroundColor(.secondary)
                                        
                                        Spacer()
                                        
                                        // Esito VINTA / PERSA se il risultato finale è stato inserito
                                        if match.hasFinalScore {
                                            let won = match.isWin == true
                                            Text(match.outcomeLabel)
                                                .font(.system(size: 11, weight: .black, design: .rounded))
                                                .padding(.horizontal, 9)
                                                .padding(.vertical, 4)
                                                .background((won ? Color.green : Color.red).opacity(0.18))
                                                .foregroundColor(won ? .green : .red)
                                                .clipShape(Capsule())
                                        } else {
                                            HStack(spacing: 4) {
                                                Circle()
                                                    .fill(match.hasRecordedStats ? Color.green : Color.secondary.opacity(0.3))
                                                    .frame(width: 6, height: 6)
                                                Text(match.hasRecordedStats ? "Stats salvate" : "In programma")
                                                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                                                    .foregroundColor(match.hasRecordedStats ? .green : .secondary)
                                            }
                                        }
                                    }
                                    
                                    HStack {
                                        Text(match.matchTitle)
                                            .font(.system(size: 17, weight: .bold, design: .rounded))
                                            .foregroundColor(.primary)
                                        Spacer()
                                        Image(systemName: "chevron.right")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                    
                                    if !match.notes.isEmpty {
                                        HStack(spacing: 4) {
                                            Image(systemName: "mappin.and.ellipse")
                                                .font(.system(size: 10))
                                                .foregroundColor(.secondary)
                                            Text(match.notes)
                                                .font(.system(size: 12, design: .rounded))
                                                .foregroundColor(.secondary)
                                                .lineLimit(1)
                                        }
                                    }
                                    
                                    // Anteprima ultimo commento firmato dal Coach (Carlo Simone / Niccolò Casoli)
                                    if let lastComment = match.comments.last {
                                        let isCarlo = lastComment.author.lowercased().contains("carlo")
                                        HStack(alignment: .top, spacing: 6) {
                                            Text(lastComment.author)
                                                .font(.system(size: 10, weight: .black, design: .rounded))
                                                .padding(.horizontal, 7)
                                                .padding(.vertical, 2)
                                                .background((isCarlo ? Color.blue : Color.orange).opacity(0.18))
                                                .foregroundColor(isCarlo ? .blue : .orange)
                                                .clipShape(Capsule())
                                            Text(lastComment.text)
                                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                                .foregroundColor(.primary.opacity(0.88))
                                                .lineLimit(2)
                                        }
                                        .padding(8)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .background(Color.primary.opacity(0.04))
                                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    } else if !match.matchNotes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                        HStack(alignment: .top, spacing: 5) {
                                            Image(systemName: "note.text")
                                                .font(.system(size: 11))
                                                .foregroundColor(.blue)
                                                .padding(.top, 1)
                                            Text(match.matchNotes)
                                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                                .foregroundColor(.primary.opacity(0.85))
                                                .lineLimit(2)
                                        }
                                        .padding(8)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .background(Color.primary.opacity(0.04))
                                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    }
                                    
                                    if match.hasRecordedStats {
                                        HStack(spacing: 12) {
                                            Label("TL \(match.totalTeamFreeThrowsMade)/\(match.totalTeamFreeThrowsAttempted)", systemImage: "checkmark.circle")
                                                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                                .foregroundColor(.teal)
                                            Label("RIMB \(match.totalTeamRebounds)", systemImage: "arrow.up.and.down.circle")
                                                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                                .foregroundColor(.blue)
                                            Label("FALLI \(match.totalTeamFouls)", systemImage: "hand.raised")
                                                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                                .foregroundColor(.orange)
                                        }
                                    }
                                }
                                .padding(14)
                                .background(.ultraThinMaterial)
                                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .stroke(Color.primary.opacity(0.06), lineWidth: 1)
                                )
                                .padding(.horizontal)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 10)
                }
            }
            .navigationTitle("Calendario Partite")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    OneTapSyncButton()
                }
                ToolbarItem(placement: .topBarTrailing) {
                    if auth.isCoach {
                        Button(action: {
                            showingAddMatchSheet = true
                        }) {
                            HStack(spacing: 4) {
                                Image(systemName: "plus")
                                Text("Aggiungi Gara")
                            }
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                        }
                    }
                }
            }
            .sheet(isPresented: $showingAddMatchSheet) {
                AddCalendarMatchSheet()
                    .presentationDetents([.height(340)])
            }
        }
    }
}

// MARK: - Dettaglio Partita Selezionata dal Calendario (Risultato Finale, Note sulla Partita e Statistiche)
struct MatchStatsDetailView: View {
    let matchID: UUID
    @ObservedObject private var dataStore = TeamDataStore.shared
    @ObservedObject private var auth = AuthManager.shared
    @State private var newCommentText: String = ""
    @State private var showingPostMatchEditor: Bool = false
    
    var match: GameMatch? {
        dataStore.matches.first(where: { $0.id == matchID })
    }
    
    var currentAuthorName: String {
        auth.selectedCoachName ?? "Carlo Simone"
    }
    
    var body: some View {
        ZStack {
            PoliMiPageBackground()
            
            if let match = match {
                ScrollView {
                    VStack(alignment: .leading, spacing: 14) {
                        // 1. Header Gara & Risultato Finale (Vinta / Persa)
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text(match.matchTitle)
                                    .font(.system(size: 20, weight: .bold, design: .rounded))
                                Spacer()
                                Text(match.isHome ? "CASA" : "TRASFERTA")
                                    .font(.system(size: 10, weight: .bold, design: .rounded))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(Color.primary.opacity(0.08))
                                    .clipShape(Capsule())
                            }
                            
                            Text("\(match.dateString) • \(match.notes)")
                                .font(.system(size: 12, weight: .medium, design: .rounded))
                                .foregroundColor(.secondary)
                            
                            if let pScore = match.polimiScore, let oScore = match.opponentScore {
                                let won = pScore > oScore
                                Divider()
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("RISULTATO FINALE")
                                            .font(.system(size: 10, weight: .bold, design: .rounded))
                                            .foregroundColor(.secondary)
                                        Text("Politecnico \(pScore) — \(oScore) \(match.opponent)")
                                            .font(.system(size: 18, weight: .bold, design: .monospaced))
                                    }
                                    Spacer()
                                    Text(match.isForfeitWin ? "VINTA A TAVOLINO" : (won ? "PARTITA VINTA" : (pScore < oScore ? "PARTITA PERSA" : "PAREGGIO")))
                                        .font(.system(size: 11, weight: .black, design: .rounded))
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 5)
                                        .background((won ? Color.green : Color.red).opacity(0.18))
                                        .foregroundColor(won ? .green : .red)
                                        .clipShape(Capsule())
                                }
                                
                                // Tasto Modifica Post-Partita (solo Coach, quando la gara è conclusa)
                                if auth.isCoach {
                                    Button(action: {
                                        showingPostMatchEditor = true
                                    }) {
                                        HStack(spacing: 6) {
                                            Image(systemName: "pencil.circle.fill")
                                            Text("Modifica Statistiche & Risultato")
                                        }
                                        .font(.system(size: 13, weight: .bold, design: .rounded))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 10)
                                        .background(Color.cyan.opacity(0.20))
                                        .foregroundColor(.cyan)
                                        .clipShape(Capsule())
                                    }
                                    .padding(.top, 4)
                                }
                            }
                        }
                        .padding(16)
                        .background(.ultraThinMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(Color.primary.opacity(0.08), lineWidth: 1)
                        )
                        .padding(.horizontal)
                        
                        // 2. Box Note & Commenti dei Coach (riconosce automaticamente Carlo Simone / Niccolò Casoli)
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Label("Note & Commenti Partita", systemImage: "text.bubble.fill")
                                    .font(.system(size: 15, weight: .bold, design: .rounded))
                                Spacer()
                                Text("\(match.comments.count) note")
                                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                                    .foregroundColor(.secondary)
                            }
                            
                            if match.comments.isEmpty {
                                Text("Nessuna nota inserita per questa partita.")
                                    .font(.system(size: 13, design: .rounded))
                                    .foregroundColor(.secondary)
                                    .padding(.vertical, 4)
                            } else {
                                VStack(spacing: 10) {
                                    ForEach(match.comments) { comment in
                                        let isCarlo = comment.author.lowercased().contains("carlo")
                                        VStack(alignment: .leading, spacing: 6) {
                                            HStack {
                                                HStack(spacing: 5) {
                                                    Circle()
                                                        .fill(isCarlo ? Color.blue : Color.orange)
                                                        .frame(width: 7, height: 7)
                                                    Text(comment.author)
                                                        .font(.system(size: 12, weight: .black, design: .rounded))
                                                        .foregroundColor(isCarlo ? .blue : .orange)
                                                }
                                                .padding(.horizontal, 8)
                                                .padding(.vertical, 3)
                                                .background((isCarlo ? Color.blue : Color.orange).opacity(0.15))
                                                .clipShape(Capsule())
                                                
                                                Spacer()
                                                
                                                Text(comment.timestamp)
                                                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                                                    .foregroundColor(.secondary)
                                                
                                                if auth.isCoach {
                                                    Button(action: {
                                                        dataStore.deleteMatchComment(matchID: match.id, commentID: comment.id)
                                                    }) {
                                                        Image(systemName: "trash")
                                                            .font(.system(size: 11))
                                                            .foregroundColor(.red.opacity(0.75))
                                                    }
                                                    .padding(.leading, 4)
                                                }
                                            }
                                            
                                            Text(comment.text)
                                                .font(.system(size: 14, design: .rounded))
                                                .foregroundColor(.primary)
                                                .fixedSize(horizontal: false, vertical: true)
                                        }
                                        .padding(12)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .background(Color.primary.opacity(0.05))
                                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                    }
                                }
                            }
                            
                            // Box scrittura visibile solo ai Coach (firma automatica Carlo Simone o Niccolò Casoli)
                            if auth.isCoach {
                                let isCarloActive = currentAuthorName.lowercased().contains("carlo")
                                Divider()
                                
                                HStack(spacing: 6) {
                                    Text("Stai scrivendo come:")
                                        .font(.system(size: 11, weight: .medium, design: .rounded))
                                        .foregroundColor(.secondary)
                                    Text(currentAuthorName)
                                        .font(.system(size: 11, weight: .black, design: .rounded))
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 3)
                                        .background((isCarloActive ? Color.blue : Color.orange).opacity(0.18))
                                        .foregroundColor(isCarloActive ? .blue : .orange)
                                        .clipShape(Capsule())
                                }
                                
                                TextField("Scrivi una nota sulla partita...", text: $newCommentText, axis: .vertical)
                                    .lineLimit(2...5)
                                    .font(.system(size: 14, design: .rounded))
                                    .padding(10)
                                    .background(Color.primary.opacity(0.06))
                                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                                
                                Button(action: {
                                    dataStore.addMatchComment(matchID: match.id, author: currentAuthorName, text: newCommentText)
                                    newCommentText = ""
                                }) {
                                    HStack(spacing: 6) {
                                        Image(systemName: "paperplane.fill")
                                        Text("Pubblica Nota come \(currentAuthorName)")
                                    }
                                    .font(.system(size: 13, weight: .bold, design: .rounded))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 11)
                                    .background(newCommentText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? Color.gray.opacity(0.3) : Color.primary)
                                    .foregroundColor(newCommentText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? .secondary : Color(.systemBackground))
                                    .clipShape(Capsule())
                                }
                                .disabled(newCommentText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                            }
                        }
                        .padding(16)
                        .background(.ultraThinMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(Color.primary.opacity(0.08), lineWidth: 1)
                        )
                        .padding(.horizontal)
                        
                        // 3. Tabellino Giocatrici per questa partita
                        VStack(spacing: 0) {
                            HStack {
                                Text("GIOCATRICE")
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                Text("PTS")
                                    .frame(width: 38, alignment: .trailing)
                                Text("TL")
                                    .frame(width: 48, alignment: .trailing)
                                Text("R")
                                    .frame(width: 32, alignment: .trailing)
                                Text("F")
                                    .frame(width: 32, alignment: .trailing)
                            }
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            
                            Divider()
                            
                            let convocate = match.playerStats
                                .filter { match.convocateNumbers.contains($0.number) }
                                .sorted { $0.number < $1.number }
                            
                            ForEach(convocate) { p in
                                HStack {
                                    HStack(spacing: 8) {
                                        Text("#\(p.number)")
                                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                                            .foregroundColor(.secondary)
                                            .frame(width: 28, alignment: .leading)
                                        Text(p.name)
                                            .font(.system(size: 14, weight: .medium, design: .rounded))
                                            .lineLimit(1)
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    
                                    Text("\(p.points)")
                                        .font(.system(size: 13, weight: .bold, design: .monospaced))
                                        .foregroundColor(.yellow)
                                        .frame(width: 38, alignment: .trailing)
                                    
                                    Text("\(p.freeThrowsMade)/\(p.freeThrowsAttempted)")
                                        .font(.system(size: 13, weight: .semibold, design: .monospaced))
                                        .foregroundColor(.teal)
                                        .frame(width: 48, alignment: .trailing)
                                    
                                    Text("\(p.rebounds)")
                                        .font(.system(size: 13, weight: .semibold, design: .monospaced))
                                        .foregroundColor(.blue)
                                        .frame(width: 32, alignment: .trailing)
                                    
                                    Text("\(p.fouls)")
                                        .font(.system(size: 13, weight: .semibold, design: .monospaced))
                                        .foregroundColor(p.fouls >= 4 ? .red : .orange)
                                        .frame(width: 32, alignment: .trailing)
                                }
                                .padding(.horizontal, 14)
                                .padding(.vertical, 10)
                                Divider()
                            }
                        }
                        .background(.ultraThinMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(Color.primary.opacity(0.08), lineWidth: 1)
                        )
                        .padding(.horizontal)
                    }
                    .padding(.vertical, 10)
                }
            }
        }
        .navigationTitle(match.map { "vs \($0.opponent)" } ?? "Dettaglio Gara")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingPostMatchEditor) {
            PostMatchEditSheet(matchID: matchID)
        }
    }
}

// MARK: - Sheet Modifica Post-Partita dal Calendario (solo Coach)
struct PostMatchEditSheet: View {
    let matchID: UUID
    @ObservedObject private var dataStore = TeamDataStore.shared
    @Environment(\.dismiss) private var dismiss
    
    @State private var polimiScoreText: String = ""
    @State private var opponentScoreText: String = ""
    
    var match: GameMatch? {
        dataStore.matches.first(where: { $0.id == matchID })
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                PoliMiPageBackground()
                
                if let match = match {
                    ScrollView {
                        VStack(spacing: 14) {
                            // 1. Modifica Risultato Finale
                            VStack(alignment: .leading, spacing: 10) {
                                Text("RISULTATO FINALE")
                                    .font(.system(size: 11, weight: .bold, design: .rounded))
                                    .foregroundColor(.secondary)
                                    .tracking(0.8)
                                
                                HStack(spacing: 12) {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("POLITECNICO")
                                            .font(.system(size: 10, weight: .bold, design: .rounded))
                                            .foregroundColor(.cyan)
                                        TextField("0", text: $polimiScoreText)
                                            .keyboardType(.numberPad)
                                            .font(.system(size: 22, weight: .bold, design: .monospaced))
                                            .multilineTextAlignment(.center)
                                            .padding(.vertical, 8)
                                            .background(Color.primary.opacity(0.08))
                                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    }
                                    
                                    Text("—")
                                        .font(.title3)
                                        .foregroundColor(.secondary)
                                        .padding(.top, 14)
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(match.opponent.uppercased())
                                            .font(.system(size: 10, weight: .bold, design: .rounded))
                                            .foregroundColor(.orange)
                                        TextField("0", text: $opponentScoreText)
                                            .keyboardType(.numberPad)
                                            .font(.system(size: 22, weight: .bold, design: .monospaced))
                                            .multilineTextAlignment(.center)
                                            .padding(.vertical, 8)
                                            .background(Color.primary.opacity(0.08))
                                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                    }
                                }
                            }
                            .padding(16)
                            .background(.ultraThinMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                            .padding(.horizontal)
                            
                            // 1.5. Modifica Statistiche Coach (Bestemmie & Falli Tecnici)
                            ForEach(match.coachStats) { coach in
                                LiveCoachCard(
                                    coach: coach,
                                    isLocked: false,
                                    onAdjustBestemmie: { delta in
                                        dataStore.adjustCoachStat(matchID: match.id, name: coach.name, bestemmieDelta: delta)
                                    },
                                    onAdjustTechFoul: { delta in
                                        dataStore.adjustCoachStat(matchID: match.id, name: coach.name, technicalFoulsDelta: delta)
                                    }
                                )
                            }
                            
                            // 2. Modifica Statistiche per ogni Giocatrice
                            let convocate = match.playerStats
                                .filter { match.convocateNumbers.contains($0.number) }
                                .sorted { $0.number < $1.number }
                            
                            ForEach(convocate) { player in
                                LargeLivePlayerCard(
                                    player: player,
                                    isLocked: false,
                                    onSetPoints: { pts in
                                        dataStore.setPoints(matchID: match.id, playerNumber: player.number, points: pts)
                                    },
                                    onAdjustFTMade: { delta in
                                        dataStore.adjustStat(matchID: match.id, playerNumber: player.number, ftMadeDelta: delta)
                                    },
                                    onAdjustFTMissed: { delta in
                                        dataStore.adjustStat(matchID: match.id, playerNumber: player.number, ftMissedDelta: delta)
                                    },
                                    onAdjustRebound: { delta in
                                        dataStore.adjustStat(matchID: match.id, playerNumber: player.number, reboundDelta: delta)
                                    },
                                    onAdjustFoul: { delta in
                                        dataStore.adjustStat(matchID: match.id, playerNumber: player.number, foulDelta: delta)
                                    },
                                    onOpenEditSheet: {}
                                )
                            }
                        }
                        .padding(.vertical, 12)
                    }
                }
            }
            .navigationTitle("Modifica Post-Partita")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Salva e Chiudi") {
                        if let p = Int(polimiScoreText), let o = Int(opponentScoreText) {
                            dataStore.updateFinalScore(matchID: matchID, polimiScore: p, opponentScore: o)
                        }
                        dismiss()
                    }
                    .bold()
                }
            }
            .onAppear {
                if let m = match {
                    polimiScoreText = m.polimiScore.map { "\($0)" } ?? ""
                    opponentScoreText = m.opponentScore.map { "\($0)" } ?? ""
                }
            }
        }
    }
}

struct AddCalendarMatchSheet: View {
    @ObservedObject private var dataStore = TeamDataStore.shared
    @State private var opponent = ""
    @State private var dateString = "Maggio 2027 • 19:30"
    @State private var isHome = true
    @State private var notes = "C.S. Crespi - Via Carlo Valvassori Peroni, 48, Milano"
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            Form {
                TextField("Squadra Avversaria", text: $opponent)
                TextField("Data e Orario (es. 05/05/2027 • 19:30)", text: $dateString)
                Toggle("Partita in Casa", isOn: $isHome)
                TextField("Impianto / Indirizzo", text: $notes)
            }
            .navigationTitle("Nuova Gara in Calendario")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Annulla") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Aggiungi") {
                        let cleanOpp = opponent.trimmingCharacters(in: .whitespaces)
                        guard !cleanOpp.isEmpty else { return }
                        let newMatch = GameMatch(opponent: cleanOpp, dateString: dateString, isHome: isHome, notes: notes)
                        dataStore.matches.append(newMatch)
                        dataStore.selectedLiveMatchID = newMatch.id
                        dismiss()
                    }
                    .bold()
                    .disabled(opponent.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}
