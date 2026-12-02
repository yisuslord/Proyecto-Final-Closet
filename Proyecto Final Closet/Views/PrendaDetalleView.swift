//
//  PrendaDetalleView.swift
//  Proyecto Final Closet
//
//  Created by iOS Lab UPMX on 12/2/26.
//

import SwiftUI

struct PrendaDetalleView: View {
    let prenda: Prenda
    @Bindable var closetViewModel: ClosetViewModel
    
    @Environment(\.dismiss) private var dismiss
    @State private var nombreEditado: String = ""
    @State private var categoriaEditada: CategoriaPrenda = .superior
    @State private var mostrarConfirmacionEliminar: Bool = false
    @State private var mostrarAlertaGuardado: Bool = false
    
    var body: some View {
        Form {
            // Vista previa ampliada de la prenda
            Section {
                ZStack {
                    RoundedRectangle(cornerRadius: 18)
                        .fill(Color.white)
                    
                    AsyncImage(url: URL(string: prenda.imagenURL)) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFit()
                                .padding(16)
                        default:
                            Image(systemName: iconoPorCategoria(categoriaEditada))
                                .font(.system(size: 72))
                                .foregroundStyle(.primary.opacity(0.75))
                        }
                    }
                }
                .frame(height: 240)
                .frame(maxWidth: .infinity)
                .listRowInsets(EdgeInsets(top: 12, leading: 12, bottom: 12, trailing: 12))
            }
            
            // Edición de datos
            Section("Detalles de la prenda") {
                TextField("Nombre de la prenda", text: $nombreEditado)
                
                Picker("Categoría", selection: $categoriaEditada) {
                    ForEach(CategoriaPrenda.allCases) { categoria in
                        Text(categoria.rawValue).tag(categoria)
                    }
                }
                
                LabeledContent("Agregada el") {
                    Text(prenda.fechaCreacion, style: .date)
                        .foregroundStyle(.secondary)
                }
            }
            
            // Acciones
            Section {
                Button {
                    closetViewModel.actualizarPrenda(
                        id: prenda.id,
                        nuevoNombre: nombreEditado,
                        nuevaCategoria: categoriaEditada
                    )
                    mostrarAlertaGuardado = true
                } label: {
                    Label("Guardar cambios", systemImage: "checkmark.circle.fill")
                        .frame(maxWidth: .infinity)
                }
                .disabled(nombreEditado.trimmingCharacters(in: .whitespaces).isEmpty)
                
                Button(role: .destructive) {
                    mostrarConfirmacionEliminar = true
                } label: {
                    Label("Eliminar del clóset", systemImage: "trash")
                        .frame(maxWidth: .infinity)
                }
            }
        }
        .navigationTitle(prenda.nombre)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            nombreEditado = prenda.nombre
            categoriaEditada = prenda.categoria
        }
        .alert("Cambios guardados", isPresented: $mostrarAlertaGuardado) {
            Button("OK") { dismiss() }
        } message: {
            Text("La información de tu prenda se actualizó correctamente.")
        }
        .confirmationDialog(
            "¿Seguro que deseas eliminar esta prenda?",
            isPresented: $mostrarConfirmacionEliminar,
            titleVisibility: .visible
        ) {
            Button("Eliminar prenda", role: .destructive) {
                closetViewModel.eliminarPrenda(id: prenda.id)
                dismiss()
            }
            Button("Cancelar", role: .cancel) {}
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
