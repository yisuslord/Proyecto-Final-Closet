//
//  PrendaCardView.swift
//  Proyecto Final Closet
//
//  Created by iOS Lab UPMX on 11/30/26.
//

import SwiftUI

struct PrendaCardView: View {
    let prenda: Prenda
    
    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color.white)
                    .shadow(color: .black.opacity(0.08), radius: 6, x: 0, y: 3)
                
                // Carga asíncrona compatible con URLs remotas y locales
                AsyncImage(url: URL(string: prenda.imagenURL)) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFit()
                            .padding(12)
                    default:
                        // Respaldo visual elegante para datos de prueba o mientras descarga
                        VStack(spacing: 6) {
                            Image(systemName: iconoPorCategoria(prenda.categoria))
                                .font(.system(size: 44))
                                .foregroundStyle(.primary.opacity(0.75))
                            Text(prenda.nombre)
                                .font(.caption)
                                .fontWeight(.medium)
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 8)
                        }
                    }
                }
            }
            .frame(width: 210, height: 155)
        }
    }
    
    private func iconoPorCategoria(_ categoria: CategoriaPrenda) -> String {
        switch categoria {
        case .superior: return "tshirt.fill"
        case .inferior: return "figure.walk"
        case .calzado: return "shoe.fill"
        case .accesorio: return "eyeglasses"
        }
    }
}
