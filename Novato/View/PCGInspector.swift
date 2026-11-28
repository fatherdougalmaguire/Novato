import SwiftUI

struct pcgInspectorView: View
{
    @Environment(emulatorViewModel.self) private var vm
    
    var scale: CGFloat = 3           // screen points per glyph pixel
    var glyphsPerRow = 16
    var onColour = Color.green
    var offColour = Color.black
    private let glyphWidth = 8, glyphHeight = 16, glyphCount = 128, gap: CGFloat = 4
    
    var body: some View
    {
        if let snapshot = vm.snapshot
        {
            let bytes = snapshot.memorySnapshot.pcgRAM[0...0x7ff].map { UInt8(clamping: Int($0)) }
            let cellW = CGFloat(glyphWidth) * scale + gap
            let cellH = CGFloat(glyphHeight) * scale + gap
            let sheetRows = (glyphCount + glyphsPerRow - 1) / glyphsPerRow
            let data = bytes
            
            Canvas { ctx, size in
                ctx.fill(Path(CGRect(origin: .zero, size: size)), with: .color(offColour))
                
                for g in 0..<glyphCount {
                    let originX = CGFloat(g % glyphsPerRow) * cellW
                    let originY = CGFloat(g / glyphsPerRow) * cellH
                    
                    for row in 0..<glyphHeight {
                        let index = g * glyphHeight + row
                        guard index < data.count else { continue }
                        let byte = data[index]
                        
                        for bit in 0..<glyphWidth where byte & (0x80 >> bit) != 0 {   // MSB = left pixel
                            let rect = CGRect(x: originX + CGFloat(bit) * scale,
                                              y: originY + CGFloat(row) * scale,
                                              width: scale, height: scale)
                            ctx.fill(Path(rect), with: .color(onColour))
                        }
                    }
                }
            }
            .frame(width: CGFloat(glyphsPerRow) * cellW,
                   height: CGFloat(sheetRows) * cellH)
        }
        else
        {
            Text("Nothing to see here folks")
        }
    }
    
    
}

