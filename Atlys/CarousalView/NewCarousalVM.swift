//
//  NewCarousalVM.swift
//  Atlys
//
//  Created by Ritik Sharma on 02/11/25.
//

import Foundation
import SwiftUI
import Combine

final class NewCarousalVM<T: Any>: ObservableObject {
    @Published var currentIndex: Int = 2
    @Published var loopingData: [T] = []
    private(set) var shouldAnimate: Bool = true {
        didSet {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4, execute: { [weak self] in
                self?.shouldAnimate = true
            })
        }
    }
    private var timer: Timer?
    var seconds: Double = 3
    
    init() {}
    
    func startAutoScroll() {
        self.stopAutoScroll()
        self.timer = Timer.scheduledTimer(withTimeInterval: seconds, repeats: true, block: { [weak self] timer in
            guard let weakSelf = self else {
                timer.invalidate()
                return
            }
            weakSelf.currentIndex = min(weakSelf.currentIndex, weakSelf.loopingData.count - 1)
            if weakSelf.currentIndex >= weakSelf.loopingData.count - 3 {
                weakSelf.shouldAnimate = false
                weakSelf.currentIndex = 4 + weakSelf.currentIndex - weakSelf.loopingData.count
            } else {
                weakSelf.shouldAnimate = true
                weakSelf.currentIndex += 1
            }
        })
    }
    
    func stopAutoScroll() {
        self.timer?.invalidate()
        self.timer = nil
    }
    
    func increase() {
        if (self.currentIndex == self.loopingData.count - 2) {
            self.shouldAnimate = false
            self.currentIndex = 2
        } else {
            self.currentIndex += 1
        }
    }
    
    func decrease() {
        if self.currentIndex == 1 {
            self.shouldAnimate = false
            self.currentIndex = self.loopingData.count - 3
        } else {
            self.currentIndex = max(1, self.currentIndex - 1)
        }
    }
    
    func getSelectedIndex() -> Int {
        if self.currentIndex >= self.loopingData.count - 3 {
            return 4 + self.currentIndex - self.loopingData.count
        } else if self.currentIndex < 2 {
            return self.loopingData.count - 4 + self.currentIndex
        } else {
            return self.currentIndex
        }
    }
}
