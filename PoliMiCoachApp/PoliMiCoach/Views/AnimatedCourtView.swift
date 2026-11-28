import SwiftUI
import Combine

struct CourtKeyframe {
    var phaseIndex: Int
    var phaseName: String
    var description: String
    var p1: CGPoint
    var p2: CGPoint
    var p3: CGPoint
    var p4: CGPoint
    var p5: CGPoint
    var ballPosition: CGPoint
    var ballHolder: String
    var activeScreens: [(from: CGPoint, to: CGPoint)]
    var activeCuts: [(from: CGPoint, to: CGPoint, label: String)]
}

struct PlayerToken: View {
    let number: String
    let position: CGPoint
    let isBallHolder: Bool
    
    var body: some View {
        ZStack {
            // Alone arancione acceso per la portatrice di palla
            if isBallHolder {
                Circle()
                    .stroke(Color.orange, lineWidth: 3.5)
                    .frame(width: 38, height: 38)
                    .shadow(color: .orange.opacity(0.85), radius: 4)
            }
            
            // Bordo bianco puro spesso per staccare nettamente dalle linee nere FIBA
            Circle()
                .fill(Color.white)
                .frame(width: 30, height: 30)
                .shadow(color: .black.opacity(0.35), radius: 2, y: 1)
            
            // Giocatrice in Rosso Cremisi brillante ad alto contrasto
            Circle()
                .fill(LinearGradient(colors: [Color(red: 0.94, green: 0.14, blue: 0.20), Color(red: 0.78, green: 0.08, blue: 0.12)], startPoint: .topLeading, endPoint: .bottomTrailing))
                .frame(width: 26, height: 26)
            
            // Numero in grassetto bianco
            Text(number)
                .font(.system(size: 13, weight: .heavy))
                .foregroundColor(.white)
        }
        .position(position)
        .animation(.easeInOut(duration: 0.7), value: position)
    }
}

struct AnimatedCourtView: View {
    let playName: String
    @State private var currentStepIndex = 0
    @State private var isPlaying = false
    
    let playTimer = Timer.publish(every: 2.2, on: .main, in: .common).autoconnect()
    
