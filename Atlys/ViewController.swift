//
//  ViewController.swift
//  Atlys
//
//  Created by Ritik Sharma on 02/11/25.
//

import UIKit
import SwiftUI

final class ViewController: UIViewController {

    @IBAction func ctaTapped(_ sender: Any) {
        let vm = LoginViewModel()
        let view = LoginView(viewModel: vm)
        let vc = UIHostingController(rootView: view)
        vc.view.backgroundColor = .systemCyan.withAlphaComponent(0.9)
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
}

