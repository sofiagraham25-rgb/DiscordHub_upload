import SwiftUI
import AVKit
import SafariServices
import PhotosUI

@main struct DiscordHubApp: App { var body: some Scene { WindowGroup { Hub() } } }
struct Module: Identifiable { let id: String; let icon: String; let detail: String; let url: String }
struct Hub: View {
 @AppStorage("disabled") var disabled = ""
 @AppStorage("theme") var theme = "Purple"
 @AppStorage("museURL") var museURL = ""
 @AppStorage("serverURL") var serverURL = ""
 @AppStorage("stationURL") var stationURL = "https://icecast.radiofrance.fr/fip-midfi.mp3"
 @State var player: AVPlayer?; @State var playing = false
 @State var photo: PhotosPickerItem?; @State var wallpaper: Data?
 @Environment(\.openURL) var openURL
 let modules = [Module(id:"Discord",icon:"bubble.left.and.bubble.right.fill",detail:"Open your servers and messages",url:"https://discord.com/app"),Module(id:"Friends",icon:"person.2.fill",detail:"Open Discord friends",url:"https://discord.com/channels/@me"),Module(id:"Radio bots",icon:"antenna.radiowaves.left.and.right",detail:"Browse bots to invite to your server",url:"https://top.gg/tag/radio"),Module(id:"Muse",icon:"sparkles",detail:"Open your configured Muse service",url:""),Module(id:"Spotify",icon:"music.note",detail:"Music and playlists",url:"https://open.spotify.com"),Module(id:"SoundCloud",icon:"waveform",detail:"Discover tracks",url:"https://soundcloud.com"),Module(id:"YouTube Music",icon:"play.rectangle.fill",detail:"Music and mixes",url:"https://music.youtube.com"),Module(id:"Twitch",icon:"tv",detail:"Live streams",url:"https://www.twitch.tv")]
 var tint: Color { theme == "Green" ? .green : theme == "Blue" ? .blue : .purple }
 func enabled(_ id:String)->Bool { !disabled.split(separator:"|").contains(Substring(id)) }
 func launch(_ s:String) { if let u=URL(string:s), ["https","http"].contains(u.scheme ?? "") { openURL(u) } }
 var body: some View { TabView {
 NavigationStack { ScrollView { VStack(alignment:.leading,spacing:18) { Text("YOUR WORLD. ONE HUB.").font(.caption.bold()).foregroundStyle(tint); Text("Discord Hub").font(.largeTitle.bold()); LazyVGrid(columns:[GridItem(.adaptive(minimum:145))],spacing:12) { ForEach(modules.filter{enabled($0.id)}) { m in Button { launch(m.id == "Muse" ? museURL : m.url) } label: { VStack(alignment:.leading,spacing:10) { Image(systemName:m.icon).font(.title); Text(m.id).font(.headline); Text(m.id == "Muse" && museURL.isEmpty ? "Set Muse link in Settings" : m.detail).font(.caption).foregroundStyle(.secondary) }.frame(maxWidth:.infinity,minHeight:110,alignment:.leading).padding().background(.ultraThinMaterial,in:RoundedRectangle(cornerRadius:18)) }.buttonStyle(.plain) } }; if !serverURL.isEmpty { Button("Open favourite server") { launch(serverURL) } } }.padding() }.background { if let wallpaper,let img=UIImage(data:wallpaper) { Image(uiImage:img).resizable().scaledToFill().overlay(.black.opacity(0.65)).ignoresSafeArea() } else { LinearGradient(colors:[tint.opacity(0.3),.black],startPoint:.topLeading,endPoint:.bottomTrailing).ignoresSafeArea() } } }.tabItem{Label("Home",systemImage:"house.fill")}
 NavigationStack { Form { Section("Live radio") { TextField("Direct audio stream URL",text:$stationURL).textInputAutocapitalization(.never).keyboardType(.URL); Button(playing ? "Stop radio" : "Play radio") { if playing { player?.pause(); playing=false } else if let u=URL(string:stationURL),u.scheme == "https" { try? AVAudioSession.sharedInstance().setCategory(.playback); try? AVAudioSession.sharedInstance().setActive(true); player=AVPlayer(url:u); player?.play(); playing=true } }; Button("BBC Sounds") { launch("https://www.bbc.co.uk/sounds") } } }.navigationTitle("Radio") }.tabItem{Label("Radio",systemImage:"radio")}
 NavigationStack { Form { ForEach(modules) { m in Toggle(m.id,isOn:Binding(get:{enabled(m.id)},set:{ on in var ids=Set(disabled.split(separator:"|").map(String.init)); if on {ids.remove(m.id)} else {ids.insert(m.id)}; disabled=ids.sorted().joined(separator:"|") })) } }.navigationTitle("Plug-ins") }.tabItem{Label("Plug-ins",systemImage:"puzzlepiece.extension")}
 NavigationStack { Form { Section("Appearance") { Picker("Accent",selection:$theme) { ForEach(["Purple","Green","Blue"],id:\.self){Text($0)} }; PhotosPicker("Choose wallpaper",selection:$photo,matching:.images); Button("Remove wallpaper") { wallpaper=nil; try? FileManager.default.removeItem(at:wallpaperPath) } }; Section("Connections") { TextField("Official Muse HTTPS URL",text:$museURL).textInputAutocapitalization(.never).keyboardType(.URL); TextField("Favourite Discord server URL",text:$serverURL).textInputAutocapitalization(.never).keyboardType(.URL); Text("Discord and Muse open their official services. No private account tokens are collected.").font(.caption) } }.navigationTitle("Settings") }.tabItem{Label("Settings",systemImage:"gearshape")}
 }.tint(tint).preferredColorScheme(.dark).onAppear{wallpaper=try? Data(contentsOf:wallpaperPath)}.onChange(of:photo){ item in Task { if let data=try? await item?.loadTransferable(type:Data.self) { wallpaper=data; try? data.write(to:wallpaperPath) } } } }
 var wallpaperPath:URL { FileManager.default.urls(for:.documentDirectory,in:.userDomainMask)[0].appendingPathComponent("wallpaper") }
}
