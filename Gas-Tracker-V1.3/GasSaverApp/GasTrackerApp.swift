// xcode: set sdk=iOS

import SwiftUI
import MapKit
import SwiftData

@main
struct GasTrackerApp: App {
    @StateObject private var app = GasAppState()
    @State private var session = SessionStore()
    var body: some Scene {
        WindowGroup { AppGateView().environmentObject(app).environment(session).preferredColorScheme(.dark) }
            .modelContainer(for: Vehicle.self)
    }
}

struct AppGateView: View {
    @Environment(SessionStore.self) private var session

    var body: some View {
        Group {
            if session.isLoading {
                ZStack {
                    Style.bg.ignoresSafeArea()
                    ProgressView("Loading GasTracker…").tint(Style.green)
                }
            } else if session.isSignedIn {
                MainView()
            } else {
                AuthView()
            }
        }
        .task {
            if session.isLoading { await session.restoreSession() }
        }
    }
}

enum Fuel: String, CaseIterable, Identifiable { case regular = "Regular", premium = "Premium", diesel = "Diesel"; var id: String { rawValue } }
enum Tab: String, CaseIterable, Identifiable { case explore = "Explore", saved = "Saved", history = "History", vehicle = "Vehicle"; var id: String { rawValue }; var icon: String { switch self { case .explore: "map.fill"; case .saved: "bookmark.fill"; case .history: "chart.bar.fill"; case .vehicle: "car.side.fill" } } }
struct Station: Identifiable, Hashable {
    let id: Int; let name, address: String; let coordinate: CLLocationCoordinate2D
    let regular, premium, diesel, miles: Double; let minutes: Int; let rating: Double
    func price(_ fuel: Fuel) -> Double { switch fuel { case .regular: regular; case .premium: premium; case .diesel: diesel } }
    static func == (a: Station, b: Station) -> Bool { a.id == b.id }
    func hash(into h: inout Hasher) { h.combine(id) }
}
@MainActor final class GasAppState: ObservableObject {
    @Published var tab: Tab = .explore
    @Published var fuel: Fuel = .regular
    @Published var selected: Station?
    @Published var saved: Set<Int> = [2]
    @Published var navigating = false
    @Published var showList = false
    @Published var vehicleMake = "Toyota"
    @Published var vehicleModel = "Camry Hybrid"
    @Published var vehicleYear = "2024"
    @Published var vehicleMPG = "46"
    let stations: [Station] = [
        .init(id: 1, name: "Chevron", address: "2110 N Bellflower Blvd", coordinate: .init(latitude: 33.7998, longitude: -118.1252), regular: 4.49, premium: 5.09, diesel: 4.75, miles: 1.4, minutes: 6, rating: 4.3),
        .init(id: 2, name: "Shell", address: "5500 E 2nd St", coordinate: .init(latitude: 33.7598, longitude: -118.1326), regular: 4.19, premium: 4.89, diesel: 4.59, miles: 2.1, minutes: 8, rating: 4.5),
        .init(id: 3, name: "ARCO", address: "3890 Lakewood Blvd", coordinate: .init(latitude: 33.8310, longitude: -118.1422), regular: 4.05, premium: 4.75, diesel: 4.39, miles: 3.8, minutes: 11, rating: 4.1),
        .init(id: 4, name: "76", address: "2220 Palo Verde Ave", coordinate: .init(latitude: 33.7983, longitude: -118.1068), regular: 4.35, premium: 4.95, diesel: 4.65, miles: 2.7, minutes: 9, rating: 4.2),
        .init(id: 5, name: "Mobil", address: "6400 E Pacific Coast Hwy", coordinate: .init(latitude: 33.7821, longitude: -118.1133), regular: 4.59, premium: 5.19, diesel: 4.85, miles: 3.2, minutes: 10, rating: 4.4)
    ]
    var cheapest: Station? { stations.sorted { $0.price(fuel) < $1.price(fuel) }.first }
    func toggleSaved(_ station: Station) { if saved.contains(station.id) { saved.remove(station.id) } else { saved.insert(station.id) } }
}

enum Style {
    static let bg = Color(red: 0.035, green: 0.075, blue: 0.105)
    static let card = Color(red: 0.055, green: 0.12, blue: 0.15)
    static let green = Color(red: 0.20, green: 0.92, blue: 0.55)
    static let muted = Color(red: 0.58, green: 0.68, blue: 0.72)
}

