import SwiftUI
import AppKit
extension Color {
 init(_ x:Int){self.init(red:Double(x>>16)/255,green:Double((x>>8)&255)/255,blue:Double(x&255)/255)}
}
let forest=Color(0x2E614A), ink=Color(0x293830), muted=Color(0x56665B), sage=Color(0xE4EBDD), purple=Color(0x634A9C)

struct Motif {
    let key: String
    let name: String
    let symbol: String
    let portrait: String?
    let tone: Color
    let tint: Color
    init(_ key: String, _ name: String, _ symbol: String, _ portrait: String? = nil, violet: Bool = false, peach: Bool = false) {
        self.key = key
        self.name = name
        self.symbol = symbol
        self.portrait = portrait
        tone = violet ? purple : forest
        tint = peach ? Color(0xFAE0C7) : violet ? Color(0xEFE8F7) : sage
    }
    static let all = [
        Motif("lessons","Filiz","pencil","AppIcon.appiconset/AppIcon.png"),
        Motif("stories","Katya","book.fill","character-ayse.imageset/avatar.png",violet:true),
        Motif("cards","Misket","rectangle.on.rectangle.fill","character-misket.imageset/avatar.png",peach:true),
        Motif("speech","John","waveform","character-eren.imageset/avatar.png",violet:true),
        Motif("recaps","Defne dalı","checkmark.seal.fill"),
        Motif("levels","Pusula","location.north.fill",violet:true),
        Motif("streak","Filizlenen dal","leaf.fill"),
        Motif("orchids","Mor orkide","",violet:true),
        Motif("morning","Sabah kuşu","sun.max.fill",peach:true),
        Motif("night","Gece kuşu","moon.stars.fill",violet:true)
    ]
    var badges: [Achievement] {
        Achievement.catalogue.filter {
            $0.family == .hours ? $0.id == "shared:" + key : String(describing:$0.family) == key
        }
    }
    var samples: [Achievement] { badges.filter { $0.language != .english } }
    func label(_ a: Achievement) -> String {
        if a.family == .hours { return key == "morning" ? "Sabah" : "Gece" }
        return a.family == .levels ? a.level.rawValue : String(a.target)
    }
}

struct Medal: View {
    let m: Motif
    var body: some View {
        ZStack {
            ForEach([-1,1],id: \.self) { sign in
                RoundedRectangle(cornerRadius:3).fill(m.tone).frame(width:24,height:40)
                    .rotationEffect(.degrees(Double(-sign*20))).offset(x:CGFloat(sign*17),y:43)
            }
            Circle().fill(m.tint).frame(width:108,height:108)
            Circle().stroke(m.tone,lineWidth:3).frame(width:108,height:108)
            if let file = m.portrait {
                Image(nsImage:NSImage(contentsOfFile:"Assets.xcassets/"+file)!)
                    .resizable().scaledToFill().frame(width:98,height:98).clipShape(Circle())
                Image(systemName:m.symbol).font(.system(size:16,weight:.bold)).foregroundStyle(.white)
                    .frame(width:34,height:34).background(m.tone,in:Circle())
                    .overlay(Circle().stroke(.white,lineWidth:2)).offset(x:43,y:20)
            } else if m.key == "orchids" {
                ForEach(0..<5,id: \.self) { i in
                    Ellipse().fill(purple.opacity(0.8)).frame(width:31,height:42).offset(y:-18)
                        .rotationEffect(.degrees(Double(i*72)))
                }
                Circle().fill(Color(0xFFDC97)).frame(width:18,height:18)
            } else if m.key == "night" || m.key == "morning" {
                Image(systemName:m.symbol).font(.system(size:29)).foregroundStyle(m.tone).offset(x:17,y:-23)
                Image(systemName:"bird.fill").font(.system(size:45)).foregroundStyle(m.tone).offset(x:-6,y:9)
            } else {
                Image(systemName:m.symbol).font(.system(size:44)).foregroundStyle(m.tone)
                if m.key == "levels" {
                    Circle().stroke(m.tone,style:StrokeStyle(lineWidth:3,dash:[2,6])).frame(width:77,height:77)
                }
                if m.key == "recaps" {
                    Image(systemName:"laurel.leading").offset(x:-31)
                    Image(systemName:"laurel.trailing").offset(x:31)
                }
            }
            Text(m.label(m.samples[0])).font(.system(size:17,weight:.bold,design:.rounded))
                .foregroundStyle(.white).padding(.horizontal,13).frame(minWidth:48,minHeight:31)
                .background(m.tone,in:Capsule()).overlay(Capsule().stroke(.white,lineWidth:2)).offset(y:47)
        }.font(.system(size:40)).foregroundStyle(m.tone).frame(width:140,height:135)
    }
}

struct Board: View {
    var body: some View {
        VStack(alignment:.leading,spacing:14) {
            HStack {
                Text("Başarılarım").font(.system(size:32,weight:.bold,design:.rounded))
                Spacer()
                Text("10 çizim  ·  74 rozet").foregroundStyle(forest).font(.title3.bold())
            }
            ForEach([0,4,6,8],id: \.self) { i in
                Text([0:"Karakterler",4:"Konu ve seviye",6:"Bahçe ve düzen",8:"Çalışma saatleri"][i]!)
                    .font(.system(size:19,weight:.semibold)).foregroundStyle(forest)
                ForEach(0..<(i == 0 ? 2 : 1),id: \.self) { row in
                    HStack(spacing:14) {
                        ForEach(0..<2,id: \.self) { column in
                            let m = Motif.all[i+row*2+column]
                            HStack(spacing:4) {
                                Medal(m:m)
                                VStack(alignment:.leading,spacing:6) {
                                    Text(m.samples[0].family == .hours ? m.name : m.samples[0].family.rawValue).font(.system(size:17,weight:.bold))
                                    Text(m.samples[0].family == .hours ? "İki dil birlikte" : m.name).foregroundStyle(muted)
                                    Text(m.samples[0].family == .hours ? (m.key == "night" ? "21.00–00.59" : "05.00–09.59") : m.samples.map(m.label).joined(separator:" · ")).font(.system(size:14,weight:.semibold)).foregroundStyle(m.tone)
                                }
                                Spacer()
                            }.padding(.vertical,6).frame(width:390).background(.white,in:RoundedRectangle(cornerRadius:22))
                        }
                    }
                }
            }
        }.font(.system(size:15)).foregroundStyle(ink).padding(28).background(Color(0xFAF7F0)).environment(\.colorScheme,.light)
    }
}
@main struct Render {
    @MainActor static func main() throws {
        let folder = URL(fileURLWithPath:"Audits/badges")
        let all = Motif.all.flatMap(\.badges)
        precondition(all.count == 74 && Set(all.map(\.id)) == Set(Achievement.catalogue.map(\.id)))
        let rows = Motif.all.flatMap { m in m.badges.map { a in
            [a.id, a.language?.rawValue ?? "shared",m.key,m.label(a),a.title,a.criteria].joined(separator:"\t")
        }}
        try (["award_id\tscope\tart_key\tribbon\ttitle\tcriteria"]+rows).joined(separator:"\n").appending("\n").write(to:folder.appendingPathComponent("mapping.tsv"),atomically:true,encoding:.utf8)
        let r = ImageRenderer(content:Board())
        try NSBitmapImageRep(cgImage:r.cgImage!).representation(using:.png,properties:[:])!.write(to:folder.appendingPathComponent("board.png"))
    }
}
