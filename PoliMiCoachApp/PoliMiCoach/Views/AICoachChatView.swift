import SwiftUI

struct AICoachChatView: View {
    @State private var messages: [ChatMessage] = [
        ChatMessage(isUser: false, text: "Ciao Polimitica! Sono il tuo Coach AI. Hai dubbi sui nostri schemi (BASSE, TRANSI) o sulle rimesse (TINTA, LATO)? Scrivimi qui sotto!")
    ]
    @State private var inputText: String = ""
    
    let quickPrompts = [
        "Spiegami BASSE",
        "Come funziona TRANSI?",
        "Rimessa TINTA",
        "Rimessa LATO"
    ]
    
    var body: some View {
        NavigationStack {
            ZStack {
                PoliMiPageBackground()
                
                VStack {
                    // Quick suggestions
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(quickPrompts, id: \.self) { prompt in
                                Button(action: {
                                    sendMessage(text: prompt)
                                }) {
                                    Text(prompt)
                                        .font(.caption)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .background(Color.blue.opacity(0.15))
                                        .foregroundColor(.blue)
                                        .cornerRadius(12)
                                }
                            }
                        }
                        .padding(.horizontal)
                        .padding(.top, 6)
                    }
                    
                    // Chat history
                    ScrollViewReader { proxy in
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                ForEach(messages) { msg in
                                    HStack {
                                        if msg.isUser { Spacer() }
                                        
                                        VStack(alignment: msg.isUser ? .trailing : .leading, spacing: 4) {
                                            Text(msg.text)
                                                .padding(.horizontal, 14)
                                                .padding(.vertical, 10)
                                                .background(msg.isUser ? AnyShapeStyle(Color.blue) : AnyShapeStyle(.ultraThinMaterial))
                                                .foregroundColor(msg.isUser ? .white : .primary)
                                                .cornerRadius(16)
                                        }
                                        
                                        if !msg.isUser { Spacer() }
                                    }
                                    .padding(.horizontal)
                                }
                            }
                            .padding(.vertical)
                        }
                    }
                    
                    // Input bar
                    HStack(spacing: 8) {
                        TextField("Chiedi al tuo assistente...", text: $inputText)
                            .padding(10)
                            .background(.ultraThinMaterial)
                            .cornerRadius(20)
                        
                        Button(action: {
                            guard !inputText.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                            sendMessage(text: inputText)
                            inputText = ""
                        }) {
                            Image(systemName: "arrow.up.circle.fill")
                                .font(.system(size: 32))
                                .foregroundColor(.blue)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 8)
                }
            }
            .navigationTitle("Coach AI Assistant")
        }
    }
    
    func sendMessage(text: String) {
        messages.append(ChatMessage(isUser: true, text: text))
        
        // Risposta intelligente simulata locale (in attesa di eventuale API key online)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            let reply: String
            let lower = text.lowercased()
            if lower.contains("basse") {
                reply = "BASSE parte a Rombo: 1 in punta, 2 sotto al ferro, 3 in lunetta, 5 tacca SX, 4 tacca DX. 5 blocca per 2 (che esce in ala SX) e 4 blocca per 3 (ala DX). Palla a 2, poi cross-screen di 5 per 4 sotto canestro, down-screen di 1 per 5 che esce in punta, 3 blocca per 1 che risale in ala DX e Pick & Roll finale 5-1 con 4 spaziata in angolo!"
            } else if lower.contains("transi") {
                reply = "In TRANSI costruiamo il Triangolo a destra (1 ala, 3 angolo, 5 post basso) con 4 a rimorchio in punta e 2 aperta a sinistra. Palla a 4 (sguardo subito a 5 per Alto-Basso), poi hand-off 4 per 2, Pick & Roll con flash di 5 al gomito e reset continuo del triangolo!"
            } else if lower.contains("tinta") {
                reply = "TINTA è la rimessa da fondo a sinistra con 1: 5 e 4 portano un doppio blocco (stagger) per 3 che esce in ala bassa SX. 5 si apre in lunetta e taglia forte al ferro (3 opzioni di rimessa: 5 al ferro, 4 in post, 3 in ala). Se palla a 3, 4 blocca per 1 che risale in punta e ci allineiamo subito a Rombo per BASSE!"
            } else if lower.contains("lato") {
                reply = "LATO è la rimessa laterale destra con 3: 4 porta un blocco verticale per 1 che esce nello slot DX e riceve. 1 ribalta a 5 a sinistra, mentre 4 e 2 portano un doppio blocco (stagger) per il taglio a ricciolo di 3 sotto il ferro (o uscita in ala SX per il Pick & Roll con 5)!"
            } else {
                reply = "Ottima domanda! Puoi chiedermi i movimenti precisi di BASSE, TRANSI, TINTA o LATO, oppure riguardare le animazioni passo-passo nella sezione Playbook."
            }
            messages.append(ChatMessage(isUser: false, text: reply))
        }
    }
}
