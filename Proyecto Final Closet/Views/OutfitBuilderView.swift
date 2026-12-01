//
//  OutfitBuilderView.swift
//  Proyecto Final Closet
//
//  Created by iOS Lab UPMX on 11/30/26.
//

import SwiftUI

struct OutfitBuilderView: View {
    @Bindable var closetViewModel: ClosetViewModel
    @Bindable var outfitViewModel: OutfitBuilderViewModel
    let usuarioId: String
    
    var body: some View {
        NavigationStack {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 20) {
                    
                    // CARRIL 1: Parte Superior
                    CarrilPrendasView(
                        titulo: "Parte Superior",
                        prendas: closetViewModel.prendas(por: .superior),
                        seleccionId: $outfitViewModel.superiorSeleccionadaId
                    )
                    
                    // CARRIL 2: Parte Inferior
                    CarrilPrendasView(
                        titulo: "Parte Inferior",
                        prendas: closetViewModel.prendas(por: .inferior),
                        seleccionId: $outfitViewModel.inferiorSeleccionadaId
                    )
                    
                    // CARRIL 3: Calzado
                    CarrilPrendasView(
                        titulo: "Calzado",
                        prendas: closetViewModel.prendas(por: .calzado),
                        seleccionId: $outfitViewModel.calzadoSeleccionadoId
                    )
                    
                    // Botón principal para guardar la combinación
                    Button {
                        outfitViewModel.mostrarAlertaGuardado = true
                    } label: {
                        Label("Guardar este Outfit", systemImage: "heart.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(.borderedProminent)
                    .padding(.horizontal, 24)
                    .padding(.top, 8)
                }
                .padding(.vertical)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Armar Outfit")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        outfitViewModel.generarOutfitAleatorio(con: closetViewModel.prendas)
                    } label: {
                        Label("Aleatorio", systemImage: "dice.fill")
                    }
                }
            }
            .onAppear {
                outfitViewModel.sincronizarSeleccionInicial(con: closetViewModel.prendas)
            }
            // Alerta nativa para ponerle nombre al outfit antes de guardarlo
            .alert("Guardar Outfit", isPresented: $outfitViewModel.mostrarAlertaGuardado) {
                TextField("Ej. Casual viernes", text: $outfitViewModel.nombreNuevoOutfit)
                Button("Guardar") {
                    outfitViewModel.guardarOutfitActual(usuarioId: usuarioId)
                }
                Button("Cancelar", role: .cancel) {}
            } message: {
                Text("Dale un nombre a esta combinación para encontrarla rápido.")
            }
            // Alerta de confirmación
            .alert("Listo", isPresented: Binding(
                get: { outfitViewModel.mensajeFeedback != nil },
                set: { if !$0 { outfitViewModel.mensajeFeedback = nil } }
            )) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(outfitViewModel.mensajeFeedback ?? "")
            }
        }
    }
}

// Subvista reutilizable para cada carril horizontal scrolleable (HStack)
private struct CarrilPrendasView: View {
    let titulo: String
    let prendas: [Prenda]
    @Binding var seleccionId: String?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(titulo)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 24)
            
            if prendas.isEmpty {
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color.white.opacity(0.6))
                    .frame(height: 155)
                    .overlay {
                        Text("Sin prendas en \(titulo.lowercased())")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal, 24)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(spacing: 16) {
                        ForEach(prendas) { prenda in
                            PrendaCardView(prenda: prenda)
                                .id(prenda.id)
                                // Efecto visual sutil: la prenda centrada se ve al 100%, las de los lados un poco más pequeñas
                                .scrollTransition { content, phase in
                                    content
                                        .scaleEffect(phase.isIdentity ? 1.0 : 0.90)
                                        .opacity(phase.isIdentity ? 1.0 : 0.65)
                                }
                        }
                    }
                    .scrollTargetLayout()
                }
                .contentMargins(.horizontal, 90, for: .scrollContent)
                .scrollTargetBehavior(.viewAligned)
                .scrollPosition(id: $seleccionId)
                .frame(height: 165)
            }
        }
    }
}

// PREVIEW CON DATOS DE PRUEBA PARA VER LOS CARRILES EN EL CANVAS DE INMEDIATO
#Preview {
    let mockCloset = ClosetViewModel()
    mockCloset.prendas = [
        Prenda(id: "1", usuarioId: "u1", nombre: "Playera Blanca Básica", categoria: .superior, imagenURL: "", fechaCreacion: Date()),
        Prenda(id: "2", usuarioId: "u1", nombre: "Suéter Tejido Beige", categoria: .superior, imagenURL: "", fechaCreacion: Date()),
        Prenda(id: "3", usuarioId: "u1", nombre: "Chamarra Mezclilla", categoria: .superior, imagenURL: "", fechaCreacion: Date()),
        Prenda(id: "4", usuarioId: "u1", nombre: "Jeans Rectos Azul", categoria: .inferior, imagenURL: "", fechaCreacion: Date()),
        Prenda(id: "5", usuarioId: "u1", nombre: "Pantalón Chino Negro", categoria: .inferior, imagenURL: "", fechaCreacion: Date()),
        Prenda(id: "6", usuarioId: "u1", nombre: "Tenis Blancos Piel", categoria: .calzado, imagenURL: "", fechaCreacion: Date()),
        Prenda(id: "7", usuarioId: "u1", nombre: "Botines Chelsea", categoria: .calzado, imagenURL: "", fechaCreacion: Date())
    ]
    
    return OutfitBuilderView(
        closetViewModel: mockCloset,
        outfitViewModel: OutfitBuilderViewModel(),
        usuarioId: "u1"
    )
}
