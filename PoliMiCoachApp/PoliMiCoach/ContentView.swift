import SwiftUI

struct ContentView: View {
    @ObservedObject private var auth = AuthManager.shared
    @State private var selectedTab = 0
    
    var body: some View {
        Group {
            if auth.role == nil {
                LoginView()
            } else if auth.isCoach && auth.selectedCoachName == nil {
                CoachIdentityPickerView()
            } else if auth.isPlayer && auth.selectedPlayerNumber == nil {
                PlayerIdentityPickerView()
            } else if auth.isPlayer && !auth.hasCompletedOnboarding {
                WelcomeTutorialView()
                    .transition(.opacity.combined(with: .scale(scale: 0.97)))
            } else {
                TabView(selection: $selectedTab) {
                    RosterView()
                        .tabItem {
                            Label(auth.isPlayer ? "Statistiche" : "Roster", systemImage: auth.isPlayer ? "chart.bar.fill" : "person.3.fill")
                        }
                        .tag(0)
                    
                    PlaybookView()
                        .tabItem {
                            Label("Playbook", systemImage: "sportscourt.fill")
                        }
                        .tag(1)
                    
                    if auth.isCoach {
                        PracticeView()
                            .tabItem {
                                Label("Partita Live", systemImage: "stopwatch.fill")
                            }
                            .tag(2)
                    }
                    
                    GamesView()
                        .tabItem {
                            Label("Partite", systemImage: "trophy.fill")
                        }
                        .tag(3)
                    
                    if auth.isPlayer {
                        AICoachChatView()
                            .tabItem {
                                Label("Coach AI", systemImage: "brain.head.profile")
                            }
                            .tag(4)
                    }
                }
                .tint(.blue)
                .onChange(of: auth.role) {
                    selectedTab = 0
                }
            }
        }
        .animation(.easeInOut(duration: 0.35), value: auth.hasCompletedOnboarding)
        .animation(.easeInOut(duration: 0.3), value: auth.role)
    }
}

// MARK: - Schermata di Login (Coach o Giocatrice)
struct LoginView: View {
    @ObservedObject private var auth = AuthManager.shared
    @State private var username: String = ""
    @State private var password: String = ""
    @State private var showError: Bool = false
    
    var body: some View {
        ZStack {
            // Sfondo solo blu PoliMi (senza il logo in trasparenza dietro)
            PoliMiSolidBlueBackground()
            
            VStack(spacing: 24) {
                Spacer()
                
                // Logo + Titolo
                VStack(spacing: 12) {
                    Image("TeamLogo")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 110, height: 110)
                        .clipShape(Circle())
                        .shadow(color: .black.opacity(0.35), radius: 12)
                    
                    Text("PolimiticAPP")
                        .font(.system(size: 32, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                    
                    Text("Accedi come Coach o Giocatrice")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(.white.opacity(0.8))
                }
                
                // Box Credenziali
                VStack(spacing: 14) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("USERNAME")
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .foregroundColor(.secondary)
                        TextField("Inserisci username", text: $username)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .padding(12)
                            .background(Color.primary.opacity(0.06))
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    
                    VStack(alignment: .leading, spacing: 6) {
                        Text("PASSWORD")
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .foregroundColor(.secondary)
                        SecureField("Inserisci password", text: $password)
                            .padding(12)
                            .background(Color.primary.opacity(0.06))
                            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    }
                    
                    if showError {
                        Text("Username o password non validi.")
                            .font(.system(size: 12, weight: .semibold, design: .rounded))
                            .foregroundColor(.red)
                    }
                    
                    Button(action: {
                        let ok = auth.login(username: username, password: password)
                        showError = !ok
                    }) {
                        Text("Accedi")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.primary)
                            .foregroundColor(Color(.systemBackground))
                            .clipShape(Capsule())
                    }
                    .padding(.top, 4)
                }
                .padding(20)
                .background(.ultraThinMaterial)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(Color.white.opacity(0.18), lineWidth: 1)
                )
                .padding(.horizontal, 24)
                
                Spacer()
            }
        }
    }
}

