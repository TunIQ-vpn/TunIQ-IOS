import SwiftUI

@main
struct TUNIQApp: App {
    var body: some Scene {
        WindowGroup { RootView() }
    }
}

struct TuniqTheme {
    static let bg = Color(red: 0.035, green: 0.045, blue: 0.055)
    static let panel = Color(red: 0.075, green: 0.09, blue: 0.105)
    static let panel2 = Color(red: 0.105, green: 0.125, blue: 0.14)
    static let accent = Color(red: 0.30, green: 0.95, blue: 0.58)
    static let muted = Color(red: 0.55, green: 0.61, blue: 0.64)
}

struct RootView: View {
    @State private var tab = 0
    var body: some View {
        TabView(selection: $tab) {
            HomeView().tabItem { Label("Главная", systemImage: "house.fill") }.tag(0)
            ServersView().tabItem { Label("Серверы", systemImage: "globe.europe.africa.fill") }.tag(1)
            StatsView().tabItem { Label("Статистика", systemImage: "chart.bar.fill") }.tag(2)
            SettingsView().tabItem { Label("Настройки", systemImage: "gearshape.fill") }.tag(3)
        }
        .tint(TuniqTheme.accent)
        .preferredColorScheme(.dark)
    }
}

struct TuniqCard<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        VStack(alignment: .leading, spacing: 12) { content }
            .padding(16).frame(maxWidth: .infinity, alignment: .leading)
            .background(TuniqTheme.panel, in: RoundedRectangle(cornerRadius: 22))
            .overlay(RoundedRectangle(cornerRadius: 22).stroke(.white.opacity(0.055), lineWidth: 1))
    }
}

struct PageTitle: View {
    let title: String
    var subtitle: String? = nil
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.system(size: 27, weight: .heavy, design: .rounded)).foregroundStyle(.white)
            if let subtitle { Text(subtitle).font(.caption).foregroundStyle(TuniqTheme.muted) }
        }.frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct HomeView: View {
    @State private var connected = false
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("TUNIQ").font(.system(size: 29, weight: .black, design: .rounded)).tracking(1.5)
                        Text("Свобода в сети").font(.caption).foregroundStyle(TuniqTheme.muted)
                    }
                    Spacer()
                    Image(systemName: "crown.fill").foregroundStyle(TuniqTheme.accent).padding(12).background(TuniqTheme.panel, in: Circle())
                }
                TuniqCard {
                    VStack(spacing: 13) {
                        ZStack {
                            Circle().fill(TuniqTheme.accent.opacity(connected ? 0.16 : 0.07)).frame(width: 190, height: 190).blur(radius: 18)
                            Circle().stroke(TuniqTheme.accent.opacity(0.22), lineWidth: 1).frame(width: 170, height: 170)
                            Circle().stroke(TuniqTheme.accent.opacity(0.5), lineWidth: 2).frame(width: 138, height: 138)
                            Image(systemName: connected ? "checkmark.shield.fill" : "power").font(.system(size: 48, weight: .light)).foregroundStyle(TuniqTheme.accent)
                        }.frame(maxWidth: .infinity)
                        Text(connected ? "Подключено" : "Защищённое соединение выключено").font(.headline)
                        Text(connected ? "Трафик проходит через VPN" : "Выбери сервер и включи защиту").font(.caption).foregroundStyle(TuniqTheme.muted)
                        Button { connected.toggle() } label: {
                            Text(connected ? "Отключить" : "Подключить").font(.headline).foregroundStyle(TuniqTheme.bg)
                                .frame(maxWidth: .infinity).padding(.vertical, 15).background(TuniqTheme.accent, in: Capsule())
                        }
                    }
                }
                TuniqCard {
                    HStack {
                        Label("Текущий сервер", systemImage: "globe")
                        Spacer()
                        Text("Не выбран").foregroundStyle(TuniqTheme.muted)
                    }
                    Divider().overlay(.white.opacity(0.08))
                    HStack {
                        Label("Задержка", systemImage: "waveform.path")
                        Spacer()
                        Text("—").foregroundStyle(TuniqTheme.muted)
                    }
                }
                Text("iOS-версия в разработке · VPN пока не подключён").font(.caption2).foregroundStyle(TuniqTheme.muted)
            }.padding(18)
        }.background(TuniqTheme.bg.ignoresSafeArea())
    }
}