struct MainView: View {
    @EnvironmentObject var app: GasAppState
    var body: some View {
        ZStack(alignment: .bottom) {
            Style.bg.ignoresSafeArea()
            Group { switch app.tab { case .explore: ExploreView(); case .saved: SavedView(); case .history: HistoryView(); case .vehicle: VehicleTabView() } }
            HStack(spacing: 0) {
                ForEach(Tab.allCases) { tab in Button { withAnimation(.snappy) { app.tab = tab } } label: {
                    VStack(spacing: 5) { Image(systemName: tab.icon).font(.system(size: 18, weight: .semibold)); Text(tab.rawValue).font(.system(size: 10, weight: .medium)) }
                        .foregroundStyle(app.tab == tab ? Style.green : Style.muted).frame(maxWidth: .infinity).padding(.top, 11).padding(.bottom, 8)
                }.buttonStyle(.plain) }
            }.background(.ultraThinMaterial).overlay(alignment: .top) { Rectangle().fill(.white.opacity(0.08)).frame(height: 1) }
        }
        .sheet(item: $app.selected) { station in StationSheet(station: station) }
    }
}

struct ExploreView: View {
    @EnvironmentObject var app: GasAppState
    @State private var camera: MapCameraPosition = .region(.init(center: .init(latitude: 33.795, longitude: -118.128), span: .init(latitudeDelta: 0.075, longitudeDelta: 0.075)))
    var body: some View {
        ZStack(alignment: .top) {
            Map(position: $camera) {
                ForEach(app.stations) { s in Annotation("", coordinate: s.coordinate, anchor: .bottom) {
                    Button { app.selected = s } label: { Text(String(format: "$%.2f", s.price(app.fuel))).font(.system(size: 12, weight: .bold, design: .rounded)).foregroundStyle(.black).padding(.horizontal, 10).padding(.vertical, 7).background(s.price(app.fuel) < 4.2 ? Style.green : (s.price(app.fuel) < 4.5 ? .orange : .red), in: Capsule()).overlay(Capsule().stroke(.white.opacity(0.8), lineWidth: 1)).shadow(color: .black.opacity(0.3), radius: 5, y: 3) }.buttonStyle(.plain)
                } }
                UserAnnotation()
            }.mapStyle(.standard(elevation: .realistic, pointsOfInterest: .excludingAll, showsTraffic: false)).mapControls { MapCompass(); MapScaleView() }.ignoresSafeArea(edges: .top)
            VStack(spacing: 10) {
                HStack(spacing: 10) {
                    Image(systemName: "location.fill").foregroundStyle(Style.green)
                    VStack(alignment: .leading, spacing: 2) { Text("NEAR YOU").font(.system(size: 9, weight: .bold)).tracking(1.2).foregroundStyle(Style.muted); Text("Long Beach, CA").font(.system(size: 15, weight: .semibold)) }
                    Spacer()
                    Button { app.showList.toggle() } label: { Image(systemName: app.showList ? "map" : "list.bullet").foregroundStyle(Style.green).frame(width: 40, height: 40).background(Style.green.opacity(0.12), in: Circle()) }
                }.padding(12).background(Style.bg.opacity(0.94), in: RoundedRectangle(cornerRadius: 18))
                HStack(spacing: 7) { ForEach(Fuel.allCases) { f in Button { app.fuel = f } label: { Text(f.rawValue).font(.system(size: 12, weight: .semibold)).foregroundStyle(app.fuel == f ? .black : .white).padding(.horizontal, 13).padding(.vertical, 9).background(app.fuel == f ? Style.green : Style.bg.opacity(0.94), in: Capsule()) } }; Spacer(); Text("LOWEST FIRST").font(.system(size: 9, weight: .bold)).tracking(0.7).foregroundStyle(Style.muted) }
                if app.showList { ScrollView { VStack(spacing: 8) { ForEach(app.stations.sorted { $0.price(app.fuel) < $1.price(app.fuel) }) { s in Button { app.selected = s } label: { StationRow(station: s) }.buttonStyle(.plain) } }.padding(10) }.frame(maxHeight: 300).background(Style.bg.opacity(0.97), in: RoundedRectangle(cornerRadius: 18)) }
            }.padding(.horizontal, 15).padding(.top, 8)
            VStack { Spacer(); if app.navigating { HStack { Image(systemName: "arrow.up").font(.title2.bold()).foregroundStyle(Style.green); VStack(alignment: .leading) { Text("Continue straight").font(.headline); Text("1.2 mi · 6 min remaining").font(.caption).foregroundStyle(Style.muted) }; Spacer(); Button("End") { app.navigating = false }.foregroundStyle(.red).font(.subheadline.bold()) }.padding(16).background(Style.bg.opacity(0.97), in: RoundedRectangle(cornerRadius: 18)).padding(.horizontal, 15) } else if let s = app.cheapest { HStack(spacing: 12) { Image(systemName: "fuelpump.fill").foregroundStyle(Style.green).frame(width: 46, height: 46).background(Style.green.opacity(0.12), in: RoundedRectangle(cornerRadius: 12)); VStack(alignment: .leading, spacing: 3) { Text("BEST PRICE NEARBY").font(.system(size: 9, weight: .bold)).tracking(1).foregroundStyle(Style.muted); Text(s.name).font(.system(size: 16, weight: .bold)); Text("\(s.miles, specifier: "%.1f") mi · \(s.minutes) min drive").font(.system(size: 11)).foregroundStyle(Style.muted) }; Spacer(); VStack(alignment: .trailing, spacing: 2) { Text(String(format: "$%.2f", s.price(app.fuel))).font(.system(size: 21, weight: .bold, design: .rounded)).foregroundStyle(Style.green); Text("/ gallon").font(.system(size: 10)).foregroundStyle(Style.muted) } }.padding(14).background(Style.bg.opacity(0.97), in: RoundedRectangle(cornerRadius: 20)).padding(.horizontal, 15).onTapGesture { app.selected = s } } }.padding(.bottom, 72)
        }
    }
}

