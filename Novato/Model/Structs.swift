import Foundation

enum romTypes
{
  case basic, pak, font, telcom
}

struct romSlot
{
    let label: String
    let type: romTypes
    let hash: String
    let bundled: Bool
    let required: Bool
    let romPath: String
}

enum emulatorModel: String, CaseIterable, Identifiable
{
    case IC,
     //    CIAB,
         PPC85
      //   SBC,
      //   FP

    var id: String { rawValue }

    var displayName: String
    {
        switch self
        {
            case .IC:    return "32IC"
         //   case .CIAB:  return "64K Computer in a Book (CIAB)"
            case .PPC85: return "PC85 Premium"
         //   case .SBC:   return "128K Small Business Computer Premium"
         //   case .FP:    return "FreeBee Pixel"
        }
    }
    
    var romSlots: [romSlot]
    {
        switch self
        {
            case .IC:    return [ romSlot(label:"Basic 5.22e", type: .basic, hash: "d0308c40be2cb183d17987609faf459384f871d6946288763e7853d449352b67", bundled: true, required: true, romPath: ""),      // basic_5.22e.rom (Bundled with emulator)
                                  romSlot(label:"PAK slot", type: .pak, hash: "cbf2d0c56f53e98b69c96c5a8e116eead38bc27fb1f5b0d7befcc2255cf13920", bundled: false, required: false, romPath: ""),         // wordbee_1.2.rom
                                  romSlot(label:"FONT ROM", type: .font, hash: "21cd6f6159d625e3bf11bcf82449ba6d7c3cfeecb716dd4883a433ae21a2b890", bundled: true, required: true, romPath: ""),          // charrom.bin (Bundled with emulator)
                                  romSlot(label:"TELCOM ROM", type: .telcom, hash: "dafe44a4f2378adcc142225d0f7a4d0eb88297a2696ad65749be631c11869e25", bundled: false, required: true, romPath: "") ]    // telcom_1.2.rom
            case .PPC85: return [ romSlot(label:"Basic 5.29e A", type: .basic, hash: "dcccccc639e5c8da3a2828bc61c17a4600ed3beeecd602ec0fec3cfe1352d761", bundled: false, required: true, romPath: ""),   // premium_pc85_a.rom
                                  romSlot(label:"Basic 5.29e B", type: .basic, hash: "55560374d5952bc91cf5e33b5ec1416e126cf413343061aa45358a7312e2a6c8", bundled: false, required: true, romPath: ""),   // premium_pc85_b.rom
                                  romSlot(label:"PAK slot A", type: .pak, hash: "cc001ae6c95230f0efe6824e3de0fe4a20ff5dd90ce002e1a5df8266291067e3", bundled: false, required: false, romPath: ""),       // premium_pc85_c.rom
                                  romSlot(label:"PAK slot B", type: .pak, hash: "aabf7bd0e36e58e460ab5fbaf9d2f79897b7b6718980cb9a5db30205e95d1fcb", bundled: false, required: false, romPath: ""),       // premium_pc85_e.rom
                                  romSlot(label:"PAK slot C", type: .pak, hash: "557d5ebde8e091c008b336beff926eccd10c10323a1d25f0cabce3755b74b2ff", bundled: false, required: false, romPath: ""),       // premium_pc85_f.rom
                                  romSlot(label:"PAK slot D", type: .pak, hash: "0e49601b34fee5ed284547e9dfdb42b695c28493b5bee6a077055329f5156d12", bundled: false, required: false, romPath: ""),       // premium_pc85_g.rom
                                  romSlot(label:"PAK slot E", type: .pak, hash: "96831b1c0cebe97e8a67cc84f305886e19b1151834fed2e6aeff36b4be8fb1dd", bundled: false, required: false, romPath: ""),       // premium_pc85_h.rom
                                  romSlot(label:"PAK slot F", type: .pak, hash: "4dc776293ab1bf06ab7ac5357fca16746180c85751fb92fe376f49705f9fa539", bundled: false, required: false, romPath: ""),       // premium_pc85_i.rom
                                  romSlot(label:"FONT ROM", type: .font, hash: "21cd6f6159d625e3bf11bcf82449ba6d7c3cfeecb716dd4883a433ae21a2b890", bundled: true, required: true, romPath: ""),          // charrom.bin (Bundled with emulator)
                                  romSlot(label:"TELCOM ROM", type: .telcom, hash: "8e49689bba38a9005583ae796a8973bc9719d80ec6e01f0a89a1b465b0943fbc", bundled: false, required: false, romPath: "") ]   // premium_pc85_d.rom
        }
    }
}

enum emulatorState
{
    case stopped, running, paused, halted
}

struct z80Snapshot: Sendable, Equatable
{
    let PC: UInt16
    let SP: UInt16
    