    // Keyframes per BASSE con scambio ruoli 4 e 5 (quando 2 esce a sinistra dal lato di 5)
    let basseKeyframes: [CourtKeyframe] = [
        CourtKeyframe(
            phaseIndex: 0,
            phaseName: "Setup Iniziale (A Rombo)",
            description: "1 in punta con palla. Rombo in area: 2 sotto al ferro, 3 in lunetta di fronte a 2, 5 sulla tacca sinistra, 4 sulla tacca destra.",
            p1: CGPoint(x: 0.50, y: 0.78),
            p2: CGPoint(x: 0.50, y: 0.16),
            p3: CGPoint(x: 0.50, y: 0.44),
            p4: CGPoint(x: 0.65, y: 0.28),
            p5: CGPoint(x: 0.35, y: 0.28),
            ballPosition: CGPoint(x: 0.50, y: 0.73),
            ballHolder: "1",
            activeScreens: [],
            activeCuts: []
        ),
        CourtKeyframe(
            phaseIndex: 1,
            phaseName: "Fase 1: Uscite Opposte (2 esce lato 5)",
            description: "5 blocca per 2 che esce in ala sinistra. 4 blocca per 3 che esce sul lato opposto in ala destra. 1 passa a 2.",
            p1: CGPoint(x: 0.48, y: 0.74),
            p2: CGPoint(x: 0.18, y: 0.52),
            p3: CGPoint(x: 0.82, y: 0.52),
            p4: CGPoint(x: 0.65, y: 0.28),
            p5: CGPoint(x: 0.35, y: 0.28),
            ballPosition: CGPoint(x: 0.18, y: 0.52),
            ballHolder: "2",
            activeScreens: [(from: CGPoint(x: 0.35, y: 0.28), to: CGPoint(x: 0.35, y: 0.21)),
                           (from: CGPoint(x: 0.65, y: 0.28), to: CGPoint(x: 0.65, y: 0.21))],
            activeCuts: [(from: CGPoint(x: 0.50, y: 0.16), to: CGPoint(x: 0.18, y: 0.52), label: "Uscita 2"),
                         (from: CGPoint(x: 0.50, y: 0.44), to: CGPoint(x: 0.82, y: 0.52), label: "Uscita 3")]
        ),
        CourtKeyframe(
            phaseIndex: 2,
            phaseName: "Fase 2: Cross-Screen 5 per 4 (4 sotto a 2)",
            description: "5 (già sul lato di 2) blocca per 4. 4 taglia in area e riceve in post basso dal lato del 2. 2 cerca 4 sotto.",
            p1: CGPoint(x: 0.50, y: 0.58),
            p2: CGPoint(x: 0.18, y: 0.52),
            p3: CGPoint(x: 0.82, y: 0.52),
            p4: CGPoint(x: 0.30, y: 0.20), // 4 nel post basso sotto a 2
            p5: CGPoint(x: 0.38, y: 0.26), // 5 porta cross-screen
            ballPosition: CGPoint(x: 0.18, y: 0.52),
            ballHolder: "2",
            activeScreens: [(from: CGPoint(x: 0.38, y: 0.26), to: CGPoint(x: 0.38, y: 0.20))],
            activeCuts: [(from: CGPoint(x: 0.65, y: 0.28), to: CGPoint(x: 0.30, y: 0.20), label: "Taglio 4 sotto ferro")]
        ),
        CourtKeyframe(
            phaseIndex: 3,
            phaseName: "Fase 3: Down-Screen 1 per 5 & Ribaltamento",
            description: "Subito dopo aver bloccato per 4, 5 prende il blocco di 1 in lunetta per uscire in punta. 2 passa a 5.",
            p1: CGPoint(x: 0.48, y: 0.48),
            p2: CGPoint(x: 0.18, y: 0.52),
            p3: CGPoint(x: 0.82, y: 0.52),
            p4: CGPoint(x: 0.30, y: 0.20),
            p5: CGPoint(x: 0.50, y: 0.76), // 5 risale in punta
            ballPosition: CGPoint(x: 0.50, y: 0.76),
            ballHolder: "5",
            activeScreens: [(from: CGPoint(x: 0.48, y: 0.48), to: CGPoint(x: 0.48, y: 0.55))],
            activeCuts: [(from: CGPoint(x: 0.38, y: 0.26), to: CGPoint(x: 0.50, y: 0.76), label: "Risalita 5"),
                         (from: CGPoint(x: 0.18, y: 0.52), to: CGPoint(x: 0.50, y: 0.76), label: "Pass 2->5")]
        ),
        CourtKeyframe(
            phaseIndex: 4,
            phaseName: "Fase 4: 1 in Angolo, 3 blocca per 1",
            description: "1 taglia in angolo lato 3. 3 blocca per 1 che sale in ala destra. 5 passa a 1. 4 inizia a spaziarsi in angolo.",
            p1: CGPoint(x: 0.80, y: 0.54), // 1 risale in ala destra
            p2: CGPoint(x: 0.18, y: 0.52),
            p3: CGPoint(x: 0.84, y: 0.32),
            p4: CGPoint(x: 0.14, y: 0.16), // 4 si spazia nell'angolo debole
            p5: CGPoint(x: 0.50, y: 0.76),
            ballPosition: CGPoint(x: 0.80, y: 0.54),
            ballHolder: "1",
            activeScreens: [(from: CGPoint(x: 0.84, y: 0.32), to: CGPoint(x: 0.88, y: 0.32))],
            activeCuts: [(from: CGPoint(x: 0.88, y: 0.16), to: CGPoint(x: 0.80, y: 0.54), label: "Risalita 1"),
                         (from: CGPoint(x: 0.30, y: 0.20), to: CGPoint(x: 0.14, y: 0.16), label: "Spaziatura 4")]
        ),
        CourtKeyframe(
            phaseIndex: 5,
            phaseName: "Fase 5: Pick & Roll 5-1 (4 Spaziato in Angolo)",
            description: "5 scende e porta il Pick & Roll su 1 in ala destra. 5 rolla al ferro, 4 è spaziato in angolo per svuotare l'area.",
            p1: CGPoint(x: 0.68, y: 0.44),
            p2: CGPoint(x: 0.24, y: 0.70),
            p3: CGPoint(x: 0.88, y: 0.28),
            p4: CGPoint(x: 0.12, y: 0.15), // 4 completamente spaziato in angolo
            p5: CGPoint(x: 0.52, y: 0.22), // 5 rolla profondo a canestro
            ballPosition: CGPoint(x: 0.68, y: 0.44),
            ballHolder: "1",
            activeScreens: [(from: CGPoint(x: 0.76, y: 0.52), to: CGPoint(x: 0.82, y: 0.52))],
            activeCuts: [(from: CGPoint(x: 0.50, y: 0.76), to: CGPoint(x: 0.52, y: 0.22), label: "Roll 5 a canestro")]
        )
    ]
    
