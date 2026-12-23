// oir.swift: «escucha» un audio con el clasificador de Apple (SoundAnalysis) y dice qué suena.
// uso: oir <archivos…>  → etiquetas con su confianza media · con --max usa el máximo (efectos cortos)
import Foundation
import SoundAnalysis
class O: NSObject, SNResultsObserving {
  var s=[String:Double](), m=[String:Double](), n=0.0
  func request(_ r: SNRequest, didProduce x: SNResult){ guard let c=x as? SNClassificationResult else{return}; n+=1; for k in c.classifications{ s[k.identifier,default:0]+=k.confidence; m[k.identifier]=max(m[k.identifier] ?? 0,k.confidence)} }
}
var a=Array(CommandLine.arguments.dropFirst()); let mx=a.first=="--max"; if mx {a.removeFirst()}
for f in a { do {
  let an=try SNAudioFileAnalyzer(url:URL(fileURLWithPath:f)), q=try SNClassifySoundRequest(classifierIdentifier:.version1), o=O()
  try an.add(q,withObserver:o); an.analyze()
  let v=mx ? o.m : o.s.mapValues{$0/max(1,o.n)}
  print((f as NSString).lastPathComponent, v.sorted{$0.value>$1.value}.prefix(9).map{"\($0.key) \(Int($0.value*100))"}.joined(separator:" · "), "| voz", Int(max(o.m["singing"] ?? 0,o.m["speech"] ?? 0,o.m["rapping"] ?? 0)*100))
} catch { print(f,"ERROR",error.localizedDescription) } }
