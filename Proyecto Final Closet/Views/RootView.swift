//
//  RootView.swift
//  MyApp
//
//  Created by iOS Lab UPMX on 11/24/26.
//

import SwiftUI

struct RootView: View {
    @State private var authViewModel = AuthViewModel()
    @State private var closetViewModel = ClosetViewModel()
    @State private var outfitViewModel = OutfitBuilderViewModel()
    
    var body: some View {
        Group {
            if let usuario = authViewModel.usuarioActual {
                TabView {
                    ClosetView(
                        closetViewModel: closetViewModel,
                        usuarioId: usuario.id,
                        onCerrarSesion: {
                            authViewModel.cerrarSesion()
                            closetViewModel.prendas = []
                            outfitViewModel.outfitsGuardados = []
                        }
                    )
                    .tabItem {
                        Label("Mi Clóset", systemImage: "hanger")
                    }
                    
                    OutfitBuilderView(
                        closetViewModel: closetViewModel,
                        outfitViewModel: outfitViewModel,
                        usuarioId: usuario.id
                    )
                    .tabItem {
                        Label("Armar Outfit", systemImage: "square.stack.3d.up.fill")
                    }
                    
                    OutfitsGuardadosView(
                        outfitViewModel: outfitViewModel,
                        closetViewModel: closetViewModel
                    )
                    .tabItem {
                        Label("Mis Outfits", systemImage: "heart.fill")
                    }
                }
                .transition(.opacity)
            } else {
                LoginView(authViewModel: authViewModel) {
                    cargarDatosDeDemostracion()
                    authViewModel.iniciarModoDemo()
                }
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: authViewModel.isAutenticado)
    }
    
    /// Carga prendas iniciales cuando entras por Modo Demostración
    private func cargarDatosDeDemostracion() {
        let demoId = "demo_user_001"
        closetViewModel.prendas = [
            Prenda(id: "p1", usuarioId: demoId, nombre: "Playera Blanca Básica", categoria: .superior, imagenURL: "", fechaCreacion: Date()),
            Prenda(id: "p2", usuarioId: demoId, nombre: "Suéter Tejido Beige", categoria: .superior, imagenURL: "", fechaCreacion: Date()),
            Prenda(id: "p3", usuarioId: demoId, nombre: "Chamarra Mezclilla", categoria: .superior, imagenURL: "", fechaCreacion: Date()),
            Prenda(id: "p4", usuarioId: demoId, nombre: "Jeans Rectos Azul", categoria: .inferior, imagenURL: "", fechaCreacion: Date()),
            Prenda(id: "p5", usuarioId: demoId, nombre: "Pantalón Chino Negro", categoria: .inferior, imagenURL: "", fechaCreacion: Date()),
            Prenda(id: "p6", usuarioId: demoId, nombre: "Tenis Blancos Piel", categoria: .calzado, imagenURL: "", fechaCreacion: Date()),
            Prenda(id: "p7", usuarioId: demoId, nombre: "Botines Chelsea", categoria: .calzado, imagenURL: "", fechaCreacion: Date()),
            Prenda(id: "p8", usuarioId: demoId, nombre: "Gorra Negra Minimal", categoria: .accesorio, imagenURL: "", fechaCreacion: Date())
        ]
    }
}