    // Keyframes per TRANSI sul campo FIBA
    let transiKeyframes: [CourtKeyframe] = [
        CourtKeyframe(
            phaseIndex: 0,
            phaseName: "Disposizione Iniziale",
            description: "Transizione: Triangolo a destra (1 ala, 3 angolo, 5 post basso). 4 arriva a rimorchio in punta, 2 aperta a sinistra.",
            p1: CGPoint(x: 0.78, y: 0.54),
            p2: CGPoint(x: 0.20, y: 0.54),
            p3: CGPoint(x: 0.88, y: 0.15),
            p4: CGPoint(x: 0.50, y: 0.78),
            p5: CGPoint(x: 0.65, y: 0.28),
            ballPosition: CGPoint(x: 0.78, y: 0.54),
            ballHolder: "1",
            activeScreens: [],
            activeCuts: []
        ),
        CourtKeyframe(
            phaseIndex: 1,
            phaseName: "Fase 1: Triangolo & Alto-Basso 4-5",
            description: "1 passa a 4 in punta. 4 guarda subito 5 sotto canestro (Alto-Basso). Se 5 è chiusa si passa alla fase 2.",
            p1: CGPoint(x: 0.78, y: 0.54),
            p2: CGPoint(x: 0.20, y: 0.54),
            p3: CGPoint(x: 0.88, y: 0.15),
            p4: CGPoint(x: 0.50, y: 0.76),
            p5: CGPoint(x: 0.65, y: 0.24),
            ballPosition: CGPoint(x: 0.50, y: 0.76),
            ballHolder: "4",
            activeScreens: [],
            activeCuts: [(from: CGPoint(x: 0.78, y: 0.54), to: CGPoint(x: 0.50, y: 0.76), label: "Pass 1->4")]
        ),
        CourtKeyframe(
            phaseIndex: 2,
            phaseName: "Fase 2: Consegna (Hand-Off) 4 per 2",
            description: "4 attacca in palleggio verso l'ala sinistra per consegnare a 2. Opzione finta consegna se anticipano.",
            p1: CGPoint(x: 0.78, y: 0.50),
            p2: CGPoint(x: 0.24, y: 0.54),
            p3: CGPoint(x: 0.88, y: 0.15),
            p4: CGPoint(x: 0.32, y: 0.56),
            p5: CGPoint(x: 0.65, y: 0.26),
            ballPosition: CGPoint(x: 0.24, y: 0.54),
            ballHolder: "2",
            activeScreens: [],
            activeCuts: [(from: CGPoint(x: 0.50, y: 0.76), to: CGPoint(x: 0.32, y: 0.56), label: "Dribble 4")]
        ),
        CourtKeyframe(
            phaseIndex: 3,
            phaseName: "Fase 3: PnR & Flash al Gomito di 5",
            description: "2 gioca Pick & Roll con 4. Appena 2 supera il blocco, 5 sale al gomito. 1 e 3 si scambiano sul lato debole.",
            p1: CGPoint(x: 0.85, y: 0.20),
            p2: CGPoint(x: 0.35, y: 0.42),
            p3: CGPoint(x: 0.78, y: 0.52),
            p4: CGPoint(x: 0.42, y: 0.22),
            p5: CGPoint(x: 0.55, y: 0.44),
            ballPosition: CGPoint(x: 0.35, y: 0.42),
            ballHolder: "2",
            activeScreens: [(from: CGPoint(x: 0.28, y: 0.52), to: CGPoint(x: 0.34, y: 0.52))],
            activeCuts: [(from: CGPoint(x: 0.65, y: 0.26), to: CGPoint(x: 0.55, y: 0.44), label: "Flash 5"),
                         (from: CGPoint(x: 0.32, y: 0.56), to: CGPoint(x: 0.42, y: 0.22), label: "Roll 4"),
                         (from: CGPoint(x: 0.88, y: 0.15), to: CGPoint(x: 0.78, y: 0.52), label: "Interchange 3")]
        ),
        CourtKeyframe(
            phaseIndex: 4,
            phaseName: "Fase 4: Conclusione o Reset Triangolo",
            description: "Se non c'è tiro, 5 scarica a 3 in ala destra e la squadra si ritrova nel Triangolo iniziale pronta a rigiocare.",
            p1: CGPoint(x: 0.88, y: 0.15),
            p2: CGPoint(x: 0.20, y: 0.54),
            p3: CGPoint(x: 0.78, y: 0.54),
            p4: CGPoint(x: 0.50, y: 0.78),
            p5: CGPoint(x: 0.65, y: 0.28),
            ballPosition: CGPoint(x: 0.78, y: 0.54),
            ballHolder: "3",
            activeScreens: [],
            activeCuts: [(from: CGPoint(x: 0.55, y: 0.44), to: CGPoint(x: 0.78, y: 0.54), label: "Reset a 3")]
        )
    ]
    
