import Foundation
import FirebaseStorage

/// Estados estrictos del ciclo de vida multimedia de un ejercicio del catálogo.
public enum ExerciseMediaState: Equatable, Sendable {
    case idle
    case posterReady(localPosterURL: URL)
    case videoReady(localVideoURL: URL, localPosterURL: URL)
    case failed(fallbackPosterURL: URL?)
}

/// Protocolo que abstrae el gestor de caché de medios multimedia de ejercicios.
public protocol ExerciseMediaCacheManaging: Sendable {
    func resolveMediaState(for item: HomeExerciseCatalogItem) async -> ExerciseMediaState
    func getLocalPosterURL(for item: HomeExerciseCatalogItem) async -> URL?
    func getLocalVideoURL(for item: HomeExerciseCatalogItem) async -> URL?
    func downloadPoster(for item: HomeExerciseCatalogItem) async throws -> URL
    func downloadVideo(for item: HomeExerciseCatalogItem) async throws -> URL
    func prefetchScript(exercises: [HomeExerciseCatalogItem]) async
    func clearCache() async throws
}

/// Actor thread-safe responsable de la descarga, almacenamiento persistente en `Caches/`
/// con control de tamaño LRU y precarga no bloqueante de medios de ejercicios en casa.
public actor ExerciseMediaCacheManager: ExerciseMediaCacheManaging {
    private let storage: Storage
    private let fileManager: FileManager
    private let maxCacheSizeBytes: Int64
    
    private let postersDirectoryURL: URL
    private let videosDirectoryURL: URL
    
    // Tareas de descarga en curso para evitar descargas duplicadas simultáneas
    private var inFlightPosterDownloads: [String: Task<URL, Error>] = [:]
    private var inFlightVideoDownloads: [String: Task<URL, Error>] = [:]
    
    public init(
        storage: Storage = Storage.storage(),
        fileManager: FileManager = .default,
        maxCacheSizeBytes: Int64 = 250 * 1024 * 1024 // 250 MB por defecto
    ) {
        self.storage = storage
        self.fileManager = fileManager
        self.maxCacheSizeBytes = maxCacheSizeBytes
        
        let cachesDirectory = fileManager.urls(for: .cachesDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSTemporaryDirectory())
        
        self.postersDirectoryURL = cachesDirectory.appendingPathComponent("ExercisePosters", isDirectory: true)
        self.videosDirectoryURL = cachesDirectory.appendingPathComponent("ExerciseVideos", isDirectory: true)
        
        createDirectoriesIfNeeded()
    }
    
    // MARK: - Creación de Directorios
    
    nonisolated private func createDirectoriesIfNeeded() {
        do {
            if !fileManager.fileExists(atPath: postersDirectoryURL.path) {
                try fileManager.createDirectory(at: postersDirectoryURL, withIntermediateDirectories: true)
            }
            if !fileManager.fileExists(atPath: videosDirectoryURL.path) {
                try fileManager.createDirectory(at: videosDirectoryURL, withIntermediateDirectories: true)
            }
        } catch {
            #if DEBUG
            print("[ExerciseMediaCacheManager] Error creando directorios de caché: \(error.localizedDescription)")
            #endif
        }
    }
    
    // MARK: - Nombres Deterministas de Archivos
    
    private func localPosterURL(for item: HomeExerciseCatalogItem) -> URL {
        let identifier = item.id ?? item.displayName
        return postersDirectoryURL.appendingPathComponent("\(identifier)_poster.webp")
    }
    
    private func localVideoURL(for item: HomeExerciseCatalogItem) -> URL {
        let identifier = item.id ?? item.displayName
        return videosDirectoryURL.appendingPathComponent("\(identifier)_loop.mp4")
    }
    
    // MARK: - API de Consulta Inmediata (0 llamadas de red si ya existe)
    
    public func getLocalPosterURL(for item: HomeExerciseCatalogItem) async -> URL? {
        let url = localPosterURL(for: item)
        if fileManager.fileExists(atPath: url.path) {
            touchAccessDate(for: url)
            return url
        }
        return nil
    }
    
    public func getLocalVideoURL(for item: HomeExerciseCatalogItem) async -> URL? {
        let url = localVideoURL(for: item)
        if fileManager.fileExists(atPath: url.path) {
            touchAccessDate(for: url)
            return url
        }
        return nil
    }
    
    public func resolveMediaState(for item: HomeExerciseCatalogItem) async -> ExerciseMediaState {
        let posterURL = localPosterURL(for: item)
        let videoURL = localVideoURL(for: item)
        
        let hasPoster = fileManager.fileExists(atPath: posterURL.path)
        let hasVideo = fileManager.fileExists(atPath: videoURL.path)
        
        if hasPoster && hasVideo {
            touchAccessDate(for: posterURL)
            touchAccessDate(for: videoURL)
            return .videoReady(localVideoURL: videoURL, localPosterURL: posterURL)
        }
        
        if hasPoster {
            touchAccessDate(for: posterURL)
            return .posterReady(localPosterURL: posterURL)
        }
        
        return .idle
    }
    
    // MARK: - Descargas Resilientes
    
    public func downloadPoster(for item: HomeExerciseCatalogItem) async throws -> URL {
        let destinationURL = localPosterURL(for: item)
        let key = item.id ?? item.displayName
        
        if fileManager.fileExists(atPath: destinationURL.path) {
            touchAccessDate(for: destinationURL)
            return destinationURL
        }
        
        if let existingTask = inFlightPosterDownloads[key] {
            return try await existingTask.value
        }
        
        let task = Task<URL, Error> {
            defer {
                Task { [weak self] in
                    await self?.removeInFlightPoster(key: key)
                }
            }
            
            let storageRef = storage.reference(withPath: item.posterStoragePath)
            
            // Descarga atómica mediante archivo temporal
            let tempURL = fileManager.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".webp")
            
            do {
                _ = try await storageRef.writeAsync(toFile: tempURL)
                
                if fileManager.fileExists(atPath: destinationURL.path) {
                    do {
                        try fileManager.removeItem(at: destinationURL)
                    } catch {
                        #if DEBUG
                        print("[ExerciseMediaCacheManager] Error limpiando poster previo: \(error)")
                        #endif
                    }
                }
                
                try fileManager.moveItem(at: tempURL, to: destinationURL)
                touchAccessDate(for: destinationURL)
                
                #if DEBUG
                print("[ExerciseMediaCacheManager] Poster guardado en caché: \(destinationURL.lastPathComponent)")
                #endif
                
                return destinationURL
            } catch {
                if fileManager.fileExists(atPath: tempURL.path) {
                    do {
                        try fileManager.removeItem(at: tempURL)
                    } catch {
                        #if DEBUG
                        print("[ExerciseMediaCacheManager] Error limpiando tempURL poster: \(error)")
                        #endif
                    }
                }
                #if DEBUG
                print("[ExerciseMediaCacheManager] Fallo descarga de poster '\(item.posterStoragePath)': \(error.localizedDescription)")
                #endif
                throw error
            }
        }
        
        inFlightPosterDownloads[key] = task
        return try await task.value
    }
    
    public func downloadVideo(for item: HomeExerciseCatalogItem) async throws -> URL {
        let destinationURL = localVideoURL(for: item)
        let key = item.id ?? item.displayName
        
        if fileManager.fileExists(atPath: destinationURL.path) {
            touchAccessDate(for: destinationURL)
            return destinationURL
        }
        
        if let existingTask = inFlightVideoDownloads[key] {
            return try await existingTask.value
        }
        
        let task = Task<URL, Error> {
            defer {
                Task { [weak self] in
                    await self?.removeInFlightVideo(key: key)
                }
            }
            
            let storageRef = storage.reference(withPath: item.videoStoragePath)
            
            // Descarga atómica en archivo temporal para no dejar archivos corruptos si se interrumpe
            let tempURL = fileManager.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".mp4")
            
            do {
                _ = try await storageRef.writeAsync(toFile: tempURL)
                
                if fileManager.fileExists(atPath: destinationURL.path) {
                    do {
                        try fileManager.removeItem(at: destinationURL)
                    } catch {
                        #if DEBUG
                        print("[ExerciseMediaCacheManager] Error limpiando video previo: \(error)")
                        #endif
                    }
                }
                
                try fileManager.moveItem(at: tempURL, to: destinationURL)
                touchAccessDate(for: destinationURL)
                
                #if DEBUG
                print("[ExerciseMediaCacheManager] Vídeo guardado en caché: \(destinationURL.lastPathComponent)")
                #endif
                
                // Aplicar poda LRU si se supera la cuota máxima
                await enforceCacheLimit()
                
                return destinationURL
            } catch {
                if fileManager.fileExists(atPath: tempURL.path) {
                    do {
                        try fileManager.removeItem(at: tempURL)
                    } catch {
                        #if DEBUG
                        print("[ExerciseMediaCacheManager] Error limpiando tempURL video: \(error)")
                        #endif
                    }
                }
                #if DEBUG
                print("[ExerciseMediaCacheManager] Fallo descarga de vídeo '\(item.videoStoragePath)': \(error.localizedDescription)")
                #endif
                throw error
            }
        }
        
        inFlightVideoDownloads[key] = task
        return try await task.value
    }
    
    private func removeInFlightPoster(key: String) {
        inFlightPosterDownloads.removeValue(forKey: key)
    }
    
    private func removeInFlightVideo(key: String) {
        inFlightVideoDownloads.removeValue(forKey: key)
    }
    
    // MARK: - Precarga Secuencial del Guion de Entrenamiento
    
    /// Precarga estructurada en 3 fases:
    /// 1. Prioridad Inmediata: Todos los posters .webp (ligeros) del guion.
    /// 2. Prioridad Alta: Vídeos .mp4 de los ejercicios 1 y 2.
    /// 3. Segundo Plano: Secuencialmente los vídeos del resto de ejercicios (3 en adelante).
    public func prefetchScript(exercises: [HomeExerciseCatalogItem]) async {
        guard !exercises.isEmpty else { return }
        
        #if DEBUG
        print("[ExerciseMediaCacheManager] Iniciando precarga secuencial para \(exercises.count) ejercicios...")
        #endif
        
        // Fase 1: Descargar posters en paralelo ligero (son archivos de pocos KB)
        await withTaskGroup(of: Void.self) { group in
            for item in exercises {
                group.addTask { [weak self] in
                    guard let self = self else { return }
                    do {
                        _ = try await self.downloadPoster(for: item)
                    } catch {
                        #if DEBUG
                        print("[ExerciseMediaCacheManager] Aviso: poster precarga no disponible para \(item.displayName)")
                        #endif
                    }
                }
            }
        }
        
        // Fase 2: Ejercicios prioritarios (1 y 2) en primer término
        let priorityItems = exercises.prefix(2)
        for item in priorityItems {
            do {
                _ = try await downloadVideo(for: item)
            } catch {
                #if DEBUG
                print("[ExerciseMediaCacheManager] Aviso: vídeo prioritario no disponible para \(item.displayName)")
                #endif
            }
        }
        
        // Fase 3: Resto de ejercicios en segundo plano secuencial para no saturar ancho de banda
        let remainingItems = exercises.dropFirst(2)
        if !remainingItems.isEmpty {
            Task(priority: .background) { [weak self, remainingItems] in
                guard let self = self else { return }
                for item in remainingItems {
                    do {
                        _ = try await self.downloadVideo(for: item)
                    } catch {
                        #if DEBUG
                        print("[ExerciseMediaCacheManager] Aviso en background: vídeo no disponible para \(item.displayName)")
                        #endif
                    }
                }
            }
        }
    }
    
    // MARK: - Política LRU y Control de Cuota
    
    private func touchAccessDate(for url: URL) {
        do {
            let attributes = [FileAttributeKey.modificationDate: Date()]
            try fileManager.setAttributes(attributes, ofItemAtPath: url.path)
        } catch {
            #if DEBUG
            print("[ExerciseMediaCacheManager] No se pudo actualizar fecha de acceso para \(url.lastPathComponent): \(error)")
            #endif
        }
    }
    
    private func enforceCacheLimit() async {
        do {
            let resourceKeys: [URLResourceKey] = [.fileSizeKey, .contentModificationDateKey]
            let fileURLs = try fileManager.contentsOfDirectory(
                at: videosDirectoryURL,
                includingPropertiesForKeys: resourceKeys,
                options: .skipsHiddenFiles
            )
            
            var totalSize: Int64 = 0
            var filesWithMeta: [(url: URL, size: Int64, date: Date)] = []
            
            for fileURL in fileURLs {
                let values = try fileURL.resourceValues(forKeys: Set(resourceKeys))
                let size = Int64(values.fileSize ?? 0)
                let date = values.contentModificationDate ?? Date.distantPast
                totalSize += size
                filesWithMeta.append((url: fileURL, size: size, date: date))
            }
            
            if totalSize > maxCacheSizeBytes {
                #if DEBUG
                print("[ExerciseMediaCacheManager] Límite de caché superado (\(totalSize / 1024 / 1024) MB > \(maxCacheSizeBytes / 1024 / 1024) MB). Aplicando LRU...")
                #endif
                
                // Ordenar por fecha de modificación más antigua
                filesWithMeta.sort { $0.date < $1.date }
                
                let targetSize = Int64(Double(maxCacheSizeBytes) * 0.75) // Reducir al 75%
                var currentSize = totalSize
                
                for file in filesWithMeta {
                    if currentSize <= targetSize {
                        break
                    }
                    do {
                        try fileManager.removeItem(at: file.url)
                        currentSize -= file.size
                        #if DEBUG
                        print("[ExerciseMediaCacheManager] Purgado por LRU: \(file.url.lastPathComponent)")
                        #endif
                    } catch {
                        #if DEBUG
                        print("[ExerciseMediaCacheManager] Error eliminando archivo LRU: \(error)")
                        #endif
                    }
                }
            }
        } catch {
            #if DEBUG
            print("[ExerciseMediaCacheManager] Error aplicando política de cuota LRU: \(error)")
            #endif
        }
    }
    
    public func clearCache() async throws {
        if fileManager.fileExists(atPath: postersDirectoryURL.path) {
            try fileManager.removeItem(at: postersDirectoryURL)
        }
        if fileManager.fileExists(atPath: videosDirectoryURL.path) {
            try fileManager.removeItem(at: videosDirectoryURL)
        }
        createDirectoriesIfNeeded()
    }
}

