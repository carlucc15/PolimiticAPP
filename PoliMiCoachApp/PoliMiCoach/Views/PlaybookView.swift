import SwiftUI

struct PlaybookView: View {
    @State private var selectedCategory = 0 // 0 = Schemi, 1 = Rimesse
    @State private var selectedPlayIndex = 0
    @State private var viewMode = 0
    
    let setPlays: [TacticalPlay] = [
        TacticalPlay(
            name: "BASSE",
            code: "Set Play - Metà Campo (Diamond Rombo)",
            type: "Contro Uomo",
            description: "Schieramento iniziale a Rombo (Diamond Set): 1 in punta, 2 sotto il ferro, 3 in lunetta di fronte a 2, 5 sulla tacca sinistra, 4 sulla tacca destra. 2 esce a sinistra dal lato di 5, 5 blocca per 4 nel post basso, 1 blocca per 5 che esce in punta per ribaltare, 1 va in angolo e risale su blocco di 3, Pick & Roll finale 5-1 con 4 spaziato in angolo per liberare l'area.",
            phases: [
                PlayPhase(phaseNumber: 1, title: "Uscite Opposte (2 esce lato 5)", details: "5 blocca per 2 che esce in ala sinistra. 4 blocca per 3 che esce sul lato opposto in ala destra. 1 passa a 2 in ala sinistra.", keyTeachingPoints: ["2 parte sotto al ferro, 3 in lunetta di fronte al 2", "Uscite decise e sincronizzate", "Palla a 2 dal lato di 5"]),
                PlayPhase(phaseNumber: 2, title: "Cross-Screen 5 per 4 (4 sotto a 2)", details: "Palla a 2 in ala sinistra. 5 (già sul lato di 2) blocca per 4. 4 taglia orizzontale in area e prende posizione nel post basso sotto a 2. 2 cerca 4 sotto.", keyTeachingPoints: ["5 blocca per 4", "4 riceve in post basso dal lato del 2", "Ricerca canestro facile sotto ferro"]),
                PlayPhase(phaseNumber: 3, title: "Down-Screen 1 per 5 & Ribaltamento", details: "Subito dopo aver bloccato per 4, 5 sfrutta il blocco di 1 in lunetta per risalire in punta. 2 passa a 5 in punta per ribaltare il gioco.", keyTeachingPoints: ["5 blocca per 4 e subito risale sul blocco di 1", "Ribaltamento fluido da 2 a 5 in punta"]),
                PlayPhase(phaseNumber: 4, title: "1 in Angolo, Blocco di 3 per 1", details: "1, dopo aver bloccato, taglia nell'angolo destro lato 3. 3 scende a bloccare per far risalire 1 in ala destra. 5 dalla punta serve 1 in ala destra. 4 inizia a spaziarsi nell'angolo debole.", keyTeachingPoints: ["1 aspetta nell'angolo il blocco di 3", "Ricezione pulita di 1 in ala", "4 prepara la spaziatura"]),
                PlayPhase(phaseNumber: 5, title: "Pick & Roll 5-1 (4 Spaziato in Angolo)", details: "5 scende dalla punta e porta il Pick & Roll su 1 in ala destra. 5 rolla forte a canestro, mentre 4 è spaziato nell'angolo opposto per svuotare completamente l'area.", keyTeachingPoints: ["Pick & Roll tra 5 e 1", "4 nell'angolo opposto apre l'intera area", "Roll profondo di 5 al ferro o penetrazione di 1"])
            ]
        ),
        TacticalPlay(
            name: "TRANSI",
            code: "Transizione & Triangolo",
            type: "Continuità",
            description: "Transizione primaria e secondaria basata sui principi del Triangolo offensivo (1-3-5 a destra), rimorchio in punta (4), consegna per 2, PnR e flash di 5 in lunetta con reset continuo.",
            phases: [
                PlayPhase(phaseNumber: 1, title: "Triangolo Lato Forte", details: "1 in ala destra, 3 in angolo, 5 in post basso. 4 arriva a rimorchio al centro lunetta.", keyTeachingPoints: ["1-3-5 aprono il campo", "Palla a 4 -> sguardo istantaneo a 5 per Alto-Basso"]),
                PlayPhase(phaseNumber: 2, title: "Hand-Off 4 per 2", details: "4 attacca verso l'ala sinistra per consegnare a 2. Opzione 'keep and drive' (finta consegna) se anticipano.", keyTeachingPoints: ["Finta se la difesa anticipa", "Passaggio sicuro corpo a corpo"]),
                PlayPhase(phaseNumber: 3, title: "PnR & Flash al Gomito di 5", details: "2 sfrutta il blocco di 4. Appena 2 supera il blocco, 5 sale dal post al gomito (flash). 1 e 3 si scambiano sul lato debole.", keyTeachingPoints: ["Flash sincronizzato", "Lato debole attivo (interchange 1-3)"]),
                PlayPhase(phaseNumber: 4, title: "Reset Ciclico", details: "Se non c'è tiro, 5 scarica a 3 in ala destra e la squadra si ritrova nel triangolo iniziale senza fermare il pallone.", keyTeachingPoints: ["Flusso ininterrotto", "Nessuna fretta, pazienza sui vantaggi"])
            ]
        )
    ]
    
