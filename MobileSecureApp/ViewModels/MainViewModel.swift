//
//  MainViewModel.swift
//  MobileSecureApp
//
//  Created by Héctor Pérez García on 30/08/26.
//

import Foundation
import UIKit
import CoreLocation

class MainViewModel {
    var onLogsUpdated: (() -> Void)?
    var onError: ((String) -> Void)?
    
    private(set) var logs: [SecurityLog] = []
    
    func executeSecureAuthentication(operatorID: String) {
        guard !operatorID.trimmingCharacters(in: .whitespaces).isEmpty else {
            onError?("El ID de operador es obligatorio.")
            return
        }
        
        HardwareService.shared.authenticateBiometrics { [weak self] success, error in
            guard let self = self else { return }
            if success {
                if let data = operatorID.data(using: .utf8) {
                    KeychainHelper.shared.save(data, service: "com.mobilesecureapp.auth", account: "currentUser")
                }
                
                APIService.shared.registerLog(name: operatorID, job: "Operator") { result in
                    switch result {
                    case .success(let response):
                        self.createLogRecord(operatorID: operatorID, serverID: response.id ?? "001")
                    case .failure(let error):
                        DispatchQueue.main.async {
                            self.onError?("Error en POST: \(error.localizedDescription)")
                        }
                    }
                }
            } else {
                self.onError?("Autenticación biométrica fallida o cancelada.")
            }
        }
    }
    
    private func createLogRecord(operatorID: String, serverID: String) {
        let device = UIDevice.current
        let loc = HardwareService.shared.currentLocation
        
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        let timestamp = formatter.string(from: Date())
        
        let newLog = SecurityLog(
            id: serverID,
            operatorID: operatorID,
            deviceModel: device.model,
            osVersion: "\(device.systemName) \(device.systemVersion)",
            timestamp: timestamp,
            latitude: loc?.latitude ?? 0.0,
            longitude: loc?.longitude ?? 0.0
        )
        
        DispatchQueue.main.async {
            self.logs.insert(newLog, at: 0)
            self.onLogsUpdated?()
        }
    }
}
