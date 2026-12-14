import SwiftUI
import AppKit

struct Sample: View {
    let name: String
    let label: String
    let size: CGFloat
    var body: some View {
        let compact = size < 60
        let purple = name == "orchids" || name == "night"
        let tone = purple ? Color(red:0.39,green:0.29,blue:0.61) : Color(red:0.18,green:0.38,blue:0.29)
        ZStack {
            Circle().fill(tone.opacity(0.10))
            Circle().strokeBorder(tone,lineWidth:compact ? 1:2)
            if name == "night" {
                Image(systemName:"moon.stars.fill").foregroundStyle(tone).font(.system(size:size*0.19)).offset(x:-size*0.31,y:-size*0.29)
            }
            Image(nsImage:NSImage(contentsOfFile:name+".png")!).resizable().interpolation(.high)
                .scaledToFit().frame(width:size*0.92,height:size*0.92).offset(y:-size*0.055)
            if !compact {
                Text(label).font(.system(size:16,weight:.bold,design:.rounded))
                    .foregroundStyle(.white).padding(.horizontal,13).frame(minWidth:42,minHeight:26)
                    .background(tone,in:Capsule()).overlay(Capsule().stroke(.white,lineWidth:2)).offset(y:size*0.47)
            }
        }.frame(width:size,height:size)
    }
}
@main struct Preview {
    @MainActor static func main() throws {
        let board = VStack(alignment:.leading,spacing:22) {
            Text("Başarılarım").font(.system(size:28,weight:.bold,design:.rounded))
            HStack(spacing:12) {
                ForEach(0..<4,id:\.self) { i in
                    let name = ["lessons","cards","orchids","night"][i]
                    VStack(spacing:22) {
                        Sample(name:name,label:["1","10","1","Gece"][i],size:108)
                        Text(["İlk adım","Kelime koleksiyoncusu","Orkide yetiştiricisi","Gece kuşu"][i]).font(.system(size:14,weight:.semibold))
                        Divider()
                        Sample(name:name,label:"",size:44)
                    }.padding(.vertical,20).frame(width:174).background(.white,in:RoundedRectangle(cornerRadius:20))
                }
            }
        }.padding(24).foregroundStyle(Color(red:0.16,green:0.22,blue:0.19)).background(Color(red:0.98,green:0.97,blue:0.94)).environment(\.colorScheme,.light)
        let r = ImageRenderer(content:board)
        try NSBitmapImageRep(cgImage:r.cgImage!).representation(using:.png,properties:[:])!.write(to:URL(fileURLWithPath:"preview.png"))
    }
}
