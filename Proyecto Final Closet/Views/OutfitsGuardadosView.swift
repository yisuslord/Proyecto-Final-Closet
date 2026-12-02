//
//  OutfitsGuardadosView.swift
//  Proyecto Final Closet
//
//  Created by iOS Lab UPMX on 11/30/26.
//

import SwiftUI

struct OutfitsGuardadosView: View {
    @Bindable var outfitViewModel: OutfitBuilderViewModel
    @Bindable var closetViewModel: ClosetViewModel
    
    var body: some View {
        NavigationStack {
            Group {
                if outfitViewModel.outfitsGuardados.isEmpty {
                    ContentUnavailableView(
                        "Aún no tienes outfits",
                        systemImage: "heart.slash",
                        description: Text("Ve a la pestaña 'Armar Outfit', desliza tus prendas y guarda tus combinaciones favoritas.")
                    )
                } else {
                    List {
                        ForEach(outfitViewModel.outfitsGuardados) { outfit in
                            NavigationLink {
                                OutfitDetalleView(
                                    outfit: outfit,
                                    closetViewModel: closetViewModel,
                                    outfitViewModel: outfitViewModel
                                )
                            } label: {
                                VStack(alignment: .leading, spacing: 10) {
                                    HStack {
                                        Text(outfit.nombre)
                                            .font(.headline)
                                        Spacer()
                                        Text(outfit.fechaCreacion, style: .date)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    
                                    HStack(spacing: 12) {
                                        miniaturaPrenda(id: outfit.prendaSuperiorId, fallback: "tshirt.fill")
                                        miniaturaPrenda(id: outfit.prendaInferiorId, fallback: "figure.walk")
                                        miniaturaPrenda(id: outfit.calzadoId, fallback: "shoe.fill")
                                    }
                                }
                                .padding(.vertical, 6)
                            }
                        }
                        .onDelete { indexSet in
                            outfitViewModel.outfitsGuardados.remove(atOffsets: indexSet)
                        }
                    }

                }
            }
            .navigationTitle("Mis Outfits")
        }
    }
    
    @ViewBuilder
    private func miniaturaPrenda(id: String, fallback: String) -> some View {
        let prenda = closetViewModel.prendas.first { $0.id == id }
        
        VStack(spacing: 4) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color(.secondarySystemGroupedBackground))
                    .frame(width: 72, height: 72)
                
                if let urlStr = prenda?.imagenURL, let url = URL(string: urlStr) {
                    AsyncImage(url: url) { phase in
                        if let img = phase.image {
                            img.resizable().scaledToFit().padding(6)
                        } else {
                            Image(systemName: fallback)
                                .font(.title2)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .frame(width: 64, height: 64)
                } else {
                    Image(systemName: fallback)
                        .font(.title2)
                        .foregroundStyle(.secondary)
                }
            }
            
            Text(prenda?.nombre ?? "Prenda")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .frame(width: 72)
        }
    }
}