// MARK: - Scelta Coach dopo il Login Coach (Carlo Simone / Niccolò Casoli)
struct CoachIdentityPickerView: View {
    @ObservedObject private var auth = AuthManager.shared
    
    var body: some View {
        NavigationStack {
            ZStack {
                PoliMiPageBackground()
                
                VStack(spacing: 18) {
                    Spacer()
                    
                    VStack(spacing: 6) {
                        Image("TeamLogo")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 90, height: 90)
                            .clipShape(Circle())
                            .shadow(color: .black.opacity(0.3), radius: 10)
                        
                        Text("Chi è in panchina?")
                            .font(.system(size: 26, weight: .black, design: .rounded))
                            .foregroundColor(.white)
                            .padding(.top, 6)
                        
                        Text("Seleziona il tuo profilo Coach")
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                            .foregroundColor(.white.opacity(0.85))
                    }
                    
                    VStack(spacing: 12) {
                        ForEach(AuthManager.availableCoaches, id: \.self) { coachName in
                            Button(action: {
                                withAnimation {
                                    auth.selectCoach(name: coachName)
                                }
                            }) {
                                HStack(spacing: 14) {
                                    Image(systemName: "person.badge.shield.checkmark.fill")
                                        .font(.title2)
                                        .foregroundColor(.cyan)
                                        .frame(width: 48, height: 48)
                                        .background(Color.cyan.opacity(0.16))
                                        .clipShape(Circle())
                                    
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(coachName)
                                            .font(.system(size: 19, weight: .bold, design: .rounded))
                                            .foregroundColor(.primary)
                                        Text("Coach • PoliMi Basket Femminile")
                                            .font(.system(size: 12, weight: .medium, design: .rounded))
                                            .foregroundColor(.secondary)
                                    }
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chevron.right")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                .padding(16)
                                .background(.ultraThinMaterial)
                                .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                                        .stroke(Color.white.opacity(0.16), lineWidth: 1)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    Spacer()
                }
            }
            .navigationTitle("Seleziona Coach")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Esci") {
                        auth.logout()
                    }
                    .font(.caption)
                    .bold()
                }
            }
        }
    }
}

// MARK: - Scelta Giocatrice dopo il Login Giocatrici
struct PlayerIdentityPickerView: View {
    @ObservedObject private var auth = AuthManager.shared
    let roster = LivePlayerStat.defaultPoliMiRoster.sorted { $0.number < $1.number }
    
    var body: some View {
        NavigationStack {
            ZStack {
                PoliMiPageBackground()
                
                ScrollView {
                    VStack(spacing: 12) {
                        VStack(spacing: 6) {
                            Text("Chi sei?")
                                .font(.system(size: 26, weight: .black, design: .rounded))
                                .foregroundColor(.white)
                            Text("Seleziona il tuo nome dal roster per vedere in grande le tue statistiche")
                                .font(.system(size: 13, weight: .medium, design: .rounded))
                                .foregroundColor(.white.opacity(0.85))
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)
                        }
                        .padding(.vertical, 10)
                        
                        ForEach(roster) { player in
                            Button(action: {
                                withAnimation {
                                    auth.selectPlayer(number: player.number)
                                }
                            }) {
                                HStack(spacing: 14) {
                                    Text("#\(player.number)")
                                        .font(.system(size: 17, weight: .bold, design: .monospaced))
                                        .frame(width: 46, height: 46)
                                        .background(Color.primary.opacity(0.08))
                                        .foregroundColor(.primary)
                                        .clipShape(Circle())
                                    
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(player.name)
                                            .font(.system(size: 17, weight: .bold, design: .rounded))
                                            .foregroundColor(.primary)
                                        Text(player.primaryRole)
                                            .font(.system(size: 12, weight: .medium, design: .rounded))
                                            .foregroundColor(.secondary)
                                    }
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chevron.right")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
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
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 12)
                }
            }
            .navigationTitle("Seleziona Profilo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Esci") {
                        auth.logout()
                    }
                    .font(.caption)
                    .bold()
                }
            }
        }
    }
}

