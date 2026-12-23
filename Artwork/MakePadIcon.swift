import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
let src=CGImageSourceCreateWithURL(URL(fileURLWithPath:CommandLine.arguments[1]) as CFURL,nil)!
let image=CGImageSourceCreateImageAtIndex(src,0,nil)!
let ctx=CGContext(data:nil,width:1024,height:1024,bitsPerComponent:8,bytesPerRow:0,space:CGColorSpaceCreateDeviceRGB(),bitmapInfo:CGImageAlphaInfo.noneSkipLast.rawValue)!
ctx.setFillColor(CGColor(red:0.025,green:0.11,blue:0.13,alpha:1));ctx.fill(CGRect(x:0,y:0,width:1024,height:1024))
ctx.draw(image,in:CGRect(x:-53,y:-53,width:1130,height:1130))
let dest=CGImageDestinationCreateWithURL(URL(fileURLWithPath:CommandLine.arguments[2]) as CFURL,UTType.png.identifier as CFString,1,nil)!
CGImageDestinationAddImage(dest,ctx.makeImage()!,nil);precondition(CGImageDestinationFinalize(dest))
