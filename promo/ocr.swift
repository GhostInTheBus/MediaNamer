// Usage: swift ocr.swift <png> <text>
// Prints the screen point (in macOS points) at the center of the first OCR match.
import AppKit
import Vision

let args = CommandLine.arguments
let url = URL(fileURLWithPath: args[1])
let want = args[2].lowercased()
let exact = args.count > 3
guard let img = NSImage(contentsOf: url),
      let cg = img.cgImage(forProposedRect: nil, context: nil, hints: nil) else { print("NOIMG"); exit(1) }
let screen = NSScreen.main!.frame
let sx = screen.width / CGFloat(cg.width), sy = screen.height / CGFloat(cg.height)
let req = VNRecognizeTextRequest()
req.recognitionLevel = .accurate
try VNImageRequestHandler(cgImage: cg).perform([req])
var all: [String] = []
for obs in req.results ?? [] {
  guard let cand = obs.topCandidates(1).first else { continue }
  all.append(cand.string)
  let t = cand.string.lowercased().trimmingCharacters(in: .whitespaces)
  if exact ? (t == want) : t.contains(want) {
    let r = (try? cand.boundingBox(for: cand.string.range(of: cand.string)!))??.boundingBox ?? obs.boundingBox
    let cx = (r.midX * CGFloat(cg.width)) * sx
    let cy = ((1 - r.midY) * CGFloat(cg.height)) * sy
    print("HIT \(Int(cx)) \(Int(cy))")
    exit(0)
  }
}
print("MISS " + all.joined(separator: " | "))