struct StationRow: View {
    @EnvironmentObject var app: GasAppState; let station: Station
    var body: some View { HStack(spacing: 11) { Image(systemName: "fuelpump.fill").foregroundStyle(Style.green).frame(width: 38, height: 38).background(Style.green.opacity(0.12), in: RoundedRectangle(cornerRadius: 11)); VStack(alignment: .leading, spacing: 3) { Text(station.name).font(.system(size: 14, weight: .bold)); Text("\(station.miles, specifier: "%.1f") mi · \(station.address)").font(.system(size: 10)).foregroundStyle(Style.muted).lineLimit(1) }; Spacer(); Text(String(format: "$%.2f", station.price(app.fuel))).font(.system(size: 16, weight: .bold, design: .rounded)).foregroundStyle(Style.green) }.padding(10).background(Style.card, in: RoundedRectangle(cornerRadius: 14)) }
}

struct StationSheet: View {
    @EnvironmentObject var app: GasAppState; @Environment(\.dismiss) var dismiss; let station: Station
    var body: some View { VStack(alignment: .leading, spacing: 17) {
        Capsule().fill(.white.opacity(0.2)).frame(width: 38, height: 5).frame(maxWidth: .infinity).padding(.top, 9)
        HStack(alignment: .top) { Image(systemName: "fuelpump.fill").font(.title2).foregroundStyle(Style.green).frame(width: 52, height: 52).background(Style.green.opacity(0.12), in: RoundedRectangle(cornerRadius: 15)); VStack(alignment: .leading, spacing: 4) { Text(station.name).font(.title2.bold()); Text(station.address).font(.subheadline).foregroundStyle(Style.muted); Text("\(station.miles, specifier: "%.1f") mi · \(station.minutes) min · ★ \(station.rating, specifier: "%.1f")").font(.caption).foregroundStyle(Style.muted) }; Spacer(); Button { app.toggleSaved(station) } label: { Image(systemName: app.saved.contains(station.id) ? "bookmark.fill" : "bookmark").foregroundStyle(Style.green).font(.title3).padding(8) } }
        Text("FUEL PRICES").font(.caption.bold()).tracking(1).foregroundStyle(Style.muted)
        HStack { PriceBox(name: "Regular", price: station.regular); PriceBox(name: "Premium", price: station.premium); PriceBox(name: "Diesel", price: station.diesel) }
        Label("Open 24 hours", systemImage: "clock").font(.caption).foregroundStyle(Style.muted)
        Button { app.navigating = true; app.tab = .explore; dismiss() } label: { Label("Navigate to station", systemImage: "arrow.triangle.turn.up.right.diamond.fill").font(.headline).frame(maxWidth: .infinity).padding(15).background(Style.green, in: RoundedRectangle(cornerRadius: 14)).foregroundStyle(.black) }
        Button { app.toggleSaved(station) } label: { Label(app.saved.contains(station.id) ? "Saved to favorites" : "Save station", systemImage: "bookmark").font(.subheadline.weight(.semibold)).frame(maxWidth: .infinity).padding(10).foregroundStyle(Style.green) }
        Spacer(minLength: 0)
    }.padding(.horizontal, 20).background(Style.bg.ignoresSafeArea()).presentationDetents([.height(405), .medium]).presentationDragIndicator(.hidden) }
}
struct PriceBox: View { let name: String; let price: Double; var body: some View { VStack(spacing: 6) { Text(name).font(.caption).foregroundStyle(Style.muted); Text(String(format: "$%.2f", price)).font(.headline.bold()).foregroundStyle(Style.green) }.frame(maxWidth: .infinity).padding(12).background(Style.card, in: RoundedRectangle(cornerRadius: 14)) } }

