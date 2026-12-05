import Foundation
import AppKit

@Observable
final class emulatorViewModel
{
    private let cpu: microbee

    var isStepActive = false

    private(set) var snapshot: microbeeSnapshot?
    private var snapshotTask: Task<Void, Never>?
    
    var pasteTask: Task<Void, Never>?
        
    func startSnapshots()
    {
        snapshotTask?.cancel()

        snapshotTask = Task
        {
            let stream = await cpu.snapshots

            #if arch(arm64)
            let minimumUIUpdateInterval = Duration.milliseconds(20)
            #elseif arch(x86_64)
            let minimumUIUpdateInterval = Duration.milliseconds(50)
            #endif

            var lastUIUpdate =
                ContinuousClock.now - minimumUIUpdateInterval

            var lastState: emulatorState?

            for await snapshot in stream
            {
                guard !Task.isCancelled else {
                    break
                }

                let state = snapshot.executionSnapshot.emulatorState

                let stateChanged = state != lastState

                let now = ContinuousClock.now

                if !stateChanged &&
                   now - lastUIUpdate < minimumUIUpdateInterval
                {
                    continue
                }

                lastState = state
                lastUIUpdate = now

                await MainActor.run
                {
                    self.snapshot = snapshot
                }
            }
        }
    }

    func stopSnapshots()
    {
        snapshotTask?.cancel()
        snapshotTask = nil
    }

    init(cpu: microbee)
    {
        self.cpu = cpu
        startSnapshots()
    }

    func updateMemoryInspector(address: UInt16) async
    {
       await cpu.updateMemoryInspector(address: address)
    }
        
    func setOpcodeLogging() async

    {
        await cpu.setOpcodeLogging()
    }
    
    func setMemoryAccessLogging() async

    {
        await cpu.setMemoryAccessLogging()
    }
    
    func setBankSwitchLogging() async

    {
        await cpu.setBankSwitchLogging()
    }
    
    func getOpcodeLogging() async -> Bool

    {
        return await cpu.getOpcodeLogging()
    }
    
    func getMemoryAccessLogging() async -> Bool

    {
        return await cpu.getMemoryAccessLogging()
    }
    
    func getBankSwitchLogging() async -> Bool

    {
        return await cpu.getBankSwitchLogging()
    }
        
    func setClockSpeedMultiplier(multiplier: Double) async
    {
        await cpu.setClockSpeedMultiplier(multiplier: multiplier)
    }

    func quickload(path: URL, loadAddress: UInt16) async
    {
        await cpu.bus.quickLoad(path: path, loadAddress: loadAddress)
    }

    func updateBreakpoints(index: Int, value: UInt16, mask: Bool) async
    {
        await cpu.updateBreakpoints(index: index, value: value, mask: mask)
    }

    func writeToMemory(address : UInt16, value : UInt8) async
    {
        await cpu.writeToMemory(address : address, value : value)
    }

    func updateProgramCounter(address: UInt16) async
    {
        await cpu.updatePC(address : address)
    }

    func startEmulation() async
    {
        await cpu.start()
    }

    func stepEmulation() async
    {
        await cpu.step()
    }

    func stopEmulation() async
    {
        await cpu.stop()
    }

    func pauseEmulation() async
    {
        await cpu.pause()
    }

    func resetEmulation() async
    {
        await cpu.reset()
    }

    func keyDown(_ key: MicrobeeKey, _ keyCode: UInt16) async
    {
        await cpu.keyDown(key, keyCode)
    }

    func keyUp(_ key: MicrobeeKey, _ keyCode: UInt16) async
    {
        await cpu.keyUp(key, keyCode)
    }

    func modifierChanged(_ modifier: HostModifier, pressed: Bool, _ keyCode: UInt16) async
    {
        await cpu.modifierChanged(modifier, pressed: pressed, keyCode)
    }
    
    func requestInterrupt(im2InterruptVector: UInt8 = 0) async
    
    {
        await cpu.requestInterrupt(im2InterruptVector: im2InterruptVector)
    }
    
    func requestNMIInterrupt() async
    
    {
        await cpu.requestNMIInterrupt()
    }
    
    func executeBlock() async
    
    {
        await cpu.executeBlock()
    }
}
