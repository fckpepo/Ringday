import Foundation
import Observation
import StoreKit

@MainActor
@Observable
public final class EntitlementStore {
    public static let productID = "io.mietto.faltam.unlock"

    public private(set) var isUnlocked = false
    public private(set) var product: Product?
    public private(set) var isBusy = false
    public private(set) var didCheck = false
    public var errorMessage: String?
    public var forceUnlocked = false

    public var hasAccess: Bool { forceUnlocked || isUnlocked }

    public init() {}

    public func start() async {
        if forceUnlocked {
            isUnlocked = true
            didCheck = true
            return
        }
        await loadProduct()
        await refresh()
        await listen()
    }

    public func refresh() async {
        if forceUnlocked {
            isUnlocked = true
            didCheck = true
            return
        }
        var unlocked = false
        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result else { continue }
            if transaction.productID == Self.productID {
                unlocked = true
            }
        }
        isUnlocked = unlocked
        didCheck = true
    }

    public func purchase() async {
        if forceUnlocked {
            isUnlocked = true
            errorMessage = nil
            return
        }
        isBusy = true
        defer { isBusy = false }
        do {
            if product == nil {
                await loadProduct()
            }
            guard let product else {
                errorMessage = L10n.productMissing
                return
            }
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                guard case .verified(let transaction) = verification else {
                    errorMessage = L10n.purchaseUnverified
                    return
                }
                if transaction.productID == Self.productID {
                    isUnlocked = true
                }
                await transaction.finish()
                errorMessage = nil
            case .userCancelled:
                break
            case .pending:
                errorMessage = L10n.purchasePending
            @unknown default:
                break
            }
        } catch {
            errorMessage = L10n.purchaseFailed
        }
    }

    public func restore() async {
        if forceUnlocked {
            isUnlocked = true
            errorMessage = nil
            return
        }
        isBusy = true
        defer { isBusy = false }
        do {
            try await AppStore.sync()
            await refresh()
            errorMessage = isUnlocked ? nil : L10n.restoreEmpty
        } catch {
            errorMessage = L10n.restoreFailed
        }
    }

    private func loadProduct() async {
        do {
            product = try await Product.products(for: [Self.productID]).first
        } catch {
            product = nil
        }
    }

    private func listen() async {
        for await update in Transaction.updates {
            guard case .verified(let transaction) = update else { continue }
            if transaction.productID == Self.productID {
                isUnlocked = true
                errorMessage = nil
            }
            await transaction.finish()
        }
    }
}