struct SavedView: View {
    @EnvironmentObject var app: GasAppState
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Header(title: "Saved stations", subtitle: "Your go-to stops, all in one place")
            if app.stations.filter({ app.saved.contains($0.id) }).isEmpty {
                Empty(icon: "bookmark", title: "No saved stations yet", message: "Save a station to keep it here.")
            } else {
                ScrollView {
                    VStack(spacing: 10) {
                        ForEach(app.stations.filter { app.saved.contains($0.id) }) { station in
                            Button { app.selected = station } label: { StationRow(station: station) }
                                .buttonStyle(.plain)
                        }
                    }
                }
            }
            Spacer()
        }
        .padding(20)
        .padding(.bottom, 68)
    }
}

struct HistoryView: View {
    let stops: [(String, String, Double)] = [("Chevron", "Oct 28 · 12.4 gal", 50.34), ("Shell", "Oct 20 · 11.8 gal", 49.44), ("ARCO", "Oct 12 · 13.1 gal", 53.05)]
    private let weeklySpend: [CGFloat] = [0.42, 0.68, 0.55, 0.82, 0.61, 0.94]
    private let weekLabels = ["Sep 22", "Sep 29", "Oct 6", "Oct 13", "Oct 20", "Oct 27"]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 17) {
                Header(title: "Fuel history", subtitle: "Your driving costs at a glance")
                HStack(spacing: 12) {
                    Metric(title: "October spend", value: "$186.42", icon: "dollarsign.circle.fill")
                    Metric(title: "Fill-ups", value: "4", icon: "fuelpump.fill")
                }
                VStack(alignment: .leading, spacing: 15) {
                    HStack {
                        Text("Spending trend").font(.headline)
                        Spacer()
                        Text("LAST 6 WEEKS").font(.system(size: 9, weight: .bold)).foregroundStyle(Style.muted)
                    }
                    HStack(alignment: .bottom, spacing: 12) {
                        ForEach(weeklySpend.indices, id: \.self) { index in
                            VStack(spacing: 6) {
                                RoundedRectangle(cornerRadius: 6).fill(Style.green.gradient).frame(height: 100 * weeklySpend[index])
                                Text(weekLabels[index]).font(.system(size: 8)).foregroundStyle(Style.muted)
                            }
                            .frame(maxWidth: .infinity)
                        }
                    }
                    .frame(height: 128, alignment: .bottom)
                }
                .padding(15)
                .background(Style.card, in: RoundedRectangle(cornerRadius: 18))

                Text("RECENT FILL-UPS").font(.caption.bold()).tracking(1).foregroundStyle(Style.muted)
                ForEach(stops, id: \.0) { stop in
                    HStack {
                        Image(systemName: "fuelpump.fill").foregroundStyle(Style.green)
                            .frame(width: 40, height: 40)
                            .background(Style.green.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))
                        VStack(alignment: .leading) {
                            Text(stop.0).font(.subheadline.bold())
                            Text(stop.1).font(.caption).foregroundStyle(Style.muted)
                        }
                        Spacer()
                        Text(String(format: "$%.2f", stop.2)).font(.subheadline.bold())
                    }
                    .padding(12)
                    .background(Style.card, in: RoundedRectangle(cornerRadius: 16))
                }
            }
            .padding(20)
            .padding(.bottom, 68)
        }
    }
}

