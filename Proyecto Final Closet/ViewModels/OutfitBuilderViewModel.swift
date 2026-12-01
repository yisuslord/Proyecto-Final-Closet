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
    // Lista de outfits guardados por el usuario
    var outfitsGuardados: [Outfit] = []
    
    // IDs de las prendas actualmente visibles/centradas en cada carril horizontal
    var superiorSeleccionadaId: String?
    var inferiorSeleccionadaId: String?
    var calzadoSeleccionadoId: String?
    
    // Estado para guardar el outfit
    var nombreNuevoOutfit: String = ""
    var mostrarAlertaGuardado: Bool = false
    var mensajeFeedback: String?
    
    /// Inicializa los carriles con la primera prenda disponible de cada categoría
    func sincronizarSeleccionInicial(con prendas: [Prenda]) {
        if superiorSeleccionadaId == nil {
            superiorSeleccionadaId = prendas.first(where: { $0.categoria == .superior })?.id
        }
        if inferiorSeleccionadaId == nil {
            inferiorSeleccionadaId = prendas.first(where: { $0.categoria == .inferior })?.id
        }
        if calzadoSeleccionadoId == nil {
            calzadoSeleccionadoId = prendas.first(where: { $0.categoria == .calzado })?.id
        }
    }
    
    /// Elige una prenda al azar en cada carril (botón "Aleatorio")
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
    
    /// Guarda la combinación actual
    func guardarOutfitActual(usuarioId: String) {
        guard let supId = superiorSeleccionadaId,
              let infId = inferiorSeleccionadaId,
              let calId = calzadoSeleccionadoId else {
            mensajeFeedback = "Necesitas tener al menos una prenda superior, una inferior y calzado."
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
        
        // Aquí en producción haríamos el POST a /outfits con NetworkService
        outfitsGuardados.insert(nuevoOutfit, at: 0)
        nombreNuevoOutfit = ""
        mensajeFeedback = "¡'\(nuevoOutfit.nombre)' guardado en tus outfits!"
    }
}