    let BC: UInt16
    let DE: UInt16
    let HL: UInt16
    
    let altAF: UInt16
    let altBC: UInt16
    let altDE: UInt16
    let altHL: UInt16
    
    let IX: UInt16
    let IY: UInt16
    
    let I: UInt8
    let R: UInt8
    
    let IM: UInt8
    let IFF1: Bool
    let IFF2: Bool
    
    let A: UInt8
    let F: UInt8
    let B: UInt8
    let C: UInt8
    let D: UInt8
    let E: UInt8
    let H: UInt8
    let L: UInt8
    
    let altA: UInt8
    let altF: UInt8
    let altB: UInt8
    let altC: UInt8
    let altD: UInt8
    let altE: UInt8
    let altH: UInt8
    let altL: UInt8
}

struct crtcSnapshot: Sendable, Equatable
{
    let R0: UInt8         // Horiz Total-1
    let R1: UInt8        // Horiz Displayed
    let R2: UInt8        // Horiz Sync Position
    let R3: UInt8         // VSYSNC, HSYNC Widths
    let R4: UInt8         // Vert Total-1
    let R5: UInt8          // Vert Total Adjust
    let R6: UInt8          // Vert Displayed
    let R7: UInt8          // Vert Sync Position
    let R8: UInt8         // Mode Control
    let R9: UInt8          // Scan Lines-1
    let R10: UInt8         // Cursor Start and Blink Mode
    let R11: UInt8         // Cursor End
    let R12: UInt8        // Display Start Addr (H)
    let R13: UInt8          // Display Start Addr (L)
    let R14: UInt8         // Cursor Position (H)
    let R15: UInt8         // Cursor Position (L)
    let R16: UInt8        // Light Pen Reg (H)
    let R17: UInt8        // Light Pen Reg (L)
    let R18: UInt8         // Update Address Reg (H)
    let R19: UInt8         // Update Address Reg (L)
    let R31: UInt8         // Dummy register
    
    let statusRegister : UInt8
    
    let redBackgroundIntensity : UInt8
    let greenBackgroundIntensity : UInt8
    let blueBackgroundIntensity : UInt8
    
    let colourType : Int
    
    let premiumGraphics: Bool
}

struct memorySnapshot: Sendable, Equatable
{
    let videoRAM: [Float]
    let charROM: [Float]
    let pcgRAM: [Float]
    let attributeRAM: [Float]
    let colourRAM: [Float]
    let memoryDump: [UInt8]
}

struct memoryInspectorSnapshot : Sendable, Equatable
{
    var memoryInspectorDump: [UInt8]
    var memoryInspectorAddress: UInt16
}

struct executionSnapshot: Sendable, Equatable
{
    let totalTStates: UInt64
    
    let emulatorState: emulatorState
    
    let currentEmulatorModel: emulatorModel
    
    let ports: [UInt8]
    
    let orderedZ80Queue: [String]
    
    let breakpointQueue: [String]
    let breakpointQueueMask: [Bool]
    
    let currentInstruction : String
}

struct microbeeSnapshot: Sendable, Equatable, Identifiable
{
    let id: UUID
    let timestamp: Date

    let stepping: Bool
    
    let z80Snapshot: z80Snapshot
    let crtcSnapshot: crtcSnapshot
    let executionSnapshot: executionSnapshot
    let memorySnapshot: memorySnapshot
    let memoryInspectorSnapshot : memoryInspectorSnapshot
}

struct CPUState: Decodable, Sendable, Equatable
{
    let A,F,B,C,D,E,H,L : UInt8
    
    let altAF,altBC,altDE,altHL : UInt16
    
    let I,R : UInt8
    
    let IM : UInt8
    
    let IFF1,IFF2 : UInt8
    
    let IX,IY : UInt16
    
    let PC,SP : UInt16
    
    let WZ : UInt16
    
    let Q : UInt8
    
    let P : UInt8
    
    let EI : UInt8
  
    let ram: [[Int]]

    enum CodingKeys: String, CodingKey
    {
        case PC = "pc"
        case SP = "sp"
        case A = "a"
        case F = "f"
        case B = "b"
        case C = "c"
        case D = "d"
        case E = "e"
        case H = "h"
        case L = "l"

        case altAF = "af_"
        case altBC = "bc_"
        case altDE = "de_"
        case altHL = "hl_"
        
        case I = "i"
        case R = "r"
        
        case IM = "im"
        case IFF1 = "iff1"
        case IFF2 = "iff2"
        
        case IX = "ix"
        case IY = "iy"
        
        case WZ = "wz"
        
        case Q = "q"
        
        case P = "p"
        
        case EI = "ei"
        
        case ram = "ram"
    }
}