    let inboundsPlays: [TacticalPlay] = [
        TacticalPlay(
            name: "TINTA",
            code: "Rimessa da Fondo Campo (BLOB - Stagger & Diamond)",
            type: "Rimessa",
            description: "Rimessa da fondo sinistra con 1: doppio blocco (stagger) di 5 e 4 sul lato sinistro dell'area per l'uscita di 3 in ala bassa sinistra, apertura di 5 in lunetta e taglio verticale al ferro, con 3 opzioni di rimessa e successiva risalita di 1 in punta su blocco di 4 per fluire nel Rombo (Diamond).",
            phases: [
                PlayPhase(phaseNumber: 1, title: "Doppio Blocco (Stagger) 5-4 per 3", details: "1 sulla rimessa dal fondo a sinistra, 2 nell'angolo destro, 3 al centro della lunetta, 4 e 5 allineate sulla linea dell'area sinistra. 5 e 4 portano uno stagger per 3 che taglia verso l'ala bassa sinistra. Subito dopo 5 si apre al centro della lunetta e 4 prende posizione interna.", keyTeachingPoints: ["3 attende che 5 e 4 siano piazzate prima di partire", "5 dopo il blocco si apre subito al centro della lunetta", "4 sigilla il difensore nel post medio sinistro"]),
                PlayPhase(phaseNumber: 2, title: "Taglio Centrale di 5 & 3 Opzioni di Rimessa", details: "5 taglia forte dal centro lunetta dritto verso il lato destro del ferro. 1 legge le 3 opzioni di rimessa: 1) passaggio a 5 a canestro, 2) passaggio interno a 4 nel post medio, 3) passaggio esterno a 3 in ala bassa sinistra.", keyTeachingPoints: ["Taglio esplosivo di 5 nel corridoio centrale", "Lettura rapida di 1 entro i 5 secondi", "3 offre una ricezione sicura in ala bassa sinistra"]),
                PlayPhase(phaseNumber: 3, title: "Blocco di 4 per 1 & Risalita in Punta", details: "Quando la rimessa va a 3 in ala bassa sinistra, 4 porta un blocco sulla linea dell'area sinistra per 1. 1 entra dal fondo e risale tutta la corsia sinistra fino a uscire in punta oltre l'arco dei 3 punti, ricevendo il passaggio da 3.", keyTeachingPoints: ["1 cambia velocità appena entra in campo sul blocco di 4", "Passaggio sicuro di 3 per 1 che esce in punta"]),
                PlayPhase(phaseNumber: 4, title: "Ricezione di 1 in Punta & Controllo Vantaggi", details: "1 controlla il pallone in punta con il campo ben spaziato (3 in ala bassa sinistra, 4 nel post medio sinistro, 5 sul blocco destro, 2 nell'angolo destro).", keyTeachingPoints: ["1 guarda subito se c'è un vantaggio interno su 4 o 5", "Controllo del ritmo se la difesa ha recuperato"]),
                PlayPhase(phaseNumber: 5, title: "Riconfigurazione a Rombo (Ingresso in BASSE)", details: "Con 1 in punta, 3 taglia sotto il ferro, 2 sale dall'angolo destro al centro della lunetta, 4 e 5 occupano le due tacche: la squadra si ritrova perfettamente schierata a Rombo per eseguire BASSE.", keyTeachingPoints: ["Transizione immediata dalla rimessa allo schema BASSE", "Nessun tempo morto nel posizionamento a Rombo"])
            ]
        ),
        TacticalPlay(
            name: "LATO",
            code: "Rimessa Laterale Destra (SLOB - Stagger & PnR)",
            type: "Rimessa",
            description: "Rimessa laterale destra con 3: blocco verticale di 4 per l'uscita di 1 nello slot destro, ribaltamento su 5 a sinistra mentre 4 e 2 portano un doppio blocco (stagger) sul lato destro per il taglio a ricciolo di 3 a canestro, seguito da Pick & Roll laterale 5-3 e blocco flare di 4 per 1 sul lato debole.",
            phases: [
                PlayPhase(phaseNumber: 1, title: "Down-Screen di 4 per 1 & Rimessa", details: "3 sulla rimessa laterale destra. 4 scende dal gomito destro a portare un blocco verticale (down-screen) per 1 che parte dal post basso destro e risale nello slot destro oltre l'arco. 3 passa a 1.", keyTeachingPoints: ["Contatto di 1 prima di sfruttare il blocco verticale di 4", "Ricezione alta e sicura di 1 nello slot destro"]),
                PlayPhase(phaseNumber: 2, title: "Ribaltamento 1->5 & Stagger 4-2 per 3", details: "1 ribalta il pallone a 5 che si apre dal gomito sinistro allo slot sinistro. Contemporaneamente, 4 (in ala destra) e 2 (che taglia dall'ala bassa sinistra al post basso destro) portano un doppio blocco (stagger) per 3, che entra in campo e taglia a ricciolo fino sotto il ferro.", keyTeachingPoints: ["Sincronia tra il passaggio 1->5 e lo stagger 4-2 per 3", "3 legge i due blocchi e attacca forte il ferro"]),
                PlayPhase(phaseNumber: 3, title: "Lettura su 3 Sotto Canestro o Uscita in Ala Sinistra", details: "5 dallo slot sinistro cerca subito 3 sotto canestro per il layup. Se la difesa chiude il taglio, 3 prosegue l'uscita fino all'ala sinistra oltre l'arco e riceve il passaggio da 5.", keyTeachingPoints: ["Prima opzione sempre il passaggio profondo di 5 per 3 sotto il ferro", "Se chiusa, 3 non si ferma in area ma esce subito in ala sinistra"]),
                PlayPhase(phaseNumber: 4, title: "Pick & Roll Laterale 5-3 & Blocco 4 per 1", details: "5 segue il passaggio e porta un blocco sulla palla in ala sinistra per 3. 3 sfrutta il blocco per attaccare in palleggio verso il centro della lunetta. Sul lato debole 4 sale a portare un blocco nello slot destro per 1.", keyTeachingPoints: ["Angolo del blocco di 5 per mandare 3 verso il centro area", "Blocco lontano dalla palla di 4 per tenere occupata la difesa sul lato debole"]),
                PlayPhase(phaseNumber: 5, title: "Attacco Centrale in Lunetta & 4-Out Spacing", details: "3 arriva al centro della lunetta con 4 compagne spaziate sull'arco (5 in pop nello slot sinistro, 2 nell'angolo sinistro, 4 nello slot destro e 1 aperta in ala bassa destra) per tiro dal mezzo angolo o scarico.", keyTeachingPoints: ["Arresto ed equilibrio di 3 al centro della lunetta", "Scarico immediato su 5, 2, 4 o 1 se la difesa collassa in area"])
            ]
        )
    ]
    
