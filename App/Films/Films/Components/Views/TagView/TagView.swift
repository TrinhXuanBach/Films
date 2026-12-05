//
//  TagView.swift
//  Films
//
//  Created by Admin on 11/10/26.
//

import SwiftUI

struct TagViewBeforeiOS16<Data: RandomAccessCollection, Content: View>: View
where Data.Element: Identifiable {
    let data: Data
    var spacing: CGFloat = 8
    @ViewBuilder let content: (Data.Element) -> Content

    @State private var sizes: [AnyHashable: CGSize] = [:]
    @State private var width: CGFloat = 0

    var body: some View {
        let result = arrange()

        ZStack(alignment: .topLeading) {
            ForEach(data) { item in
                let key = AnyHashable(item.id)
                content(item)
                    .fixedSize()
                    .background(
                        GeometryReader { proxy in
                            Color.clear.preference(key: ItemSizeKey.self,
                                                   value: [key: proxy.size])
                        }
                    )
                    .alignmentGuide(.leading) { _ in
                        return -(result.origins[key]?.x ?? 0) }
                    .alignmentGuide(.top) { _ in
                        return -(result.origins[key]?.y ?? 0) }
            }
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
        .frame(height: result.height, alignment: .topLeading)
        .background(
            GeometryReader { proxy in
                return Color.clear.preference(key: WidthKey.self, value: proxy.size.width)
            }
        )
        .onPreferenceChange(ItemSizeKey.self) { sizes = $0 }
        .onPreferenceChange(WidthKey.self) {
            width = $0
        }
    }

    private func arrange() -> (origins: [AnyHashable: CGPoint], height: CGFloat) {
        var origins: [AnyHashable: CGPoint] = [:]
        var x: CGFloat = 0, y: CGFloat = 0, rowHeight: CGFloat = 0        
        for item in data {
            let key = AnyHashable(item.id)
            let size = sizes[key] ?? .zero
            
            if x > 0, x + size.width > width {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            origins[key] = CGPoint(x: x, y: y)
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        return (origins, y + rowHeight)
    }
}

struct TagView: View {
    @Binding var tags: [TagModel]
    
    var body: some View {
        TagViewLayout(alignment: Alignment(horizontal: .leading, vertical: .center), spacing: 10) {
            ForEach(tags, id: \.id) { tag in
                Text(tag.title)
                    .padding()
                    .overlay {
                        Capsule()
                            .stroke(style: .init())
                    }
                
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
