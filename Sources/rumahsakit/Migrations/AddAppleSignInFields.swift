import Fluent

struct AddAppleSignInFields: AsyncMigration {
    func prepare(on database: any Database) async throws {
        try await database.schema(User.schema)
            .field("apple_user_id", .string)
            .field("has_password", .bool)
            .unique(on: "apple_user_id")
            .update()
    }

    func revert(on database: any Database) async throws {
        try await database.schema(User.schema)
            .deleteUnique(on: "apple_user_id")
            .update()
        try await database.schema(User.schema)
            .deleteField("apple_user_id")
            .deleteField("has_password")
            .update()
    }
}
