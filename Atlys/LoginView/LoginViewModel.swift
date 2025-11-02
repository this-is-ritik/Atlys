//
//  LoginViewModel.swift
//  Atlys
//
//  Created by Ritik Sharma on 02/11/25.
//

import Foundation
import SwiftUI
import Combine

final class LoginViewModel: ObservableObject {
    @Published var model: LoginModel?
    
    init() {
        self.fetchData()
    }
    
    
    func getImages() -> [URL] {
        return model?.persuasion?.imgUrls?.compactMap({ URL(string: $0)}) ?? []
    }
    
    func getHeader() -> String? {
        return model?.header ?? "Atlys"
    }
    
    func getDescription() -> String? {
        return model?.description ?? "Get Visas On Time"
    }
    
    func getFooter() -> String? {
        return model?.footer ?? "By continuing, you agree to our terms and privacy policy."
    }
    
    func fetchData() {
        guard let url = URL(string: "https://demo4627632.mockable.io/LiveActivityPoc") else { return }
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = "POST"
        Task { @MainActor [weak self] in
            do {
                let (data, _) = try await URLSession.shared.data(for: urlRequest)
                self?.model = try JSONDecoder().decode(LoginModel.self, from: data)
            } catch {
                debugPrint("Something went wrong!!!")
            }
        }
    }
    
}
