//
//  OutfitBuilderViewModel.swift
//  Proyecto Final Closet
//
//  Created by iOS Lab UPMX on 11/30/26.
//

import SwiftUI
import Observation

@Observable
@MainActor
final class OutfitBuilderViewModel {
    // Persistencia automática en UserDefaults
    var outfitsGuardados: [Outfit] = [] {
        didSet {
            guardarOutfitsEnUserDefaults()
        }
    }
    
    // IDs de las prendas actualmente visibles/centradas en cada carril horizontal
    var superiorSeleccionadaId: String?
    var inferiorSeleccionadaId: String?
    var calzadoSeleccionadoId: String?
    
    // Estado de UI y errores
    var nombreNuevoOutfit: String = ""
    var mostrarAlertaGuardado: Bool = false
    var mensajeFeedback: String?
    var errorMessage: String?
    
    private let userDefaultsKey = "closet_app_outfits_guardados_v1"
    
    init() {
        cargarOutfitsDesdeUserDefaults()
    }
    
    private func cargarOutfitsDesdeUserDefaults() {
        guard let data = UserDefaults.standard.data(forKey: userDefaultsKey) else { return }
        do {
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            self.outfitsGuardados = try decoder.decode([Outfit].self, from: data)
        } catch {
            self.errorMessage = "No se pudieron recuperar tus outfits guardados."
        }
    }
    
    private func guardarOutfitsEnUserDefaults() {
        do {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(outfitsGuardados)
            UserDefaults.standard.set(data, forKey: userDefaultsKey)
        } catch {
            self.errorMessage = "Error al guardar el outfit en el dispositivo."
        }
    }
    
    func sincronizarSeleccionInicial(con prendas: [Prenda]) {
        if superiorSeleccionadaId == nil || !prendas.contains(where: { $0.id == superiorSeleccionadaId }) {
            superiorSeleccionadaId = prendas.first(where: { $0.categoria == .superior })?.id
        }
        if inferiorSeleccionadaId == nil || !prendas.contains(where: { $0.id == inferiorSeleccionadaId }) {
            inferiorSeleccionadaId = prendas.first(where: { $0.categoria == .inferior })?.id
        }
        if calzadoSeleccionadoId == nil || !prendas.contains(where: { $0.id == calzadoSeleccionadoId }) {
            calzadoSeleccionadoId = prendas.first(where: { $0.categoria == .calzado })?.id
        }
    }
    
    func generarOutfitAleatorio(con prendas: [Prenda]) {
        let superiores = prendas.filter { $0.categoria == .superior }
        let inferiores = prendas.filter { $0.categoria == .inferior }
        let calzados = prendas.filter { $0.categoria == .calzado }
        
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            superiorSeleccionadaId = superiores.randomElement()?.id
            inferiorSeleccionadaId = inferiores.randomElement()?.id
            calzadoSeleccionadoId = calzados.randomElement()?.id
        }
    }
    
    func guardarOutfitActual(usuarioId: String) {
        guard let supId = superiorSeleccionadaId,
              let infId = inferiorSeleccionadaId,
              let calId = calzadoSeleccionadoId else {
            errorMessage = "Necesitas tener al menos una prenda superior, una inferior y calzado."
            return
        }
        
        let nombreFinal = nombreNuevoOutfit.trimmingCharacters(in: .whitespaces).isEmpty
            ? "Outfit #\(outfitsGuardados.count + 1)"
            : nombreNuevoOutfit.trimmingCharacters(in: .whitespaces)
        
        let nuevoOutfit = Outfit(
            id: UUID().uuidString,
            usuarioId: usuarioId,
            nombre: nombreFinal,
            prendaSuperiorId: supId,
            prendaInferiorId: infId,
            calzadoId: calId,
            accesorioId: nil,
            fechaCreacion: Date()
        )
        
        outfitsGuardados.insert(nuevoOutfit, at: 0)
        nombreNuevoOutfit = ""
        mensajeFeedback = "¡'\(nuevoOutfit.nombre)' guardado en tus outfits!"
    }
}
