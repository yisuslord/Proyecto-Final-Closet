//
//  AuthViewModel.swift
//  MyApp
//
//  Created by iOS Lab UPMX on 11/24/26.
//

import Foundation
import Observation

@Observable
@MainActor
final class AuthViewModel {
    // Estado que observa la UI
    var usuarioActual: UsuarioDTO?
    var isAutenticado: Bool { usuarioActual != nil }
    var isCargando: Bool = false
    var errorMessage: String?
    
    // Campos del formulario
    var nombre: String = ""
    var email: String = ""
    var password: String = ""
    var esModoRegistro: Bool = false
    
    init() {
        verificarSesionExistente()
    }
    
    func verificarSesionExistente() {
        if let token = KeychainService.shared.getToken(), !token.isEmpty {
            // En producción, aquí harías un GET /me para traer los datos reales del usuario.
            // Por ahora restauramos una sesión básica si ya existe token en Keychain:
            self.usuarioActual = UsuarioDTO(
                id: "restored_user",
                nombre: "Usuario",
                email: "usuario@closetapp.com"
            )
        }
    }
    
    /// Método unificado que llama LoginView al presionar el botón principal
    func autenticar() async {
        if esModoRegistro {
            await registrarUsuario()
        } else {
            await iniciarSesion()
        }
    }
    
    func iniciarSesion() async {
        guard validarCampos(esRegistro: false) else { return }
        
        isCargando = true
        errorMessage = nil
        
        let payload = LoginRequest(email: email, password: password)
        
        do {
            let response: AuthResponse = try await NetworkService.shared.request(
                endpoint: "/auth/login",
                method: "POST",
                body: payload,
                requiresAuth: false
            )
            
            _ = KeychainService.shared.saveToken(response.token)
            self.usuarioActual = response.usuario
            limpiarFormulario()
            
        } catch {
            self.errorMessage = error.localizedDescription
        }
        
        isCargando = false
    }
    
    func registrarUsuario() async {
        guard validarCampos(esRegistro: true) else { return }
        
        isCargando = true
        errorMessage = nil
        
        let payload = RegisterRequest(nombre: nombre, email: email, password: password)
        
        do {
            let response: AuthResponse = try await NetworkService.shared.request(
                endpoint: "/auth/register",
                method: "POST",
                body: payload,
                requiresAuth: false
            )
            
            _ = KeychainService.shared.saveToken(response.token)
            self.usuarioActual = response.usuario
            limpiarFormulario()
            
        } catch {
            self.errorMessage = error.localizedDescription
        }
        
        isCargando = false
    }
    
    /// Acceso rápido con ropa precargada para probar la app sin servidor activo
    func iniciarModoDemo() {
        usuarioActual = UsuarioDTO(
            id: "demo_user_001",
            nombre: "Usuario Demo",
            email: "demo@closetapp.com"
        )
    }
    
    func cerrarSesion() {
        KeychainService.shared.deleteToken()
        usuarioActual = nil
        limpiarFormulario()
    }
    
    // Validación básica en cliente antes de gastar datos de red
    private func validarCampos(esRegistro: Bool) -> Bool {
        if esRegistro && nombre.trimmingCharacters(in: .whitespaces).isEmpty {
            errorMessage = "Por favor ingresa tu nombre."
            return false
        }
        guard email.contains("@"), email.contains(".") else {
            errorMessage = "Ingresa un correo electrónico válido."
            return false
        }
        guard password.count >= 6 else {
            errorMessage = "La contraseña debe tener al menos 6 caracteres."
            return false
        }
        return true
    }
    
    private func limpiarFormulario() {
        nombre = ""
        email = ""
        password = ""
    }
}