    // Keyframes per TINTA (Rimessa da Fondo - BLOB)
    let tintaKeyframes: [CourtKeyframe] = [
        CourtKeyframe(
            phaseIndex: 0,
            phaseName: "Setup Iniziale (Rimessa da Fondo)",
            description: "1 fuori dal campo a fondo sinistra con palla. 3 al centro della lunetta, 4 e 5 allineate sulla tacca/area sinistra, 2 spaziata nell'angolo destro.",
            p1: CGPoint(x: 0.34, y: 0.06),
            p2: CGPoint(x: 0.90, y: 0.14),
            p3: CGPoint(x: 0.50, y: 0.44),
            p4: CGPoint(x: 0.34, y: 0.24),
            p5: CGPoint(x: 0.34, y: 0.33),
            ballPosition: CGPoint(x: 0.34, y: 0.06),
            ballHolder: "1",
            activeScreens: [],
            activeCuts: []
        ),
        CourtKeyframe(
            phaseIndex: 1,
            phaseName: "Fase 1: Doppio Blocco (Stagger) 5-4 per 3",
            description: "5 e 4 portano un doppio blocco (stagger) a sinistra per 3, che taglia dalla lunetta verso l'ala bassa sinistra. Subito dopo 5 si apre in lunetta e 4 prende posizione interna.",
            p1: CGPoint(x: 0.34, y: 0.06),
            p2: CGPoint(x: 0.90, y: 0.14),
            p3: CGPoint(x: 0.20, y: 0.18),
            p4: CGPoint(x: 0.40, y: 0.26),
            p5: CGPoint(x: 0.50, y: 0.44),
            ballPosition: CGPoint(x: 0.34, y: 0.06),
            ballHolder: "1",
            activeScreens: [(from: CGPoint(x: 0.42, y: 0.36), to: CGPoint(x: 0.42, y: 0.30)),
                           (from: CGPoint(x: 0.34, y: 0.24), to: CGPoint(x: 0.34, y: 0.18))],
            activeCuts: [(from: CGPoint(x: 0.50, y: 0.44), to: CGPoint(x: 0.20, y: 0.18), label: "Uscita 3 su Stagger"),
                         (from: CGPoint(x: 0.34, y: 0.33), to: CGPoint(x: 0.50, y: 0.44), label: "Pop 5 in lunetta")]
        ),
        CourtKeyframe(
            phaseIndex: 2,
            phaseName: "Fase 2: Taglio Centrale di 5 & 3 Opzioni di Rimessa",
            description: "5 taglia forte dalla lunetta al ferro sul lato destro. 1 legge le 3 opzioni di rimessa: 5 sotto canestro, 4 nel post medio sinistro o 3 in ala bassa sinistra.",
            p1: CGPoint(x: 0.34, y: 0.06),
            p2: CGPoint(x: 0.90, y: 0.14),
            p3: CGPoint(x: 0.20, y: 0.18),
            p4: CGPoint(x: 0.40, y: 0.26),
            p5: CGPoint(x: 0.57, y: 0.16),
            ballPosition: CGPoint(x: 0.20, y: 0.18),
            ballHolder: "3",
            activeScreens: [],
            activeCuts: [(from: CGPoint(x: 0.50, y: 0.44), to: CGPoint(x: 0.57, y: 0.16), label: "Taglio 5 al ferro"),
                         (from: CGPoint(x: 0.34, y: 0.06), to: CGPoint(x: 0.57, y: 0.16), label: "Opz. 1->5"),
                         (from: CGPoint(x: 0.34, y: 0.06), to: CGPoint(x: 0.40, y: 0.26), label: "Opz. 1->4"),
                         (from: CGPoint(x: 0.34, y: 0.06), to: CGPoint(x: 0.20, y: 0.18), label: "Pass 1->3")]
        ),
        CourtKeyframe(
            phaseIndex: 3,
            phaseName: "Fase 3: Blocco di 4 per 1 & Risalita in Punta",
            description: "Con palla a 3 in ala bassa sinistra, 4 blocca sulla linea dell'area per 1 che entra dal fondo e risale dritto fino in punta oltre l'arco. 3 passa a 1.",
            p1: CGPoint(x: 0.47, y: 0.74),
            p2: CGPoint(x: 0.90, y: 0.14),
            p3: CGPoint(x: 0.20, y: 0.18),
            p4: CGPoint(x: 0.38, y: 0.24),
            p5: CGPoint(x: 0.57, y: 0.16),
            ballPosition: CGPoint(x: 0.47, y: 0.74),
            ballHolder: "1",
            activeScreens: [(from: CGPoint(x: 0.38, y: 0.24), to: CGPoint(x: 0.38, y: 0.30))],
            activeCuts: [(from: CGPoint(x: 0.34, y: 0.06), to: CGPoint(x: 0.47, y: 0.74), label: "Risalita 1 in punta"),
                         (from: CGPoint(x: 0.20, y: 0.18), to: CGPoint(x: 0.47, y: 0.74), label: "Pass 3->1")]
        ),
        CourtKeyframe(
            phaseIndex: 4,
            phaseName: "Fase 4: 1 in Punta & Lettura Vantaggi",
            description: "1 controlla il pallone in punta con il campo aperto: 3 in ala bassa sinistra, 4 nel post medio sinistro, 5 sul blocco destro e 2 nell'angolo destro.",
            p1: CGPoint(x: 0.47, y: 0.74),
            p2: CGPoint(x: 0.90, y: 0.14),
            p3: CGPoint(x: 0.19, y: 0.18),
            p4: CGPoint(x: 0.38, y: 0.24),
            p5: CGPoint(x: 0.57, y: 0.16),
            ballPosition: CGPoint(x: 0.47, y: 0.74),
            ballHolder: "1",
            activeScreens: [],
            activeCuts: []
        ),
        CourtKeyframe(
            phaseIndex: 5,
            phaseName: "Fase 5: Riconfigurazione a Rombo (Diamond)",
            description: "La squadra si allinea a Rombo (Diamond) con 1 in punta, 3 sotto il ferro, 2 al centro della lunetta, 4 e 5 sulle due tacche per entrare direttamente in BASSE.",
            p1: CGPoint(x: 0.47, y: 0.74),
            p2: CGPoint(x: 0.50, y: 0.42),
            p3: CGPoint(x: 0.50, y: 0.14),
            p4: CGPoint(x: 0.35, y: 0.26),
            p5: CGPoint(x: 0.65, y: 0.26),
            ballPosition: CGPoint(x: 0.47, y: 0.74),
            ballHolder: "1",
            activeScreens: [],
            activeCuts: [(from: CGPoint(x: 0.19, y: 0.18), to: CGPoint(x: 0.50, y: 0.14), label: "3 sotto ferro"),
                         (from: CGPoint(x: 0.90, y: 0.14), to: CGPoint(x: 0.50, y: 0.42), label: "2 in lunetta")]
        )
    ]
    
