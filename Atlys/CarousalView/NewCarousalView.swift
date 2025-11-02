//
//  NewCarousalView.swift
//  Atlys
//
//  Created by Ritik Sharma on 02/11/25.
//

import SwiftUI
import Combine

struct NewCarousalView<Content: View, T: Any>: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var dragOffset: CGFloat = .zero
    @ObservedObject private var vm = NewCarousalVM<T>()
    
    private let data: [T]
    private let content: (T) -> Content
    private let height: CGFloat
    private let itemWidth: CGFloat
    private let cornerRadius: CGFloat
    private let transition: TransitionType
    
    // MARK: - Init
    init(
        data: [T],
        secondsDisplayingBanner: Double = 1,
        height: CGFloat = 200,
        cornerRadius: CGFloat = 12,
        transition: TransitionType = .scale,
        @ViewBuilder content: @escaping (T) -> Content
    ) {
        self.data = data
        self.content = content
        self.height = height
        self.itemWidth = height
        self.cornerRadius = cornerRadius
        self.transition = transition
        var newData = data
        if data.count > 2 {
            let prefix = Array(data.prefix(2))
            let suffix = Array(data.suffix(2))
            newData = suffix + data + prefix
        }
        self.vm.loopingData = newData
        self.vm.seconds = secondsDisplayingBanner
    }
    
    // MARK: - Body
    var body: some View {
        GeometryReader { outerProxy in
            let totalWidth = outerProxy.size.width
            let spacing: CGFloat = -(totalWidth - itemWidth)/2
            VStack(spacing: 8) {
                ScrollViewReader { scrollProxy in
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: spacing) {
                            ForEach(Array(vm.loopingData.enumerated()), id: \.offset) { index, item in
                                GeometryReader { proxy in
                                    let midX = proxy.frame(in: .global).midX
                                    let screenMidX = totalWidth / 2
                                    let distance = abs(midX - screenMidX)
                                    let scale = max(0.5, 1 - (distance / totalWidth))
                                    
                                    content(item)
                                        .frame(width: itemWidth, height: height)
                                        .clipShape(RoundedRectangle(cornerRadius: 16))
                                        .scaleEffect(transition == .scale ? scale : 1)
                                        .clipShape(RoundedRectangle(cornerRadius: 16))
                                }
                                .frame(width: itemWidth, height: height)
                                .id(index)
                            }
                        }
                        .scrollClipDisabled(false)
                        .gesture (
                            DragGesture()
                                .onChanged { value in
                                    vm.stopAutoScroll()
                                    self.dragOffset = value.translation.width
                                }
                                .onEnded { value in
                                    if dragOffset > .zero {
                                        vm.decrease()
                                    } else {
                                        vm.increase()
                                    }
                                    DispatchQueue.main.async(execute: {
                                        self.vm.startAutoScroll()
                                    })
                                }
                        )
                    }
                    .onAppear {
                        handleInfiniteLoop(scrollProxy: scrollProxy)
                        vm.startAutoScroll()
                    }
                    .onChange(of: vm.currentIndex, { (_, _) in
                        self.handleInfiniteLoop(scrollProxy: scrollProxy)
                    })
                }
                
                HStack(spacing: 8) {
                    ForEach(Array(vm.loopingData.enumerated()), id: \.offset) { (index, _) in
                        if index != .zero && index != 1 && index != vm.loopingData.count - 1 && index != vm.loopingData.count - 2 {
                            Circle()
                                .stroke(Color.gray.opacity(0.4), lineWidth: 1)
                                .background(
                                    Circle()
                                        .fill(index == vm.getSelectedIndex() ? Color.gray : Color.clear)
                                )
                                .frame(width: 8, height: 8)
                        }
                    }
                }
                .padding(8)
                .background(Color.gray.luminanceToAlpha())
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
        .frame(height: height + 40)
        .onChange(of: scenePhase, { (_, _) in
            switch scenePhase {
            case .active:
                vm.startAutoScroll()
            default:
                vm.stopAutoScroll()
            }
        })
    }
    
    // MARK: - Loop handler
    private func handleInfiniteLoop(scrollProxy: ScrollViewProxy) {
        withAnimation(vm.shouldAnimate ? .linear(duration: 0.3) : .none) {
            scrollProxy.scrollTo(vm.currentIndex, anchor: .center)
        }
    }
}

enum TransitionType {
    case scale
    case none
}
