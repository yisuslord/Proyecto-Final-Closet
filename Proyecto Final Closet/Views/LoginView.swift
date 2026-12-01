//
//  LoginView.swift
//  MyApp
//
//  Created by iOS Lab UPMX on 11/24/26.
//

import SwiftUI

struct LoginView: View {
    @Bindable var authViewModel: AuthViewModel
    let onModoDemoSeleccionado: () -> Void
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 28) {
                    // Cabecera / Branding
                    VStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(Color.accentColor.opacity(0.12))
                                .frame(width: 88, height: 88)
                            Image(systemName: "hanger")
                                .font(.system(size: 40, weight: .semibold))
                                .foregroundStyle(Color.accentColor)
                        }
                        
                        Text("Mi Clóset Digital")
                            .font(.title)
                            .fontWeight(.bold)
                        
                        Text("Organiza tu ropa y combina tus mejores outfits en segundos.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                    }
                    .padding(.top, 24)
                    
                    // Selector Iniciar Sesión / Registro
                    Picker("Modo", selection: $authViewModel.esModoRegistro) {
                        Text("Iniciar Sesión").tag(false)
                        Text("Crear Cuenta").tag(true)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal, 24)
                    
                    // Formulario
                    VStack(spacing: 16) {
                        if authViewModel.esModoRegistro {
                            TextField("Tu nombre", text: $authViewModel.nombre)
                                .textContentType(.name)
                                .padding()
                                .background(Color(.secondarySystemGroupedBackground))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        
                        TextField("Correo electrónico", text: $authViewModel.email)
                            .textContentType(.emailAddress)
                            .keyboardType(.emailAddress)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .padding()
                            .background(Color(.secondarySystemGroupedBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        
                        SecureField("Contraseña", text: $authViewModel.password)
                            .textContentType(authViewModel.esModoRegistro ? .newPassword : .password)
                            .padding()
                            .background(Color(.secondarySystemGroupedBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .padding(.horizontal, 24)
                    
                    // Mensaje de error
                    if let error = authViewModel.errorMessage {
                        Text(error)
                            .font(.footnote)
                            .foregroundStyle(.red)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                    }
                    
                    // Botón principal
                    Button {
                        Task {
                            await authViewModel.autenticar()
                        }
                    } label: {
                        if authViewModel.isCargando {
                            ProgressView()
                                .tint(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                        } else {
                            Text(authViewModel.esModoRegistro ? "Registrarme" : "Entrar")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(authViewModel.isCargando)
                    .padding(.horizontal, 24)
                    
                    Divider()
                        .padding(.horizontal, 40)
                    
                    // Botón para probar toda la app al instante con datos de ejemplo
                    Button {
                        onModoDemoSeleccionado()
                    } label: {
                        Label("Entrar en Modo Demostración", systemImage: "sparkles")
                            .font(.subheadline)
                            .fontWeight(.medium)
                    }
                    .foregroundStyle(.secondary)
                }
                .padding(.bottom, 32)
            }
            .background(Color(.systemGroupedBackground))
        }
    }
}