struct VehicleView: View {
    @EnvironmentObject var app: GasAppState
    @State private var edit = false
    var body: some View { ScrollView { VStack(alignment: .leading, spacing: 18) { Header(title: "Your vehicle", subtitle: "Fuel estimates tailored to your car"); VStack(alignment: .leading, spacing: 15) { HStack { Spacer(); Image(systemName: "car.side.fill").font(.system(size: 76)).foregroundStyle(Style.green.opacity(0.85)); Spacer() }.padding(.vertical, 6); VStack(alignment: .leading, spacing: 4) { Text("\(app.vehicleYear) \(app.vehicleMake) \(app.vehicleModel)").font(.title3.bold()); Text("PRIMARY VEHICLE").font(.system(size: 9, weight: .bold)).tracking(1).foregroundStyle(Style.green) }; Divider().overlay(.white.opacity(0.1)); HStack { Spec(label: "Fuel type", value: "Hybrid"); Spec(label: "Combined MPG", value: "\(app.vehicleMPG) MPG") }; HStack { Spec(label: "Odometer", value: "18,240 mi"); Spec(label: "Tank size", value: "13 gal") } }.padding(18).background(Style.card, in: RoundedRectangle(cornerRadius: 20)); HStack { VStack(alignment: .leading, spacing: 6) { Text("Monthly fuel spend").font(.headline); Text("About $42 less than last month.").font(.caption).foregroundStyle(Style.muted) }; Spacer(); Text("$186.42").font(.title3.bold()).foregroundStyle(Style.green) }.padding(16).background(Style.card, in: RoundedRectangle(cornerRadius: 18)); Button { edit = true } label: { Label("Edit vehicle details", systemImage: "pencil").font(.headline).frame(maxWidth: .infinity).padding(15).background(Style.green, in: RoundedRectangle(cornerRadius: 14)).foregroundStyle(.black) } }.padding(20).padding(.bottom, 68) }.sheet(isPresented: $edit) { EditVehicle().environmentObject(app) } }
}
struct EditVehicle: View {
    @EnvironmentObject var app: GasAppState; @Environment(\.dismiss) var dismiss
    var body: some View { NavigationStack { Form { Section("Vehicle") { TextField("Make", text: $app.vehicleMake); TextField("Model", text: $app.vehicleModel); TextField("Year", text: $app.vehicleYear).keyboardType(.numberPad) }; Section("Efficiency") { TextField("Combined MPG", text: $app.vehicleMPG).keyboardType(.decimalPad) } }.scrollContentBackground(.hidden).background(Style.bg).navigationTitle("Edit vehicle").navigationBarTitleDisplayMode(.inline).toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }; ToolbarItem(placement: .confirmationAction) { Button("Save") { dismiss() }.foregroundStyle(Style.green) } } }.preferredColorScheme(.dark).presentationDetents([.medium]) }
}
struct Spec: View { let label, value: String; var body: some View { VStack(alignment: .leading, spacing: 4) { Text(label).font(.caption).foregroundStyle(Style.muted); Text(value).font(.subheadline.bold()) }.frame(maxWidth: .infinity, alignment: .leading) } }
struct Metric: View { let title, value, icon: String; var body: some View { VStack(alignment: .leading, spacing: 9) { Image(systemName: icon).foregroundStyle(Style.green); Text(value).font(.title2.bold()); Text(title).font(.caption).foregroundStyle(Style.muted) }.frame(maxWidth: .infinity, alignment: .leading).padding(15).background(Style.card, in: RoundedRectangle(cornerRadius: 18)) } }
struct Header: View { let title, subtitle: String; var body: some View { VStack(alignment: .leading, spacing: 5) { Text(title).font(.system(size: 29, weight: .bold, design: .rounded)); Text(subtitle).font(.subheadline).foregroundStyle(Style.muted) }.frame(maxWidth: .infinity, alignment: .leading).padding(.top, 12) } }
struct Empty: View { let icon, title, message: String; var body: some View { VStack(spacing: 10) { Image(systemName: icon).font(.largeTitle).foregroundStyle(Style.green); Text(title).font(.headline); Text(message).font(.subheadline).foregroundStyle(Style.muted).multilineTextAlignment(.center) }.frame(maxWidth: .infinity).padding(32).background(Style.card, in: RoundedRectangle(cornerRadius: 20)) } }
