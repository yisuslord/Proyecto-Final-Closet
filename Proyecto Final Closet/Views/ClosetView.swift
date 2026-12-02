//
//  ClosetView.swift
//  Proyecto Final Closet
//
//  Created by iOS Lab UPMX on 11/30/26.
//

import SwiftUI

struct ClosetView: View {
    @Bindable var closetViewModel: ClosetViewModel
    let usuarioId: String
    let onCerrarSesion: () -> Void
    
    // Estado local de UI: filtro seleccionado y modal de agregar prenda
    @State private var categoriaFiltro: CategoriaPrenda? = nil
    @State private var mostrarAgregarPrenda: Bool = false
    
    // Configuración de 2 columnas flexibles para la cuadrícula
    private let columnas = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]
    
    // Prendas filtradas según el chip seleccionado
    private var prendasFiltradas: [Prenda] {
        guard let filtro = categoriaFiltro else {
            return closetViewModel.prendas
        }
        return closetViewModel.prendas(por: filtro)
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // BARRA DE FILTROS HORIZONTAL
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        FiltroChipView(
                            titulo: "Todas (\(closetViewModel.prendas.count))",
                            estaSeleccionado: categoriaFiltro == nil
                        ) {
                            withAnimation(.snappy) { categoriaFiltro = nil }
                        }
                        
                        ForEach(CategoriaPrenda.allCases) { categoria in
                            let cantidad = closetViewModel.prendas(por: categoria).count
                            FiltroChipView(
                                titulo: "\(categoria.rawValue) (\(cantidad))",
                                estaSeleccionado: categoriaFiltro == categoria
                            ) {
                                withAnimation(.snappy) { categoriaFiltro = categoria }
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                }
                .background(Color(.systemGroupedBackground))
                
                if closetViewModel.isCargando {
                    ProgressView("Cargando tu clóset...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color(.systemGroupedBackground))
                } else if let error = closetViewModel.errorMessage {
                    ContentUnavailableView {
                        Label("Ocurrió un problema", systemImage: "exclamationmark.triangle.fill")
                    } description: {
                        Text(error)
                    } actions: {
                        Button("Reintentar carga") {
                            closetViewModel.cargarPrendasIniciales()
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color(.systemGroupedBackground))
                } else if prendasFiltradas.isEmpty {
                    // ... (tu ContentUnavailableView existente de clóset vacío)
                } else {
                    // ... (tu ScrollView con LazyVGrid existente)
                }
                // CONTENIDO PRINCIPAL: Estado vacío o Cuadrícula de prendas
                if prendasFiltradas.isEmpty {
                    ContentUnavailableView {
                        Label("Tu clóset está vacío aquí", systemImage: "hanger")
                    } description: {
                        Text("Agrega fotografías de tus prendas para quitarles el fondo y armar tus outfits.")
                    } actions: {
                        Button {
                            mostrarAgregarPrenda = true
                        } label: {
                            Label("Agregar primera prenda", systemImage: "plus")
                                .padding(.horizontal, 8)
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color(.systemGroupedBackground))
                } else {
                    ScrollView {
                        LazyVGrid(columns: columnas, spacing: 16) {
                            ForEach(prendasFiltradas) { prenda in
                                                            NavigationLink {
                                                                PrendaDetalleView(
                                                                    prenda: prenda,
                                                                    closetViewModel: closetViewModel
                                                                )
                                                            } label: {
                                                                ClosetGridItemView(prenda: prenda) {
                                                                    closetViewModel.eliminarPrenda(id: prenda.id)
                                                                }
                                                            }
                                                            .buttonStyle(.plain)
                                                        }
                        }
                        .padding(16)
                    }
                    .background(Color(.systemGroupedBackground))
                }
            }
            .navigationTitle("Mi Clóset")
            .toolbar {
                // Botón de cerrar sesión (esquina superior izquierda)
                ToolbarItem(placement: .topBarLeading) {
                    Button(role: .destructive) {
                        onCerrarSesion()
                    } label: {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                            .foregroundStyle(.secondary)
                    }
                    .accessibilityLabel("Cerrar sesión")
                }
                
                // Botón "+" para abrir AgregarPrendaView (esquina superior derecha)
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        mostrarAgregarPrenda = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title3)
                    }
                }
            }
            .sheet(isPresented: $mostrarAgregarPrenda) {
                AgregarPrendaView(
                    viewModel: closetViewModel,
                    usuarioId: usuarioId
                )
            }
        }
    }
}

// MARK: - Subvistas privadas de apoyo visual

private struct FiltroChipView: View {
    let titulo: String
    let estaSeleccionado: Bool
    let accion: () -> Void
    
    var body: some View {
        Button(action: accion) {
            Text(titulo)
                .font(.subheadline)
                .fontWeight(estaSeleccionado ? .semibold : .regular)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(estaSeleccionado ? Color.accentColor : Color(.secondarySystemGroupedBackground))
                .foregroundStyle(estaSeleccionado ? .white : .primary)
                .clipShape(Capsule())
        }
    }
}

private struct ClosetGridItemView: View {
    let prenda: Prenda
    let onEliminar: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack(alignment: .topTrailing) {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white)
                    .shadow(color: .black.opacity(0.06), radius: 5, x: 0, y: 2)
                
                AsyncImage(url: URL(string: prenda.imagenURL)) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFit()
                            .padding(10)
                    default:
                        Image(systemName: iconoPorCategoria(prenda.categoria))
                            .font(.system(size: 40))
                            .foregroundStyle(.primary.opacity(0.7))
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                
                // Botón discreto de opciones en la esquina de la tarjeta
                Menu {
                    Button(role: .destructive, action: onEliminar) {
                        Label("Eliminar prenda", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle.fill")
                        .font(.title3)
                        .symbolRenderingMode(.hierarchical)
                        .foregroundStyle(.secondary)
                        .padding(8)
                }
            }
            .frame(height: 160)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(prenda.nombre)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .lineLimit(1)
                
                Text(prenda.categoria.rawValue)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 4)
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

// PREVIEW CON DATOS DE PRUEBA
#Preview {
    let mockCloset = ClosetViewModel()
    mockCloset.prendas = [
        Prenda(id: "1", usuarioId: "u1", nombre: "Playera Blanca", categoria: .superior, imagenURL: "", fechaCreacion: Date()),
        Prenda(id: "2", usuarioId: "u1", nombre: "Jeans Azul Recto", categoria: .inferior, imagenURL: "", fechaCreacion: Date()),
        Prenda(id: "3", usuarioId: "u1", nombre: "Tenis Blancos", categoria: .calzado, imagenURL: "", fechaCreacion: Date()),
        Prenda(id: "4", usuarioId: "u1", nombre: "Gorra Negra", categoria: .accesorio, imagenURL: "", fechaCreacion: Date())
    ]
    
    return ClosetView(
        closetViewModel: mockCloset,
        usuarioId: "u1",
        onCerrarSesion: {}
    )
}
