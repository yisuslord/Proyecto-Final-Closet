//
//  AgregarPrenda.swift
//  MyApp
//
//  Created by iOS Lab UPMX on 11/24/26.
//

import SwiftUI
import PhotosUI

struct AgregarPrendaView: View {
    @Bindable var viewModel: ClosetViewModel
    let usuarioId: String
    
    @Environment(\.dismiss) private var dismiss
    
    // Estado del formulario
    @State private var nombre: String = ""
    @State private var categoriaSeleccionada: CategoriaPrenda = .superior
    @State private var itemSeleccionado: PhotosPickerItem?
    @State private var imagenOriginal: UIImage?
    @State private var imagenRecortada: UIImage?
    @State private var isProcessing: Bool = false
    @State private var errorLocal: String?
    
    var body: some View {
        NavigationStack {
            Form {
                seccionVistaPrevia
                seccionOrigenFoto
                seccionDetalles
                seccionGuardar
            }
            .navigationTitle("Nueva Prenda")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
            }
            .onChange(of: itemSeleccionado) { _, nuevoItem in
                Task { await cargarYRecortarFoto(item: nuevoItem) }
            }
            .alert("Error", isPresented: Binding(
                get: { errorLocal != nil },
                set: { if !$0 { errorLocal = nil } }
            )) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(errorLocal ?? "")
            }
        }
    }
    
    // MARK: - Subvistas separadas para compilación instantánea
    
    private var seccionVistaPrevia: some View {
        Section {
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white)
                
                if isProcessing {
                    VStack(spacing: 10) {
                        ProgressView()
                        Text("Recortando fondo con IA...")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                } else if let img = imagenRecortada ?? imagenOriginal {
                    Image(uiImage: img)
                        .resizable()
                        .scaledToFit()
                        .padding(12)
                } else {
                    VStack(spacing: 8) {
                        Image(systemName: "photo.badge.plus")
                            .font(.system(size: 40))
                            .foregroundStyle(.secondary)
                        Text("Selecciona una foto de tu prenda")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .frame(height: 220)
            .frame(maxWidth: .infinity)
            .listRowInsets(EdgeInsets(top: 12, leading: 12, bottom: 12, trailing: 12))
        }
    }
    
    private var seccionOrigenFoto: some View {
        Section("Fotografía") {
            PhotosPicker(
                selection: $itemSeleccionado,
                matching: .images,
                photoLibrary: .shared()
            ) {
                Label("Elegir de la Galería", systemImage: "photo.on.rectangle")
            }
        }
    }
    
    private var seccionDetalles: some View {
        Section("Información de la prenda") {
            TextField("Ej. Playera Negra Oversize", text: $nombre)
            
            Picker("Categoría", selection: $categoriaSeleccionada) {
                ForEach(CategoriaPrenda.allCases) { categoria in
                    Text(categoria.rawValue).tag(categoria)
                }
            }
        }
    }
    
    private var seccionGuardar: some View {
        Section {
            Button {
                guardarPrenda()
            } label: {
                Label("Guardar en mi Clóset", systemImage: "checkmark.circle.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
            }
            .disabled(isProcessing || (imagenRecortada ?? imagenOriginal) == nil || nombre.trimmingCharacters(in: .whitespaces).isEmpty)
        }
    }
    
    // MARK: - Lógica de apoyo
    
    private func cargarYRecortarFoto(item: PhotosPickerItem?) async {
        guard let item else { return }
        isProcessing = true
        errorLocal = nil
        
        do {
            guard let data = try await item.loadTransferable(type: Data.self),
                  let uiImage = UIImage(data: data) else {
                errorLocal = "No se pudo leer la imagen seleccionada."
                isProcessing = false
                return
            }
            
            self.imagenOriginal = uiImage
            // Intentamos quitar el fondo con tu servicio Vision; si falla en Simulador, conservamos la original
            let sinFondo = try? await BackgroundRemoverService.shared.aislarPrendaSobreFondoBlanco(imagenOriginal: uiImage);
            self.imagenRecortada = sinFondo ?? uiImage
        } catch {
            errorLocal = "Error al cargar la imagen: \(error.localizedDescription)"
        }
        
        isProcessing = false
    }
    
    private func guardarPrenda() {
        guard let imagenFinal = imagenRecortada ?? imagenOriginal else { return }
        
        viewModel.agregarPrenda(
            usuarioId: usuarioId,
            nombre: nombre,
            categoria: categoriaSeleccionada,
            imagen: imagenFinal
        )
        dismiss()
    }
}
