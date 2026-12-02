//
//  ClosetViewModel.swift
//  MyApp
//
//  Created by iOS Lab UPMX on 11/24/26.
//

import SwiftUI
import Observation

@Observable
@MainActor
final class ClosetViewModel {
    // Persistencia automática en UserDefaults cada vez que cambia el arreglo
    var prendas: [Prenda] = [] {
        didSet {
            guardarEnUserDefaults()
        }
    }
    
    // Estados de carga y error (Requisito 7)
    var isCargando: Bool = false
    var errorMessage: String?
    
    private let userDefaultsKey = "closet_app_prendas_guardadas_v1"
    
    init() {
        cargarPrendasIniciales()
    }
    
    /// Filtra prendas por categoría para el clóset y los carriles de outfits
    func prendas(por categoria: CategoriaPrenda) -> [Prenda] {
        prendas.filter { $0.categoria == categoria }
    }
    
    /// Carga primero desde UserDefaults; si no hay datos previos, lee catalogo_inicial.json
    func cargarPrendasIniciales() {
        isCargando = true
        errorMessage = nil
        
        // 1. Intentar recuperar datos persistidos en UserDefaults
        if let dataGuardada = UserDefaults.standard.data(forKey: userDefaultsKey) {
            do {
                let decoder = JSONDecoder()
                decoder.dateDecodingStrategy = .iso8601
                self.prendas = try decoder.decode([Prenda].self, from: dataGuardada)
                isCargando = false
                return
            } catch {
                self.errorMessage = "No se pudieron leer tus prendas guardadas: \(error.localizedDescription)"
            }
        }
        
        // 2. Si es la primera vez que abre la app, cargar desde catalogo_inicial.json
        cargarDesdeJSONLocal()
        isCargando = false
    }
    
    /// Decodifica el archivo catalogo_inicial.json incluido en el Bundle de la app
    func cargarDesdeJSONLocal() {
        guard let url = Bundle.main.url(forResource: "catalogo_inicial", withExtension: "json") else {
            self.errorMessage = "No se encontró el archivo catalogo_inicial.json en el proyecto."
            return
        }
        
        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            let prendasDecodificadas = try decoder.decode([Prenda].self, from: data)
            self.prendas = prendasDecodificadas
            self.errorMessage = nil
        } catch {
            self.errorMessage = "Error al decodificar el catálogo JSON: \(error.localizedDescription)"
        }
    }
    
    /// Guarda el estado actual de prendas en UserDefaults
    private func guardarEnUserDefaults() {
        do {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(prendas)
            UserDefaults.standard.set(data, forKey: userDefaultsKey)
        } catch {
            self.errorMessage = "Error al guardar cambios localmente: \(error.localizedDescription)"
        }
    }
    
    /// Agrega una nueva prenda (llamado desde AgregarPrendaView)
    func agregarPrenda(usuarioId: String, nombre: String, categoria: CategoriaPrenda, imagen: UIImage) {
        let rutaLocal = guardarImagenEnDocumentos(imagen: imagen) ?? ""
        
        let nuevaPrenda = Prenda(
            id: UUID().uuidString,
            usuarioId: usuarioId,
            nombre: nombre.trimmingCharacters(in: .whitespacesAndNewlines),
            categoria: categoria,
            imagenURL: rutaLocal,
            fechaCreacion: Date()
        )
        
        withAnimation {
            prendas.insert(nuevaPrenda, at: 0)
        }
    }
    
    /// Actualiza una prenda existente (llamado desde PrendaDetalleView)
    func actualizarPrenda(id: String, nuevoNombre: String, nuevaCategoria: CategoriaPrenda) {
        guard let index = prendas.firstIndex(where: { $0.id == id }) else { return }
        let nombreLimpio = nuevoNombre.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !nombreLimpio.isEmpty else { return }
        
        let actual = prendas[index]
        prendas[index] = Prenda(
            id: actual.id,
            usuarioId: actual.usuarioId,
            nombre: nombreLimpio,
            categoria: nuevaCategoria,
            imagenURL: actual.imagenURL,
            fechaCreacion: actual.fechaCreacion
        )
    }
    
    /// Elimina una prenda del clóset
    func eliminarPrenda(id: String) {
        withAnimation {
            prendas.removeAll { $0.id == id }
        }
    }
    
    /// Guarda el PNG recortado sin fondo en la carpeta Documents del iPhone y devuelve su file:// URL
    private func guardarImagenEnDocumentos(imagen: UIImage) -> String? {
        guard let data = imagen.pngData(),
              let directorio = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            return nil
        }
        let archivoURL = directorio.appendingPathComponent("\(UUID().uuidString).png")
        do {
            try data.write(to: archivoURL)
            return archivoURL.absoluteString
        } catch {
            return nil
        }
    }
}
