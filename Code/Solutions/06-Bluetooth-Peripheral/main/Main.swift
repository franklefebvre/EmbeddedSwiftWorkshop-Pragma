enum Event {
  case rotation(RotaryController.Direction)
  case counter(Int)
}

let queue = Queue(count: 10, elements: Event.self)

@_cdecl("app_main")
func main() {
  print("Hello from Swift on ESP32-C6!")

  let gaugeLeft = 3
  let gaugeTop = 7
  let gaugeWidth = 5
  let gaugeHeight = 50

  var counter = 0

  _ = RotaryController(clkPin: 19, dtPin: 20) { direction in
    try? queue.sendFromISR(.rotation(direction))
  }

  let display = Display(sdaPin: 0, sclPin: 1)
  
  let counterPosition = Point(x: 20, y: 59)
  display.drawStr("\(counter)  ", at: counterPosition)
  let rect = Rect(x: gaugeLeft - 3, y: gaugeTop - 3, width: gaugeWidth + 6, height: gaugeHeight + 6)
  display.frameRect(rect, refresh: true)

  if let logo = try? TiffImage(pointer: pragmaLogoPtr(), byteCount: pragmaLogoSize()) {
    display.drawImage(logo, at: Point(x: 64, y: 5), inverted: true, refresh: true)
  }

  let characteristic = BLECharacteristic(
    uuid: .init(uuid128: "D02E9282-89EF-4051-AAF0-C2C01B43DF4C")!,
    valueSize: MemoryLayout<UInt8>.size,
    allowsSubscription: true,
    readHandler: { buf in
      buf.assumingMemoryBound(to: UInt8.self).pointee = UInt8(counter)
      return MemoryLayout<UInt8>.size
    },
    writeHandler: { buf, size in
      guard size == MemoryLayout<UInt8>.size else { return }
      let value = Int(buf.assumingMemoryBound(to: UInt8.self).pointee)
      try? queue.send(.counter(value))
    }
  )
  let service = BLEService(
    uuid: .init(uuid128: "2207537E-B807-40DE-B26B-7C4D023C61A6")!,
    characteristics: [characteristic]
  )
  let serviceList = BLEServiceList(services: [service])
  serviceList.startAdvertising(deviceName: "Pragma")

  withExtendedLifetime(serviceList) {
    while true {
      switch queue.receive() {
      case .rotation(.clockwise):
        counter = min(counter + 1, gaugeHeight)
        characteristic.updateSubscribers()
      case .rotation(.counterclockwise):
        counter = max(counter - 1, 0)
        characteristic.updateSubscribers()
      case .counter(let value):
        counter = max(0, min(value, gaugeHeight))
      default:
        break
      }
      display.drawStr("\(counter)  ", at: counterPosition)
      let erased = Rect(x: gaugeLeft, y: gaugeTop, width: gaugeWidth, height: gaugeHeight - counter)
      let filled = Rect(x: gaugeLeft, y: gaugeTop + gaugeHeight - counter, width: gaugeWidth, height: counter)
      display.fillRect(erased, color: .black)
      display.fillRect(filled, color: .white)
      display.refresh()
    }
  }
}