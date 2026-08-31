//
//  ViewController.swift
//  MobileSecureApp
//
//  Created by Héctor Pérez García on 30/08/26.
//

import UIKit

class ViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {

    private let iconImageView: UIImageView = {
        let iv = UIImageView(image: UIImage(systemName: "lock.shield.fill"))
        iv.tintColor = .systemBlue
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        return iv
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Acceso Seguro a Telemetría"
        label.font = .systemFont(ofSize: 18, weight: .bold)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let inputTextField: UITextField = {
        let tf = UITextField()
        tf.placeholder = "Ingrese ID de Operador"
        tf.borderStyle = .roundedRect
        tf.textAlignment = .center
        tf.translatesAutoresizingMaskIntoConstraints = false
        return tf
    }()
    
    private let actionButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setTitle("Autenticar y Cargar Datos", for: .normal)
        btn.titleLabel?.font = .systemFont(ofSize: 16, weight: .bold)
        btn.translatesAutoresizingMaskIntoConstraints = false
        return btn
    }()
    
    private let tableView: UITableView = {
        let tv = UITableView()
        tv.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        tv.translatesAutoresizingMaskIntoConstraints = false
        return tv
    }()

    private let viewModel = MainViewModel()

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupBindings()
    }

    private func setupUI() {
        view.backgroundColor = .systemBackground
        
        view.addSubview(iconImageView)
        view.addSubview(titleLabel)
        view.addSubview(inputTextField)
        view.addSubview(actionButton)
        view.addSubview(tableView)
        
        tableView.dataSource = self
        actionButton.addTarget(self, action: #selector(didTapAuthenticate), for: .touchUpInside)
        
        NSLayoutConstraint.activate([
            iconImageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            iconImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            iconImageView.heightAnchor.constraint(equalToConstant: 60),
            
            titleLabel.topAnchor.constraint(equalTo: iconImageView.bottomAnchor, constant: 12),
            titleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            inputTextField.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 16),
            inputTextField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            inputTextField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32),
            
            actionButton.topAnchor.constraint(equalTo: inputTextField.bottomAnchor, constant: 16),
            actionButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            tableView.topAnchor.constraint(equalTo: actionButton.bottomAnchor, constant: 20),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }

    private func setupBindings() {
        viewModel.onLogsUpdated = { [weak self] in
            self?.tableView.reloadData()
        }
        viewModel.onError = { [weak self] message in
            let alert = UIAlertController(title: "Seguridad", message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "Aceptar", style: .default))
            self?.present(alert, animated: true)
        }
    }

    @objc private func didTapAuthenticate() {
        view.endEditing(true)
        viewModel.executeSecureAuthentication(operatorID: inputTextField.text ?? "")
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.logs.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell(style: .subtitle, reuseIdentifier: "cell")
        let log = viewModel.logs[indexPath.row]
        cell.textLabel?.text = "Estado: Autenticado | Op: \(log.operatorID)"
        cell.detailTextLabel?.numberOfLines = 3
        cell.detailTextLabel?.text = "Device: \(log.deviceModel) (\(log.osVersion))\nFecha: \(log.timestamp)\nGPS: Lat \(log.latitude), Lon \(log.longitude)"
        cell.imageView?.image = UIImage(systemName: "checkmark.seal.fill")
        cell.imageView?.tintColor = .systemGreen
        return cell
    }
}

