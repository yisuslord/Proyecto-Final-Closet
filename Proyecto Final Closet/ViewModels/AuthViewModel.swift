//
//  AuthViewModel.swift
//  MyApp
//
//  Created by iOS Lab UPMX on 11/24/26.
//

import SwiftUI
import Observation

struct UsuarioApp: Codable, Identifiable {
    let id: String
    let nombre: String
    let email: String
    let password: String
}

@Observable
@MainActor
final class AuthViewModel {
    // Propiedades enlazadas directamente con tu LoginView
    var esModoRegistro: Bool = false
    var nombre: String = ""
    var email: String = ""
    var password: String = ""
    
    // Estado de sesión, carga y error
    var usuarioActual: UsuarioApp?
    var isAutenticado: Bool { usuarioActual != nil }
    var isCargando: Bool = false
    var errorMessage: String?
    
    private let usuariosKey = "closet_app_usuarios_registrados_v1"
    private let sesionActualKey = "closet_app_sesion_activa_v1"
    
    init() {
        restaurarSesion()
    }
    
    /// Método llamado por el botón principal de LoginView
    func autenticar() async {
        isCargando = true
        errorMessage = nil
        
        // Breve pausa para mostrar el ProgressView de forma fluida
        try? await Task.sleep(for: .milliseconds(350))
        
        if esModoRegistro {
            registrarUsuario()
        } else {
            iniciarSesion()
        }
        
        isCargando = false
    }
    
    private func registrarUsuario() {
        let nombreLimpio = nombre.trimmingCharacters(in: .whitespacesAndNewlines)
        let emailLimpio = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        
        guard !nombreLimpio.isEmpty else {
            errorMessage = "Ingresa tu nombre para crear la cuenta."
            return
        }
        guard emailLimpio.contains("@"), emailLimpio.contains(".") else {
            errorMessage = "Ingresa un correo electrónico válido (ej. nombre@correo.com)."
            return
        }
        guard password.count >= 6 else {
            errorMessage = "La contraseña debe tener al menos 6 caracteres."
            return
        }
        
        var usuarios = obtenerUsuariosGuardados()
        if usuarios.contains(where: { $0.email == emailLimpio }) {
            errorMessage = "Este correo ya está registrado. Cambia a Iniciar Sesión."
            return
        }
        
        let nuevoUsuario = UsuarioApp(
            id: UUID().uuidString,
            nombre: nombreLimpio,
            email: emailLimpio,
            password: password
        )
        
        usuarios.append(nuevoUsuario)
        guardarUsuarios(usuarios)
        limpiarCamposFormulario()
        iniciarSesionDirecta(usuario: nuevoUsuario)
    }
    
    private func iniciarSesion() {
        let emailLimpio = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let usuarios = obtenerUsuariosGuardados()
        
        guard let encontrado = usuarios.first(where: { $0.email == emailLimpio && $0.password == password }) else {
            errorMessage = "Correo o contraseña incorrectos. Si es tu primera vez, selecciona 'Crear Cuenta'."
            return
        }
        
        limpiarCamposFormulario()
        iniciarSesionDirecta(usuario: encontrado)
    }
    
    func iniciarModoDemo() {
        errorMessage = nil
        let demo = UsuarioApp(
            id: "demo_user_001",
            nombre: "Usuario Demo",
            email: "demo@closetapp.com",
            password: ""
        )
        iniciarSesionDirecta(usuario: demo)
    }
    
    func cerrarSesion() {
        usuarioActual = nil
        UserDefaults.standard.removeObject(forKey: sesionActualKey)
    }
    
    // MARK: - Persistencia local
    
    private func iniciarSesionDirecta(usuario: UsuarioApp) {
        self.usuarioActual = usuario
        if let data = try? JSONEncoder().encode(usuario) {
            UserDefaults.standard.set(data, forKey: sesionActualKey)
        }
    }
    
    private func restaurarSesion() {
        guard let data = UserDefaults.standard.data(forKey: sesionActualKey),
              let usuario = try? JSONDecoder().decode(UsuarioApp.self, from: data) else { return }
        self.usuarioActual = usuario
    }
    
    private func obtenerUsuariosGuardados() -> [UsuarioApp] {
        guard let data = UserDefaults.standard.data(forKey: usuariosKey),
              let lista = try? JSONDecoder().decode([UsuarioApp].self, from: data) else {
            return []
        }
        return lista
    }
    
    private func guardarUsuarios(_ usuarios: [UsuarioApp]) {
        if let data = try? JSONEncoder().encode(usuarios) {
            UserDefaults.standard.set(data, forKey: usuariosKey)
        }
    }
    
    private func limpiarCamposFormulario() {
        nombre = ""
        email = ""
        password = ""
        errorMessage = nil
    }
}
