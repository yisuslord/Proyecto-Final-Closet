//
//  OutfitDetalleView.swift
//  Proyecto Final Closet
//
//  Created by iOS Lab UPMX on 12/2/26.
//

import SwiftUI

struct OutfitDetalleView: View {
    let outfit: Outfit
    @Bindable var closetViewModel: ClosetViewModel
    @Bindable var outfitViewModel: OutfitBuilderViewModel
    
    @Environment(\.dismiss) private var dismiss
    @State private var mostrarConfirmacionEliminar: Bool = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Cabecera con fecha de creación
                HStack {
                    Label("Creado el \(outfit.fechaCreacion.formatted(date: .abbreviated, time: .omitted))", systemImage: "calendar")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                
                // Tarjetas de las 3 piezas que forman el outfit
                VStack(spacing: 14) {
                    piezaOutfitCard(
                        etiqueta: "Parte Superior",
                        prendaId: outfit.prendaSuperiorId,
                        iconoFallback: "tshirt.fill"
                    )
                    
                    piezaOutfitCard(
                        etiqueta: "Parte Inferior",
                        prendaId: outfit.prendaInferiorId,
                        iconoFallback: "figure.walk"
                    )
                    
                    piezaOutfitCard(
                        etiqueta: "Calzado",
                        prendaId: outfit.calzadoId,
                        iconoFallback: "shoe.fill"
                    )
                }
                .padding(.horizontal, 20)
                
                // Botón para eliminar el outfit
                Button(role: .destructive) {
                    mostrarConfirmacionEliminar = true
                } label: {
                    Label("Eliminar Outfit", systemImage: "trash")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
                .buttonStyle(.bordered)
                .padding(.horizontal, 20)
                .padding(.top, 12)
            }
            .padding(.bottom, 24)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(outfit.nombre)
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog(
            "¿Eliminar este outfit?",
            isPresented: $mostrarConfirmacionEliminar,
            titleVisibility: .visible
        ) {
            Button("Eliminar", role: .destructive) {
                outfitViewModel.outfitsGuardados.removeAll { $0.id == outfit.id }
                dismiss()
            }
            Button("Cancelar", role: .cancel) {}
        }
    }
    
    @ViewBuilder
    private func piezaOutfitCard(etiqueta: String, prendaId: String, iconoFallback: String) -> some View {
        let prenda = closetViewModel.prendas.first { $0.id == prendaId }
        
        HStack(spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.white)
                    .frame(width: 90, height: 90)
                
                if let urlStr = prenda?.imagenURL, let url = URL(string: urlStr) {
                    AsyncImage(url: url) { phase in
                        if let img = phase.image {
                            img.resizable().scaledToFit().padding(8)
                        } else {
                            Image(systemName: iconoFallback)
                                .font(.system(size: 32))
                                .foregroundStyle(.primary.opacity(0.75))
                        }
                    }
                    .frame(width: 82, height: 82)
                } else {
                    Image(systemName: iconoFallback)
                        .font(.system(size: 32))
                        .foregroundStyle(.primary.opacity(0.75))
                }
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(etiqueta.uppercased())
                    .font(.caption2)
                    .fontWeight(.semibold)
                    .foregroundStyle(.secondary)
                
                Text(prenda?.nombre ?? "Prenda eliminada del clóset")
                    .font(.headline)
                    .foregroundStyle(prenda == nil ? .secondary : .primary)
            }
            
            Spacer()
        }
        .padding(12)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }
}