struct ServerItem: Identifiable {
    let id = UUID(); let name: String; let country: String; let protocolName: String; let latency: String
}
struct ServersView: View {
    @State private var search = ""
    @State private var selected = ""
    private let servers = [ServerItem(name: "Germany · Frankfurt", country: "🇩🇪", protocolName: "VLESS", latency: "—"), ServerItem(name: "Netherlands · Amsterdam", country: "🇳🇱", protocolName: "VLESS", latency: "—"), ServerItem(name: "Finland · Helsinki", country: "🇫🇮", protocolName: "Hysteria2", latency: "—")]
    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                PageTitle(title: "Серверы", subtitle: "Выбери точку подключения")
                TuniqCard {
                    HStack { VStack(alignment: .leading, spacing: 5) { Text("ТВОЯ СЕТЬ ПО ВСЕМУ МИРУ").font(.caption2.bold()).tracking(1).foregroundStyle(TuniqTheme.accent); Text("\(servers.count) серверов").font(.title2.bold()); Text("Демо-список для проверки интерфейса").font(.caption).foregroundStyle(TuniqTheme.muted) }; Spacer(); Image(systemName: "globe.americas.fill").font(.system(size: 38)).foregroundStyle(TuniqTheme.accent) }
                }
                HStack { Image(systemName: "magnifyingglass").foregroundStyle(TuniqTheme.muted); TextField("Поиск по странам…", text: $search) }.padding(13).background(TuniqTheme.panel, in: RoundedRectangle(cornerRadius: 14))
                ForEach(servers.filter { search.isEmpty || $0.name.localizedCaseInsensitiveContains(search) }) { server in
                    Button { selected = server.id.uuidString } label: {
                        TuniqCard {
                            HStack(spacing: 12) {
                                Text(server.country).font(.title2)
                                VStack(alignment: .leading, spacing: 4) { Text(server.name).font(.subheadline.bold()).foregroundStyle(.white); Text(server.protocolName).font(.caption).foregroundStyle(TuniqTheme.muted) }
                                Spacer(); Text(server.latency).font(.caption.monospaced()).foregroundStyle(TuniqTheme.muted)
                                Image(systemName: selected == server.id.uuidString ? "checkmark.circle.fill" : "circle").foregroundStyle(TuniqTheme.accent)
                            }
                        }
                    }.buttonStyle(.plain)
                }
                Text("Пока демонстрационные записи. Реальные серверы подключим после переноса API/импорта подписок.").font(.caption2).foregroundStyle(TuniqTheme.muted)
            }.padding(18)
        }.background(TuniqTheme.bg.ignoresSafeArea())
    }
}

struct StatsView: View {
    var body: some View { ScrollView { VStack(spacing: 14) { PageTitle(title: "Статистика", subtitle: "Трафик и время в сети")
        TuniqCard { Text("ТВОЯ АКТИВНОСТЬ").font(.caption2.bold()).foregroundStyle(TuniqTheme.accent); HStack { metric("↓", "0 Б", "Получено"); Spacer(); metric("↑", "0 Б", "Отправлено") }; Divider().overlay(.white.opacity(0.08)); HStack { metric("◷", "00:00", "Время в сети"); Spacer(); metric("⌁", "—", "Задержка") } }
        Text("Статистика появится после реализации VPN-туннеля.").font(.caption).foregroundStyle(TuniqTheme.muted)
    }.padding(18) }.background(TuniqTheme.bg.ignoresSafeArea()) }
    func metric(_ symbol: String, _ value: String, _ label: String) -> some View { VStack(alignment: .leading, spacing: 5) { Text(symbol).foregroundStyle(TuniqTheme.accent); Text(value).font(.title2.bold()); Text(label).font(.caption).foregroundStyle(TuniqTheme.muted) } }
}

struct SettingsView: View {
    @State private var accent = 0
    private let colors: [Color] = [TuniqTheme.accent, .purple, .cyan, .pink, .orange]
    var body: some View { ScrollView { VStack(spacing: 14) { PageTitle(title: "Настройки", subtitle: "Оформление и параметры TUNIQ")
        TuniqCard { Text("Акцентный цвет").font(.headline); HStack(spacing: 18) { ForEach(colors.indices, id: \.self) { i in Circle().fill(colors[i]).frame(width: 32, height: 32).overlay(Circle().stroke(.white, lineWidth: accent == i ? 2 : 0).padding(-4)).onTapGesture { accent = i } } } }
        TuniqCard { setting("Мои подписки", "Пока не подключены", "crown"); Divider().overlay(.white.opacity(0.08)); setting("Импорт конфигурации", "В разработке", "square.and.arrow.down"); Divider().overlay(.white.opacity(0.08)); setting("О приложении", "TUNIQ iOS · Prototype", "info.circle") }
        Text("Это первый UI-прототип. VPN, подписки и сетевые функции ещё не реализованы.").font(.caption).foregroundStyle(TuniqTheme.muted)
    }.padding(18) }.background(TuniqTheme.bg.ignoresSafeArea()) }
    func setting(_ title: String, _ detail: String, _ icon: String) -> some View { HStack { Image(systemName: icon).foregroundStyle(TuniqTheme.accent).frame(width: 25); VStack(alignment: .leading) { Text(title); Text(detail).font(.caption).foregroundStyle(TuniqTheme.muted) }; Spacer(); Image(systemName: "chevron.right").font(.caption).foregroundStyle(TuniqTheme.muted) } }
}
