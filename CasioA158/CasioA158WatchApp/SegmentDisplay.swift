import SwiftUI

// Vector LCD segment displays (7-segment digits and 14-segment alphanumerics)
// matching the Casio module 593 look. Geometry mirrors art/casio-face.mjs.

enum SegmentKind {
    case seven
    case fourteen
}

struct SegmentPolys {
    var lit: [[CGPoint]] = []
    var ghost: [[CGPoint]] = []
}

enum SegmentDisplay {

    // MARK: - Geometry primitives

    private static func hSeg(_ yc: CGFloat, _ x0: CGFloat, _ x1: CGFloat,
                             _ u: CGFloat, _ g: CGFloat) -> [CGPoint] {
        [CGPoint(x: x0 + g, y: yc),
         CGPoint(x: x0 + g + u, y: yc - u),
         CGPoint(x: x1 - g - u, y: yc - u),
         CGPoint(x: x1 - g, y: yc),
         CGPoint(x: x1 - g - u, y: yc + u),
         CGPoint(x: x0 + g + u, y: yc + u)]
    }

    private static func vSeg(_ xc: CGFloat, _ y0: CGFloat, _ y1: CGFloat,
                             _ u: CGFloat, _ g: CGFloat) -> [CGPoint] {
        [CGPoint(x: xc, y: y0 + g),
         CGPoint(x: xc + u, y: y0 + g + u),
         CGPoint(x: xc + u, y: y1 - g - u),
         CGPoint(x: xc, y: y1 - g),
         CGPoint(x: xc - u, y: y1 - g - u),
         CGPoint(x: xc - u, y: y0 + g + u)]
    }

    private static func diag(_ x0: CGFloat, _ y0: CGFloat, _ x1: CGFloat, _ y1: CGFloat,
                             _ u: CGFloat, _ g: CGFloat) -> [CGPoint] {
        let dx = x1 - x0, dy = y1 - y0
        let len = (dx * dx + dy * dy).squareRoot()
        let nx = -dy / len * u * 0.8, ny = dx / len * u * 0.8
        let ix = dx / len * (g + u), iy = dy / len * (g + u)
        return [CGPoint(x: x0 + ix + nx, y: y0 + iy + ny),
                CGPoint(x: x1 - ix + nx, y: y1 - iy + ny),
                CGPoint(x: x1 - ix - nx, y: y1 - iy - ny),
                CGPoint(x: x0 + ix - nx, y: y0 + iy - ny)]
    }

    // MARK: - Segment layouts

    private static func sevenGeometry(w: CGFloat, h: CGFloat, t: CGFloat,
                                      g: CGFloat) -> [(String, [CGPoint])] {
        let u = t / 2
        return [
            ("A", hSeg(u, 0, w, u, g)),
            ("B", vSeg(w - u, 0, h / 2, u, g)),
            ("C", vSeg(w - u, h / 2, h, u, g)),
            ("D", hSeg(h - u, 0, w, u, g)),
            ("E", vSeg(u, h / 2, h, u, g)),
            ("F", vSeg(u, 0, h / 2, u, g)),
            ("G", hSeg(h / 2, 0, w, u, g)),
        ]
    }

    private static func fourteenGeometry(w: CGFloat, h: CGFloat, t: CGFloat,
                                         g: CGFloat) -> [(String, [CGPoint])] {
        let u = t / 2
        let cx = w / 2, cy = h / 2
        let inset = t * 1.1
        return [
            ("A", hSeg(u, 0, w, u, g)),
            ("B", vSeg(w - u, 0, cy, u, g)),
            ("C", vSeg(w - u, cy, h, u, g)),
            ("D", hSeg(h - u, 0, w, u, g)),
            ("E", vSeg(u, cy, h, u, g)),
            ("F", vSeg(u, 0, cy, u, g)),
            ("G1", hSeg(cy, 0, cx + u * 0.4, u, g)),
            ("G2", hSeg(cy, cx - u * 0.4, w, u, g)),
            ("I", vSeg(cx, 0, cy, u, g)),
            ("L", vSeg(cx, cy, h, u, g)),
            ("Hs", diag(inset, inset, cx - u, cy - u, u, g)),
            ("J", diag(w - inset, inset, cx + u, cy - u, u, g)),
            ("K", diag(cx - u, cy + u, inset, h - inset, u, g)),
            ("M", diag(cx + u, cy + u, w - inset, h - inset, u, g)),
        ]
    }

    // MARK: - Character maps

    private static let sevenMap: [Character: Set<String>] = [
        "0": ["A", "B", "C", "D", "E", "F"],
        "1": ["B", "C"],
        "2": ["A", "B", "G", "E", "D"],
        "3": ["A", "B", "G", "C", "D"],
        "4": ["F", "G", "B", "C"],
        "5": ["A", "F", "G", "C", "D"],
        "6": ["A", "F", "G", "E", "D", "C"],
        "7": ["A", "B", "C"],
        "8": ["A", "B", "C", "D", "E", "F", "G"],
        "9": ["A", "B", "C", "D", "F", "G"],
        "-": ["G"],
        " ": [],
    ]

