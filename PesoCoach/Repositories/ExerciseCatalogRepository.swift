import Foundation
import FirebaseFirestore

/// Protocolo que define el acceso al catálogo canónico de ejercicios en casa.
public protocol ExerciseCatalogRepositoryProtocol: Sendable {
    /// Obtiene la lista completa de ejercicios del catálogo (desde Firestore con fallback local o desde caché).
    func fetchCatalog() async throws -> [HomeExerciseCatalogItem]
    
    /// Busca un ejercicio por su identificador inmutable en snake_case.
    func getExercise(id: String) async -> HomeExerciseCatalogItem?
    
    /// Filtra ejercicios por categoría funcional.
    func getExercises(category: ExerciseCategory) async -> [HomeExerciseCatalogItem]
    
    /// Fuerza la recarga del catálogo ignorando la caché en memoria.
    func refreshCatalog() async throws -> [HomeExerciseCatalogItem]
}

/// Repositorio thread-safe que gestiona la sincronización del catálogo desde Cloud Firestore
/// con resiliencia offline inmediata mediante fallback al JSON semilla en `Bundle.main`.
public actor ExerciseCatalogRepository: ExerciseCatalogRepositoryProtocol {
    private let db: Firestore
    private let bundle: Bundle
    private let seedFilename: String
    
    private var memoryCache: [String: HomeExerciseCatalogItem] = [:]
    private var isLoaded: Bool = false
    
    public init(
        db: Firestore = Firestore.firestore(),
        bundle: Bundle = Bundle.main,
        seedFilename: String = "home_exercise_catalog_seed"
    ) {
        self.db = db
        self.bundle = bundle
        self.seedFilename = seedFilename
    }
    
    // MARK: - API Pública
    
    public func fetchCatalog() async throws -> [HomeExerciseCatalogItem] {
        if isLoaded && !memoryCache.isEmpty {
            return Array(memoryCache.values)
        }
        return try await loadCatalogInternal()
    }
    
    public func refreshCatalog() async throws -> [HomeExerciseCatalogItem] {
        return try await loadCatalogInternal()
    }
    
    public func getExercise(id: String) async -> HomeExerciseCatalogItem? {
        if let cached = memoryCache[id] {
            return cached
        }
        
        do {
            _ = try await fetchCatalog()
            return memoryCache[id]
        } catch {
            #if DEBUG
            print("[ExerciseCatalogRepository] Fallo al buscar ejercicio '\(id)': \(error.localizedDescription)")
            #endif
            return nil
        }
    }
    
    public func getExercises(category: ExerciseCategory) async -> [HomeExerciseCatalogItem] {
        do {
            let all = try await fetchCatalog()
            return all.filter { $0.category == category }
        } catch {
            #if DEBUG
            print("[ExerciseCatalogRepository] Fallo al filtrar categoría '\(category.rawValue)': \(error.localizedDescription)")
            #endif
            return []
        }
    }
    
    // MARK: - Carga Interna con Fallback Resiliente
    
    private func loadCatalogInternal() async throws -> [HomeExerciseCatalogItem] {
        do {
            let snapshot = try await db.collection("exercise_catalog").getDocuments()
            let remoteItems: [HomeExerciseCatalogItem] = snapshot.documents.compactMap { document in
                do {
                    var item = try document.data(as: HomeExerciseCatalogItem.self)
                    if item.id == nil {
                        item.id = document.documentID
                    }
                    return item
                } catch {
                    #if DEBUG
                    print("[ExerciseCatalogRepository] Error decodificando doc '\(document.documentID)': \(error.localizedDescription)")
                    #endif
                    return nil
                }
            }
            
            if !remoteItems.isEmpty {
                updateCache(with: remoteItems)
                #if DEBUG
                print("[ExerciseCatalogRepository] Sincronizados \(remoteItems.count) ejercicios desde Cloud Firestore.")
                #endif
                return remoteItems
            } else {
                #if DEBUG
                print("[ExerciseCatalogRepository] Colección 'exercise_catalog' vacía en Firestore. Activando fallback a semilla local...")
                #endif
                return try loadLocalSeed()
            }
        } catch {
            #if DEBUG
            print("[ExerciseCatalogRepository] Error al conectar con Firestore (\(error.localizedDescription)). Activando fallback offline a semilla local...")
            #endif
            return try loadLocalSeed()
        }
    }
    
    private func loadLocalSeed() throws -> [HomeExerciseCatalogItem] {
        guard let url = resolveSeedURL() else {
            throw AppError.planGenerationFailed("No se encontró el archivo de semilla '\(seedFilename).json' en el bundle de la aplicación.")
        }
        
        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            let seedItems = try decoder.decode([HomeExerciseCatalogItem].self, from: data)
            updateCache(with: seedItems)
            #if DEBUG
            print("[ExerciseCatalogRepository] Cargados \(seedItems.count) ejercicios desde semilla local ('\(url.lastPathComponent)').")
            #endif
            return seedItems
        } catch {
            #if DEBUG
            print("[ExerciseCatalogRepository] Error decodificando semilla local: \(error)")
            #endif
            throw AppError.planGenerationFailed("Error al decodificar la semilla local de ejercicios: \(error.localizedDescription)")
        }
    }
    
    private func resolveSeedURL() -> URL? {
        // 1. Buscar en el bundle principal o provisto
        if let url = bundle.url(forResource: seedFilename, withExtension: "json") {
            return url
        }
        
        // 2. Buscar en subcarpeta Resources si el bundle tiene estructura anidada
        if let url = bundle.url(forResource: seedFilename, withExtension: "json", subdirectory: "Resources") {
            return url
        }
        
        // 3. Fallback defensivo para entorno de desarrollo / tests
        let fileManager = FileManager.default
        let currentDir = fileManager.currentDirectoryPath
        let possiblePaths = [
            "\(currentDir)/PesoCoach/Resources/\(seedFilename).json",
            "\(currentDir)/Resources/\(seedFilename).json"
        ]
        
        for path in possiblePaths {
            if fileManager.fileExists(atPath: path) {
                return URL(fileURLWithPath: path)
            }
        }
        
        return nil
    }
    
    private func updateCache(with items: [HomeExerciseCatalogItem]) {
        var newCache: [String: HomeExerciseCatalogItem] = [:]
        for item in items {
            let key = item.id ?? item.displayName
            newCache[key] = item
        }
        self.memoryCache = newCache
        self.isLoaded = true
    }
}

