import Foundation

public enum PhotoStore {
    public static func save(_ data: Data, id: UUID, fileManager: FileManager = .default) throws -> String {
        let folder = AppGroup.containerURL(fileManager: fileManager).appendingPathComponent("Photos", isDirectory: true)
        try fileManager.createDirectory(at: folder, withIntermediateDirectories: true)
        let relative = "Photos/\(id.uuidString).jpg"
        let url = AppGroup.containerURL(fileManager: fileManager).appendingPathComponent(relative)
        try data.write(to: url, options: .atomic)
        return relative
    }

    public static func remove(relativePath: String?, fileManager: FileManager = .default) {
        guard let relativePath, !relativePath.isEmpty else { return }
        let url = AppGroup.containerURL(fileManager: fileManager).appendingPathComponent(relativePath)
        try? fileManager.removeItem(at: url)
    }

    public static func data(relativePath: String?, fileManager: FileManager = .default) -> Data? {
        guard let relativePath, !relativePath.isEmpty else { return nil }
        let url = AppGroup.containerURL(fileManager: fileManager).appendingPathComponent(relativePath)
        return try? Data(contentsOf: url)
    }
}
