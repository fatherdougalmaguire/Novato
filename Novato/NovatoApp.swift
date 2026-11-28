import SwiftUI
import UniformTypeIdentifiers

@main
struct NovatoApp: App
{
    @Environment(\.openWindow) private var openWindow
    @State private var vm = emulatorViewModel(cpu: microbee())
    
    @State private var isImporting = false
    
    @AppStorage("quickLoadAddress") private var quickLoadAddress: String = "0900"
    @AppStorage("quickLoadExecuteAddress") private var quickLoadExecuteAddress: String = "0900"
    @AppStorage("modelSelection") private var modelSelection: emulatorModel = .IC
    
    private var restrictedTypes: [UTType]
    {
        let binType = UTType(filenameExtension: "bin") ?? .item
        let beeType = UTType(filenameExtension: "bee") ?? .item
        let romType = UTType(filenameExtension: "rom") ?? .item
        
        return [binType, beeType, romType]
    }
    
    var body: some Scene
    {
        Window("Emulator",id: "emulatorWindow")
        {
            emulatorView().environment(vm)
        }
        .windowResizability(.contentSize)
        Window("Registers", id: "registerWindow")
        {
            registerView().environment(vm)
        }
        Window("Ports and CRTC", id: "portAndCrtcWindow")
        {
            portAndCrtcView().environment(vm)
        }
        Window("Memory and Instructions", id: "memoryAndInstructionWindow")
        {
            memoryAndInstructionView().environment(vm)
        }
        Window("Breakpoints", id: "breakpointsWindow")
        {
            breakpointsView().environment(vm)
        }
        Window("Memory Inspector", id: "memoryInspectorWindow")
        {
            memoryInspectorView().environment(vm)
        }
        Window("Video Memory Inspector", id: "videoMemoryInspectorWindow")
        {
            videoMemoryInspectorView().environment(vm)
        }
        Window("PCG Inspector", id: "pcgInspectorWindow")
        {
            pcgInspectorView().environment(vm)
        }
        
        Settings
        {
            SettingsView().environment(vm)
        }
        .commands
        {
            AboutMenu(
                title: "About Novato",
                applicationName: "Novato",
                credits: "Novato is a SwiftUI/Swift emulator compatible with the Microbee family of home computers.\n\n© Tony Sanchez 2025-2026\nAll Rights Reserved\n\nHello to Jason Isaacs"
            )
            CommandGroup(replacing: .newItem)
            {
                Button("QuickLoad")
                {
                    isImporting = true
                }
                .fileImporter(
                    isPresented: $isImporting,
                    allowedContentTypes: restrictedTypes,
                    allowsMultipleSelection: false
                )
                {
                    result in
                    
                    switch result
                    {
                    case .success(let urls):
                        
                        guard let url = urls.first else { return }
                        
                        Task
                        {
                            let loadAddress = UInt16(quickLoadAddress, radix: 16) ?? 2304
                            let executeAddress = UInt16(quickLoadExecuteAddress, radix: 16) ?? 2304
                            
                            print("Quickload starts here")
                            
                            await vm.quickload(path: url, loadAddress: loadAddress)
                            await vm.updateProgramCounter(address: executeAddress)
                            await vm.startEmulation()
                        }
                        
                    case .failure(let error):
                        
                        print(error)
                    }
                }.keyboardShortcut("L")
            }
            CommandMenu("Assembler")
            {
                Button("Nothing to see here folks")
                {
                }.keyboardShortcut("A")
            }
            CommandMenu("Disk")
            {
                Button("Create disk image")
                {
                }
                Button("Open disk image")
                {
                }
                Button("View disk image")
                {
                }
            }
            CommandMenu("Tape")
            {
                Button("Create tape")
                {
                }
                Button("Open tape")
                {
                }
                Button("Rewind tape")
                {
                }
                Button("Record tape")
                {
                }
            }
            CommandMenu("Emulator")
            {
                Button("Start Emulator")
                {
                }
                Button("Stop Emulator")
                {
                }
                Button("Reset Emulator")
                {
                }
                Button("Save Emulator State")
                {
                }
                Button("Restore Emulator State")
                {
                }
            }
#if DEBUG
            CommandMenu("Debug")
            {
                Button("Enable/Disable Opcode Logging")
                {
                    Task
                    {
                        await vm.setOpcodeLogging()
                    }
                }
                Button("Enable/Disable Bank Switch Logging")
                {
                    Task
                    {
                        await vm.setBankSwitchLogging()
                    }
                }
                Button("Enable/Disable Memory Access Logging")
                {
                    Task
                    {
                        await vm.setMemoryAccessLogging()
                    }
                }
                Button("Generate Maskable Interrupt")
                {
                    Task
                    {
                        await vm.requestInterrupt(im2InterruptVector: 0x00)
                    }
                }
                Button("Generate Non-Maskable Interrupt")
                {
                    Task
                    {
                        await vm.requestNMIInterrupt()
                    }
                }
            }
#endif
            CommandGroup(replacing: .help)
            {
                Divider()
                Link("GitHub project page", destination: URL(string: "https://github.com/fatherdougalmaguire/Novato")!)
                Divider()
                Link("Microbee Software Preservation Project Forum", destination: URL(string: "https://microbee-mspp.org/forum")!)
                Link("Microbee Technology Forum", destination: URL(string: "https://microbeetechnology.com.au/forum")!)
            }
        }
        
        MenuBarExtra("Novato", image: "MenuBarIcon")
        {
            Text("Model: \(modelSelection.displayName)")
            Section("Emulator")
            {
                Button("Play/Pause", systemImage: "forward.frame.fill")
                {
                    Task
                    {
                        if vm.snapshot?.executionSnapshot.emulatorState == .running
                        {
                            await vm.pauseEmulation()
                        }
                        else
                        {
                            await vm.startEmulation()
                        }
                    }
                }
                Button("Step", systemImage: "forward.frame.fill")
                {
                    Task
                    {
                        vm.isStepActive = true
                        try? await Task.sleep(for: .milliseconds(200))
                        vm.isStepActive = false
                        await vm.stepEmulation()
                    }
                }
                Button("Reset")
                {
                    Task
                    {
                        vm.pasteTask?.cancel()
                        vm.pasteTask = nil
                        await vm.stopEmulation()
                        try? await Task.sleep(for: .milliseconds(20))
                        await vm.resetEmulation()
                        await vm.startEmulation()
                    }
                }
            }
            Section("Tape")
            {
                Button("Select file")
                {
                }
                Button("Rewind")
                {
                }
            }
            Section("Quick Load")
            {
                Button("Select file")
                {
                }
            }
            Divider()
            Button("Quit")
            {
                NSApplication.shared.terminate(nil)
            }
            .keyboardShortcut("q")
        }
    }
}

