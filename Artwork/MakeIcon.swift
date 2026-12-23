import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
let side = 1024
let space = CGColorSpaceCreateDeviceRGB()
let c = CGContext(data: nil, width: side, height: side, bitsPerComponent: 8, bytesPerRow: 0, space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
func color(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1) -> CGColor { CGColor(red:r,green:g,blue:b,alpha:a) }
let box = CGRect(x: 76,y:76,width:872,height:872)
let shape = CGPath(roundedRect:box,cornerWidth:190,cornerHeight:190,transform:nil)
c.saveGState()
c.setShadow(offset: CGSize(width:0,height:-18), blur:40, color:color(0,0,0,0.28))
c.addPath(shape); c.setFillColor(color(0.047,0.19,0.17)); c.fillPath()
c.restoreGState()
c.saveGState(); c.addPath(shape); c.clip()
let gradient = CGGradient(colorsSpace:space, colors:[color(0.08,0.34,0.29), color(0.025,0.11,0.13)] as CFArray, locations:[0,1])!
c.drawLinearGradient(gradient,start:CGPoint(x:250,y:950),end:CGPoint(x:800,y:70),options:[.drawsBeforeStartLocation,.drawsAfterEndLocation])
let rim = CGPath(roundedRect:box.insetBy(dx:7,dy:7),cornerWidth:184,cornerHeight:184,transform:nil)
c.addPath(rim);c.setStrokeColor(color(0.90,0.80,0.56,0.20));c.setLineWidth(3);c.strokePath()
let gold = color(0.91,0.78,0.48)
let cream = color(0.96,0.93,0.82)
let moon = CGMutablePath()
moon.move(to:CGPoint(x:545,y:830))
moon.addCurve(to:CGPoint(x:583,y:612),control1:CGPoint(x:407,y:826),control2:CGPoint(x:384,y:610))
moon.addCurve(to:CGPoint(x:663,y:670),control1:CGPoint(x:619,y:620),control2:CGPoint(x:648,y:642))
moon.addCurve(to:CGPoint(x:545,y:830),control1:CGPoint(x:551,y:649),control2:CGPoint(x:493,y:748))
moon.closeSubpath()
c.addPath(moon);c.setFillColor(gold);c.fillPath()
let star = CGMutablePath()
star.move(to:CGPoint(x:663,y:811));star.addLine(to:CGPoint(x:673,y:784));star.addLine(to:CGPoint(x:700,y:774));star.addLine(to:CGPoint(x:673,y:764));star.addLine(to:CGPoint(x:663,y:737));star.addLine(to:CGPoint(x:653,y:764));star.addLine(to:CGPoint(x:626,y:774));star.addLine(to:CGPoint(x:653,y:784));star.closeSubpath()
c.addPath(star);c.setFillColor(gold);c.fillPath()
func page(left: Bool) -> CGPath {
 let p=CGMutablePath()
 func x(_ v:CGFloat)->CGFloat { left ? v : 1024-v }
 p.move(to:CGPoint(x:x(512),y:523))
 p.addQuadCurve(to:CGPoint(x:x(242),y:551),control:CGPoint(x:x(389),y:591))
 p.addLine(to:CGPoint(x:x(242),y:309))
 p.addQuadCurve(to:CGPoint(x:x(512),y:277),control:CGPoint(x:x(392),y:352))
 p.closeSubpath()
 return p
}
c.setStrokeColor(cream);c.setLineWidth(23);c.setLineJoin(.round);c.setLineCap(.round)
for direction in [true,false] { c.addPath(page(left:direction));c.strokePath() }
c.setStrokeColor(gold);c.setLineWidth(15)
for y: CGFloat in [465,405] {
 c.move(to:CGPoint(x:293,y:y));c.addQuadCurve(to:CGPoint(x:454,y:y-10),control:CGPoint(x:375,y:y+17));c.strokePath()
 c.move(to:CGPoint(x:731,y:y));c.addQuadCurve(to:CGPoint(x:570,y:y-10),control:CGPoint(x:649,y:y+17));c.strokePath()
}
c.restoreGState()
let url=URL(fileURLWithPath:CommandLine.arguments[1])
let dest=CGImageDestinationCreateWithURL(url as CFURL,UTType.png.identifier as CFString,1,nil)!
CGImageDestinationAddImage(dest,c.makeImage()!,nil)
precondition(CGImageDestinationFinalize(dest))