    var activePlays: [TacticalPlay] {
        selectedCategory == 0 ? setPlays : inboundsPlays
    }
    
    var currentPlay: TacticalPlay {
        let list = activePlays
        let idx = min(max(0, selectedPlayIndex), list.count - 1)
        return list[idx]
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                PoliMiPageBackground()
                
                VStack(spacing: 0) {
                    // Selettore Categoria: Schemi vs Rimesse
                    Picker("Categoria", selection: $selectedCategory) {
                        Text("Schemi").tag(0)
                        Text("Rimesse").tag(1)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)
                    .padding(.top, 8)
                    .onChange(of: selectedCategory) {
                        selectedPlayIndex = 0
                    }
                    
                    // Selettore specifico (BASSE / TRANSI oppure TINTA / LATO)
                    Picker("Schema", selection: $selectedPlayIndex) {
                        if selectedCategory == 0 {
                            Text("BASSE (Diamond)").tag(0)
                            Text("TRANSI (Triangolo)").tag(1)
                        } else {
                            Text("TINTA").tag(0)
                            Text("LATO").tag(1)
                        }
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)
                    .padding(.top, 8)
                    
                    // Selettore visualizzazione
                    Picker("Modalità", selection: $viewMode) {
                        Label("Animazione", systemImage: "play.circle.fill").tag(0)
                        Label("Dettagli Fasi", systemImage: "list.bullet.rectangle").tag(1)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                    
                    ScrollView {
                        VStack(alignment: .leading, spacing: 16) {
                            // Header Schema
                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text(currentPlay.name)
                                        .font(.system(size: 26, weight: .heavy))
                                        .foregroundColor(.blue)
                                    Spacer()
                                    Text(currentPlay.type)
                                        .font(.caption)
                                        .bold()
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 4)
                                        .background(Color.blue.opacity(0.15))
                                        .cornerRadius(6)
                                }
                                Text(currentPlay.code)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            .padding()
                            .background(.ultraThinMaterial)
                            .cornerRadius(12)
                            .padding(.horizontal)
                            
                            if viewMode == 0 {
                                // ANIMAZIONE VIDEO SU CAMPO FIBA
                                AnimatedCourtView(playName: currentPlay.name)
                                    .id("\(selectedCategory)-\(selectedPlayIndex)-\(currentPlay.name)")
                            } else {
                                // SCHEDA FASI DETTAGLIATE
                                VStack(alignment: .leading, spacing: 14) {
                                    ForEach(currentPlay.phases) { phase in
                                        VStack(alignment: .leading, spacing: 8) {
                                            HStack {
                                                Text("FASE \(phase.phaseNumber)")
                                                    .font(.caption)
                                                    .bold()
                                                    .foregroundColor(.white)
                                                    .padding(.horizontal, 8)
                                                    .padding(.vertical, 3)
                                                    .background(Color.blue)
                                                    .cornerRadius(6)
                                                Text(phase.title)
                                                    .font(.headline)
                                            }
                                            
                                            Text(phase.details)
                                                .font(.subheadline)
                                                .foregroundColor(.primary)
                                            
                                            VStack(alignment: .leading, spacing: 4) {
                                                ForEach(phase.keyTeachingPoints, id: \.self) { point in
                                                    HStack(alignment: .top, spacing: 6) {
                                                        Image(systemName: "checkmark.circle.fill")
                                                            .foregroundColor(.green)
                                                            .font(.caption)
                                                            .padding(.top, 2)
                                                        Text(point)
                                                            .font(.caption)
                                                            .foregroundColor(.secondary)
                                                    }
                                                }
                                            }
                                            .padding(.top, 4)
                                        }
                                        .padding()
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                        .background(.ultraThinMaterial)
                                        .cornerRadius(12)
                                        .padding(.horizontal)
                                    }
                                }
                            }
                        }
                        .padding(.bottom, 24)
                    }
                }
            }
            .navigationTitle("PolimiticAPP • Playbook")
        }
    }
}
