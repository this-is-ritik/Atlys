//
//  LoginView.swift
//  Atlys
//
//  Created by Ritik Sharma on 02/11/25.
//

import SwiftUI
import SDWebImageSwiftUI

struct LoginView: View {
    
    @ObservedObject private var viewModel: LoginViewModel
    let height: CGFloat = 250
    @State private var number: String = ""
    
    init(viewModel: LoginViewModel) {
        self.viewModel = viewModel
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16, content: {
            VStack(spacing: 16) {
                viewModel.getHeader().map {
                    Text($0)
                        .padding(.horizontal, 16)
                }
                
                NewCarousalView(data: viewModel.getImages(), height: height) { url in
                    WebImage(url: url)
                        .resizable()
                        .frame(width: height, height: height)
                        .aspectRatio(contentMode: .fill)
                }
                .layoutPriority(-1)
                viewModel.getDescription().map {
                    Text($0)
                }
            }
            VStack(alignment: .center, spacing: 16) {
                
                ScrollView(content: {
                    TextField("Enter mobile number", text: $number)
                })
                .scrollDisabled(true)
                viewModel.getFooter().map {
                    Text($0)
                }
            }
            .padding(.horizontal, 16)
        })
        .ignoresSafeArea(.all)
        .padding(.top, self.safeAreaInsets.top)
        .padding(.bottom, self.safeAreaInsets.bottom)
    }
}

extension View {
    var safeAreaInsets: EdgeInsets {
        let insets = UIApplication.shared.windows.first!.safeAreaInsets
        let topInsets: CGFloat = (insets.top > .zero ? insets.top : 16)
        let bottomInsets: CGFloat = (insets.bottom > .zero ? insets.bottom : 16)
        return EdgeInsets(top: topInsets, leading: insets.left, bottom: bottomInsets, trailing: insets.right)
        
    }
}
