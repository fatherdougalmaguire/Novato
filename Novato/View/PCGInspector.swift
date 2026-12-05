import SwiftUI

struct pcgInspectorView: View
{
    @Environment(emulatorViewModel.self) private var vm
    
    var scale: CGFloat = 3           // screen points per glyph pixel
    var glyphsPerRow = 16
    var onColour = Color.orange
    var offColour = Color.black
    var backColour = Color.white
    private let glyphWidth = 8, glyphHeight = 16, glyphCount = 128, gap: CGFloat = 2
    @State private var pcgSelection = ""
  
    let pcgMemoryOptions : [emulatorModel: [String]] =
        [
            .IC: ["PCG RAM"],
            .PPC85: ["PCG Bank 0", "PCG Bank 1","PCG Bank 2","PCG Bank 3","PCG Bank 4","PCG Bank 5","PCG Bank 6","PCG Bank 7"]
        ]
    
    var body: some View
    {
        if let snapshot = vm.snapshot
        {
            let model = snapshot.executionSnapshot.currentEmulatorModel
            
            let options = pcgMemoryOptions[model] ?? []

           let safeSelection = Binding<String>(
               get: { options.contains(pcgSelection) ? pcgSelection : (options.first ?? "") },
               set: { pcgSelection = $0 }
           )
            
            Spacer()
            
            Picker("Video Memory", selection: safeSelection)
            {
                ForEach(options, id: \.self) { Text($0) }
            }
            
            Spacer()
            
            let bytes: [UInt8] = {
                switch pcgSelection
                {
                case "PCG Bank 1":
                    return snapshot.memorySnapshot.pcgRAM[0x800...0xfff].map { UInt8(clamping: Int($0)) }
                case "PCG Bank 2":
                    return snapshot.memorySnapshot.pcgRAM[0x1000...0x17ff].map { UInt8(clamping: Int($0)) }
                case "PCG Bank 3":
                    return snapshot.memorySnapshot.pcgRAM[0x1800...0x1fff].map { UInt8(clamping: Int($0)) }
                case "PCG Bank 4":
                    return snapshot.memorySnapshot.pcgRAM[0x2000...0x27ff].map { UInt8(clamping: Int($0)) }
                case "PCG Bank 5":
                    return snapshot.memorySnapshot.pcgRAM[0x2800...0x2fff].map { UInt8(clamping: Int($0)) }
                case "PCG Bank 6":
                    return snapshot.memorySnapshot.pcgRAM[0x3000...0x37ff].map { UInt8(clamping: Int($0)) }
                case "PCG Bank 7":
                    return snapshot.memorySnapshot.pcgRAM[0x3800...0x3fff].map { UInt8(clamping: Int($0)) }
                default:
                    return snapshot.memorySnapshot.pcgRAM[0...0x7ff].map { UInt8(clamping: Int($0)) }
                }
            }()
            
            let cellW = CGFloat(glyphWidth) * scale + gap
            let cellH = CGFloat(glyphHeight) * scale + gap
            let sheetRows = (glyphCount + glyphsPerRow - 1) / glyphsPerRow
            let data = bytes
            
            Canvas
            { context, size in
                context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(backColour))
                
                for g in 0..<glyphCount
                {
                    let originX = CGFloat(g % glyphsPerRow) * cellW
                    let originY = CGFloat(g / glyphsPerRow) * cellH
                    
                    for row in 0..<glyphHeight
                    {
                        let index = g * glyphHeight + row
                        guard index < data.count else { continue }
                        let byte = data[index]
                        
                        for bit in 0..<glyphWidth
                        {   // MSB = left pixel
                            let rect = CGRect(x: originX + CGFloat(bit) * scale,
                                              y: originY + CGFloat(row) * scale,
                                              width: scale, height: scale)
                            if byte & (0x80 >> bit) != 0
                            {
                                context.fill(Path(rect), with: .color(onColour))
                            }
                            else
                            {
                                context.fill(Path(rect), with: .color(offColour))
                            }
                        }
                    }
                }
            }
            .frame(width: CGFloat(glyphsPerRow) * cellW, height: CGFloat(sheetRows) * cellH)
        }
        else
        {
            Text("Nothing to see here folks")
        }
    }
    
    
}