    // Keyframes per LATO (Rimessa Laterale Destra - SLOB)
    let latoKeyframes: [CourtKeyframe] = [
        CourtKeyframe(
            phaseIndex: 0,
            phaseName: "Setup Iniziale (Rimessa Laterale Destra)",
            description: "3 fuori dal campo sulla linea laterale destra con palla. 1 sul post basso destro, 4 sul gomito destro, 5 sul gomito sinistro, 2 in ala bassa sinistra.",
            p1: CGPoint(x: 0.66, y: 0.16),
            p2: CGPoint(x: 0.20, y: 0.16),
            p3: CGPoint(x: 0.95, y: 0.48),
            p4: CGPoint(x: 0.66, y: 0.42),
            p5: CGPoint(x: 0.34, y: 0.42),
            ballPosition: CGPoint(x: 0.95, y: 0.48),
            ballHolder: "3",
            activeScreens: [],
            activeCuts: []
        ),
        CourtKeyframe(
            phaseIndex: 1,
            phaseName: "Fase 1: Down-Screen di 4 per 1 & Rimessa",
            description: "4 scende dal gomito destro a portare un blocco verticale per 1. 1 risale dal post basso destro allo slot destro oltre l'arco e riceve la rimessa da 3.",
            p1: CGPoint(x: 0.67, y: 0.64),
            p2: CGPoint(x: 0.20, y: 0.16),
            p3: CGPoint(x: 0.95, y: 0.48),
            p4: CGPoint(x: 0.66, y: 0.26),
            p5: CGPoint(x: 0.34, y: 0.42),
            ballPosition: CGPoint(x: 0.67, y: 0.64),
            ballHolder: "1",
            activeScreens: [(from: CGPoint(x: 0.66, y: 0.26), to: CGPoint(x: 0.66, y: 0.32))],
            activeCuts: [(from: CGPoint(x: 0.66, y: 0.16), to: CGPoint(x: 0.67, y: 0.64), label: "Uscita 1"),
                         (from: CGPoint(x: 0.95, y: 0.48), to: CGPoint(x: 0.67, y: 0.64), label: "Rimessa 3->1")]
        ),
        CourtKeyframe(
            phaseIndex: 2,
            phaseName: "Fase 2: Ribaltamento 1->5 & Stagger 4-2 per 3",
            description: "1 ribalta a 5 che si apre nello slot sinistro. 4 (in ala destra) e 2 (che taglia sul post basso destro) portano un doppio blocco (stagger) per 3 che taglia a ricciolo sotto canestro.",
            p1: CGPoint(x: 0.67, y: 0.64),
            p2: CGPoint(x: 0.66, y: 0.22),
            p3: CGPoint(x: 0.42, y: 0.17),
            p4: CGPoint(x: 0.86, y: 0.40),
            p5: CGPoint(x: 0.29, y: 0.62),
            ballPosition: CGPoint(x: 0.29, y: 0.62),
            ballHolder: "5",
            activeScreens: [(from: CGPoint(x: 0.86, y: 0.40), to: CGPoint(x: 0.86, y: 0.34)),
                           (from: CGPoint(x: 0.66, y: 0.22), to: CGPoint(x: 0.66, y: 0.16))],
            activeCuts: [(from: CGPoint(x: 0.67, y: 0.64), to: CGPoint(x: 0.29, y: 0.62), label: "Pass 1->5"),
                         (from: CGPoint(x: 0.95, y: 0.48), to: CGPoint(x: 0.42, y: 0.17), label: "Taglio 3 su Stagger")]
        ),
        CourtKeyframe(
            phaseIndex: 3,
            phaseName: "Fase 3: Lettura su 3 Sotto Canestro o Uscita in Ala",
            description: "5 guarda subito 3 sotto il ferro dopo lo stagger. Se è chiusa, 3 prosegue il taglio uscendo in ala sinistra oltre l'arco e riceve il passaggio da 5.",
            p1: CGPoint(x: 0.67, y: 0.64),
            p2: CGPoint(x: 0.66, y: 0.22),
            p3: CGPoint(x: 0.15, y: 0.54),
            p4: CGPoint(x: 0.86, y: 0.40),
            p5: CGPoint(x: 0.29, y: 0.62),
            ballPosition: CGPoint(x: 0.15, y: 0.54),
            ballHolder: "3",
            activeScreens: [],
            activeCuts: [(from: CGPoint(x: 0.42, y: 0.17), to: CGPoint(x: 0.15, y: 0.54), label: "Uscita 3 in ala"),
                         (from: CGPoint(x: 0.29, y: 0.62), to: CGPoint(x: 0.15, y: 0.54), label: "Pass 5->3")]
        ),
        CourtKeyframe(
            phaseIndex: 4,
            phaseName: "Fase 4: Pick & Roll 5-3 & Blocco di 4 per 1",
            description: "5 porta un blocco sulla palla in ala sinistra per 3, che attacca in palleggio verso il centro della lunetta. Sul lato debole 4 sale a bloccare nello slot destro per 1.",
            p1: CGPoint(x: 0.72, y: 0.56),
            p2: CGPoint(x: 0.36, y: 0.18),
            p3: CGPoint(x: 0.46, y: 0.40),
            p4: CGPoint(x: 0.70, y: 0.56),
            p5: CGPoint(x: 0.25, y: 0.56),
            ballPosition: CGPoint(x: 0.46, y: 0.40),
            ballHolder: "3",
            activeScreens: [(from: CGPoint(x: 0.25, y: 0.56), to: CGPoint(x: 0.25, y: 0.50)),
                           (from: CGPoint(x: 0.70, y: 0.56), to: CGPoint(x: 0.70, y: 0.62))],
            activeCuts: [(from: CGPoint(x: 0.15, y: 0.54), to: CGPoint(x: 0.46, y: 0.40), label: "Penetrazione 3")]
        ),
        CourtKeyframe(
            phaseIndex: 5,
            phaseName: "Fase 5: Attacco Centrale in Lunetta & 4-Out Spacing",
            description: "3 al centro della lunetta può concludere o scaricare sull'arco: 5 si apre nello slot sinistro, 2 nell'angolo sinistro, 4 nello slot destro e 1 in ala bassa destra.",
            p1: CGPoint(x: 0.90, y: 0.34),
            p2: CGPoint(x: 0.10, y: 0.14),
            p3: CGPoint(x: 0.46, y: 0.40),
            p4: CGPoint(x: 0.70, y: 0.56),
            p5: CGPoint(x: 0.25, y: 0.56),
            ballPosition: CGPoint(x: 0.46, y: 0.40),
            ballHolder: "3",
            activeScreens: [],
            activeCuts: [(from: CGPoint(x: 0.72, y: 0.56), to: CGPoint(x: 0.90, y: 0.34), label: "Flare 1"),
                         (from: CGPoint(x: 0.36, y: 0.18), to: CGPoint(x: 0.10, y: 0.14), label: "Spaziatura 2")]
        )
    ]
    
