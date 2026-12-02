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
                    if closetViewModel.prendas.isEmpty {
                        closetViewModel.cargarDesdeJSONLocal()
                    }
                    authViewModel.iniciarModoDemo()
                }
                .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: authViewModel.isAutenticado)
    }
}