// MARK: - Transizione di Benvenuto & Breve Tutorial per le Polimitiche
struct WelcomeTutorialView: View {
    @ObservedObject private var auth = AuthManager.shared
    @State private var appearAnimated: Bool = false
    
    var playerDisplayName: String {
        guard let num = auth.selectedPlayerNumber,
              let p = LivePlayerStat.defaultPoliMiRoster.first(where: { $0.number == num }) else {
            return "Polimitica"
        }
        let first = p.name.split(separator: " ").first.map(String.init) ?? p.name
        return "\(first) (#\(p.number))"
    }
    
    var body: some View {
        ZStack {
            PoliMiSolidBlueBackground()
            
            ScrollView {
                VStack(spacing: 22) {
                    // Intestazione animata di Benvenuto
                    VStack(spacing: 12) {
                        Image("TeamLogo")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 96, height: 96)
                            .clipShape(Circle())
                            .shadow(color: .black.opacity(0.35), radius: 12)
                            .scaleEffect(appearAnimated ? 1.0 : 0.75)
                            .opacity(appearAnimated ? 1.0 : 0.0)
                        
                        Text("Benvenuta Polimitica\nnella tua PolimiticAPP!")
                            .font(.system(size: 27, weight: .black, design: .rounded))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .offset(y: appearAnimated ? 0 : 12)
                            .opacity(appearAnimated ? 1.0 : 0.0)
                        
                        Text("Ciao \(playerDisplayName) • Ecco cosa puoi fare:")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundColor(.cyan)
                            .opacity(appearAnimated ? 1.0 : 0.0)
                    }
                    .padding(.top, 26)
                    
                    // Breve Tutorial in 3 Card chiare
                    VStack(spacing: 12) {
                        TutorialStepCard(
                            icon: "chart.bar.fill",
                            color: .cyan,
                            title: "1. Le Tue Statistiche in Grande",
                            description: "Nella schermata Statistiche vedi subito in evidenza i tuoi Tiri Liberi (%), Rimbalzi e Falli della stagione, e subito sotto quelli del resto della squadra."
                        )
                        
                        TutorialStepCard(
                            icon: "sportscourt.fill",
                            color: .orange,
                            title: "2. Playbook & Rimesse Animate",
                            description: "Nella sezione Playbook puoi ripassare gli schemi (BASSE, TRANSI) e le rimesse (TINTA, LATO) passo dopo passo sul campo FIBA."
                        )
                        
                        TutorialStepCard(
                            icon: "calendar.badge.clock",
                            color: .green,
                            title: "3. Calendario, Note dei Coach & Sync",
                            description: "Controlla date, orari, palestre, risultati (VINTA/PERSA) e leggi le note firmate da Coach Carlo e Coach Niccolò. Premi Sync in alto per aggiornare tutto in tempo reale!"
                        )
                    }
                    .padding(.horizontal, 18)
                    .offset(y: appearAnimated ? 0 : 18)
                    .opacity(appearAnimated ? 1.0 : 0.0)
                    
                    // Pulsante Entra nella Home
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.35)) {
                            auth.completeOnboarding()
                        }
                    }) {
                        HStack(spacing: 8) {
                            Text("Entra in PolimiticAPP")
                            Image(systemName: "arrow.right")
                        }
                        .font(.system(size: 16, weight: .black, design: .rounded))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(Color.white)
                        .foregroundColor(Color(red: 0.02, green: 0.14, blue: 0.34))
                        .clipShape(Capsule())
                        .shadow(color: .black.opacity(0.25), radius: 8, y: 4)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 6)
                    .padding(.bottom, 28)
                }
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                appearAnimated = true
            }
        }
    }
}

struct TutorialStepCard: View {
    let icon: String
    let color: Color
    let title: String
    let description: String
    
    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
                .frame(width: 42, height: 42)
                .background(color.opacity(0.18))
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                Text(description)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundColor(.white.opacity(0.82))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.white.opacity(0.15), lineWidth: 1)
        )
    }
}