    var currentKeyframes: [CourtKeyframe] {
        let upper = playName.uppercased()
        if upper.contains("BASSE") {
            return basseKeyframes
        } else if upper.contains("TRANSI") {
            return transiKeyframes
        } else if upper.contains("TINTA") {
            return tintaKeyframes
        } else {
            return latoKeyframes
        }
    }
    
    var currentFrame: CourtKeyframe {
        let frames = currentKeyframes
        let idx = min(max(0, currentStepIndex), frames.count - 1)
        return frames[idx]
    }
    
    var body: some View {
        VStack(spacing: 12) {
            // Header e controllo Fasi
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(currentFrame.phaseName)
                        .font(.headline)
                        .foregroundColor(.blue)
                    Spacer()
                    Text("Passo \(currentStepIndex + 1)/\(currentKeyframes.count)")
                        .font(.caption)
                        .bold()
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color.blue.opacity(0.12))
                        .cornerRadius(6)
                }
                
                Text(currentFrame.description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal)
            
            // Campo Pulito Ufficiale FIBA International (Nessun logo, massima chiarezza visiva)
            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height
                
                ZStack {
                    // Immagine regolamentare FIBA International
                    Image("FIBACourt")
                        .resizable()
                        .renderingMode(.original)
                        .aspectRatio(contentMode: .fill)
                        .frame(width: w, height: h)
                        .clipped()
                        .background(Color.white)
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.black.opacity(0.85), lineWidth: 1.5)
                        )
                    
                    // Frecce dei tagli (Cuts) - Rosso cremisi ad alta visibilità
                    ForEach(0..<currentFrame.activeCuts.count, id: \.self) { i in
                        let cut = currentFrame.activeCuts[i]
                        Path { path in
                            path.move(to: CGPoint(x: w * cut.from.x, y: h * cut.from.y))
                            path.addLine(to: CGPoint(x: w * cut.to.x, y: h * cut.to.y))
                        }
                        .stroke(Color(red: 0.88, green: 0.12, blue: 0.16), style: StrokeStyle(lineWidth: 2.4, dash: [5, 4]))
                    }
                    
                    // Barre dei blocchi (Screens) - Blu Navy solido
                    ForEach(0..<currentFrame.activeScreens.count, id: \.self) { i in
                        let sc = currentFrame.activeScreens[i]
                        Path { path in
                            path.move(to: CGPoint(x: w * sc.from.x - 8, y: h * sc.from.y))
                            path.addLine(to: CGPoint(x: w * sc.from.x + 8, y: h * sc.from.y))
                        }
                        .stroke(Color(red: 0.08, green: 0.20, blue: 0.50), lineWidth: 4.5)
                    }
                    
                    // Giocatrici ad alto contrasto (Rosso vivo + Bordo bianco)
                    PlayerToken(number: "1", position: CGPoint(x: w * currentFrame.p1.x, y: h * currentFrame.p1.y), isBallHolder: currentFrame.ballHolder == "1")
                    PlayerToken(number: "2", position: CGPoint(x: w * currentFrame.p2.x, y: h * currentFrame.p2.y), isBallHolder: currentFrame.ballHolder == "2")
                    PlayerToken(number: "3", position: CGPoint(x: w * currentFrame.p3.x, y: h * currentFrame.p3.y), isBallHolder: currentFrame.ballHolder == "3")
                    PlayerToken(number: "4", position: CGPoint(x: w * currentFrame.p4.x, y: h * currentFrame.p4.y), isBallHolder: currentFrame.ballHolder == "4")
                    PlayerToken(number: "5", position: CGPoint(x: w * currentFrame.p5.x, y: h * currentFrame.p5.y), isBallHolder: currentFrame.ballHolder == "5")
                    
                    // Pallone da basket arancione vivo con bordo nero
                    Circle()
                        .fill(Color.orange)
                        .frame(width: 14, height: 14)
                        .overlay(Circle().stroke(Color.black, lineWidth: 1.2))
                        .shadow(radius: 2)
                        .position(x: w * currentFrame.ballPosition.x, y: h * currentFrame.ballPosition.y)
                        .animation(.easeInOut(duration: 0.6), value: currentFrame.ballPosition)
                }
            }
            .frame(height: 260)
            .cornerRadius(10)
            .padding(.horizontal)
            
            // Controlli Video / Animazione (Play, Pause, Step Next/Prev, Fasi)
            VStack(spacing: 8) {
                HStack(spacing: 24) {
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.5)) {
                            if currentStepIndex > 0 {
                                currentStepIndex -= 1
                            } else {
                                currentStepIndex = currentKeyframes.count - 1
                            }
                        }
                    }) {
                        Image(systemName: "backward.fill")
                            .font(.title2)
                            .foregroundColor(.blue)
                    }
                    
                    Button(action: {
                        isPlaying.toggle()
                    }) {
                        ZStack {
                            Circle()
                                .fill(Color.blue)
                                .frame(width: 52, height: 52)
                                .shadow(radius: 3)
                            Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                                .font(.title)
                                .foregroundColor(.white)
                        }
                    }
                    
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.5)) {
                            advanceStep()
                        }
                    }) {
                        Image(systemName: "forward.fill")
                            .font(.title2)
                            .foregroundColor(.blue)
                    }
                }
                
                // Selettore Rapido delle Fasi
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(0..<currentKeyframes.count, id: \.self) { i in
                            Button(action: {
                                isPlaying = false
                                withAnimation(.easeInOut(duration: 0.5)) {
                                    currentStepIndex = i
                                }
                            }) {
                                Text(i == 0 ? "Setup" : "Fase \(i)")
                                    .font(.caption2)
                                    .bold()
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(currentStepIndex == i ? Color.blue : Color(.tertiarySystemFill))
                                    .foregroundColor(currentStepIndex == i ? .white : .primary)
                                    .cornerRadius(8)
                            }
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
        .onReceive(playTimer) { _ in
            if isPlaying {
                withAnimation(.easeInOut(duration: 0.8)) {
                    advanceStep()
                }
            }
        }
    }
    
    private func advanceStep() {
        if currentStepIndex < currentKeyframes.count - 1 {
            currentStepIndex += 1
        } else {
            currentStepIndex = 0
        }
    }
}