    private static let fourteenMap: [Character: Set<String>] = [
        "A": ["A", "B", "C", "E", "F", "G1", "G2"],
        "B": ["A", "B", "C", "D", "I", "L", "G2"],
        "C": ["A", "D", "E", "F"],
        "D": ["A", "B", "C", "D", "I", "L"],
        "E": ["A", "D", "E", "F", "G1", "G2"],
        "F": ["A", "E", "F", "G1", "G2"],
        "G": ["A", "C", "D", "E", "F", "G2"],
        "H": ["B", "C", "E", "F", "G1", "G2"],
        "I": ["A", "D", "I", "L"],
        "J": ["B", "C", "D", "E"],
        "K": ["E", "F", "G1", "J", "M"],
        "L": ["D", "E", "F"],
        "M": ["B", "C", "E", "F", "Hs", "J"],
        "N": ["B", "C", "E", "F", "Hs", "M"],
        "O": ["A", "B", "C", "D", "E", "F"],
        "P": ["A", "B", "E", "F", "G1", "G2"],
        "Q": ["A", "B", "C", "D", "E", "F", "M"],
        "R": ["A", "B", "E", "F", "G1", "G2", "M"],
        "S": ["A", "C", "D", "F", "G1", "G2"],
        "T": ["A", "I", "L"],
        "U": ["B", "C", "D", "E", "F"],
        "V": ["E", "F", "K", "J"],
        "W": ["B", "C", "E", "F", "K", "M"],
        "X": ["Hs", "J", "K", "M"],
        "Y": ["Hs", "J", "L"],
        "Z": ["A", "D", "J", "K"],
        "0": ["A", "B", "C", "D", "E", "F"],
        "1": ["B", "C"],
        "2": ["A", "B", "G1", "G2", "E", "D"],
        "3": ["A", "B", "G2", "C", "D"],
        "4": ["F", "G1", "G2", "B", "C"],
        "5": ["A", "F", "G1", "G2", "C", "D"],
        "6": ["A", "F", "G1", "G2", "E", "D", "C"],
        "7": ["A", "B", "C"],
        "8": ["A", "B", "C", "D", "E", "F", "G1", "G2"],
        "9": ["A", "B", "C", "D", "F", "G1", "G2"],
        "-": ["G1", "G2"],
        " ": [],
    ]

    static func polys(for char: Character, kind: SegmentKind,
                      w: CGFloat, h: CGFloat, t: CGFloat, g: CGFloat) -> SegmentPolys {
        let geometry: [(String, [CGPoint])]
        let lit: Set<String>
        switch kind {
        case .seven:
            geometry = sevenGeometry(w: w, h: h, t: t, g: g)
            lit = sevenMap[char] ?? []
        case .fourteen:
            geometry = fourteenGeometry(w: w, h: h, t: t, g: g)
            lit = fourteenMap[Character(char.uppercased())] ?? []
        }
        var result = SegmentPolys()
        for (name, poly) in geometry {
            if lit.contains(name) {
                result.lit.append(poly)
            } else {
                result.ghost.append(poly)
            }
        }
        return result
    }
}

struct PolysShape: Shape {
    let polys: [[CGPoint]]

    func path(in rect: CGRect) -> Path {
        var path = Path()
        for poly in polys {
            guard let first = poly.first else { continue }
            path.move(to: first)
            for p in poly.dropFirst() {
                path.addLine(to: p)
            }
            path.closeSubpath()
        }
        return path
    }
}

/// One LCD cell (digit or letter) placed with its top-left corner at `origin`
/// in the 410x502 face coordinate space.
struct SegmentCell: View {
    var char: Character
    var kind: SegmentKind
    var origin: CGPoint
    var cellWidth: CGFloat
    var cellHeight: CGFloat
    var thickness: CGFloat
    var gap: CGFloat
    var color: Color
    var ghostOpacity: Double = 0.055

    var body: some View {
        let p = SegmentDisplay.polys(for: char, kind: kind,
                                     w: cellWidth, h: cellHeight,
                                     t: thickness, g: gap)
        ZStack(alignment: .topLeading) {
            PolysShape(polys: p.ghost)
                .fill(color)
                .opacity(ghostOpacity)
            PolysShape(polys: p.lit)
                .fill(color)
            PolysShape(polys: p.lit)
                .stroke(color, style: StrokeStyle(lineWidth: 1.6, lineJoin: .round))
        }
        .frame(width: cellWidth, height: cellHeight, alignment: .topLeading)
        .offset(x: origin.x, y: origin.y)
    }
}
