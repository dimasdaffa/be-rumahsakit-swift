import Vapor
import Fluent
import FluentMySQLDriver 
import JWT

public func configure(_ app: Application) async throws {
    // 1. CORS
    let corsConfiguration = CORSMiddleware.Configuration(
        allowedOrigin: .all,
        allowedMethods: [.GET, .POST, .PUT, .OPTIONS, .DELETE, .PATCH],
        allowedHeaders: [.accept, .authorization, .contentType, .origin, .xRequestedWith]
    )
    app.middleware.use(CORSMiddleware(configuration: corsConfiguration), at: .beginning)
    
    // 2. JWT
    let jwtSecret = Environment.get("JWT_SECRET") ?? "default-secret-change-in-production"
    app.jwt.signers.use(.hs256(key: jwtSecret))
    app.jwt.apple.applicationIdentifier = Environment.get("APPLE_APP_ID") ?? "com.dimasdaffa.Hospitaly"

    // 3. INCREASE MAX BODY SIZE (for file uploads)
    app.routes.defaultMaxBodySize = "5mb"

    // 4. DATABASE
    let hostname = Environment.get("DATABASE_HOST") ?? "127.0.0.1"
    let port = Environment.get("DATABASE_PORT").flatMap(Int.init) ?? 3306
    let username = Environment.get("DATABASE_USERNAME") ?? "root"
    let password = Environment.get("DATABASE_PASSWORD") ?? "root"
    let database = Environment.get("DATABASE_NAME") ?? "rumahsakit"
    
    app.databases.use(.mysql(
        hostname: hostname,
        port: port,
        username: username,
        password: password,
        database: database
    ), as: .mysql)

    // 5. REGISTER MIGRATIONS 
    app.migrations.add(CreateUser())          // 1. Create Users first
    app.migrations.add(CreateDoctor())        // 2. Doctors link to Users
    app.migrations.add(CreateSchedule())      // 3. Schedules link to Doctors
    app.migrations.add(CreateAppointment())   // 4. Appointments link to both
    app.migrations.add(CreateMedicalRecord()) // 5. Records link to Appointment
    app.migrations.add(CreateClinicalNote())
    app.migrations.add(CreateHealthUpdate())
    app.migrations.add(CreateMessage())
    app.migrations.add(CreateSystemAlert())
    app.migrations.add(AddUserPatientFields())
    app.migrations.add(AddDoctorPatientFields())
    app.migrations.add(AddAppointmentPatientFields())
    app.migrations.add(CreateDoctorFavorites())
    app.migrations.add(CreatePatientNotifications())
    app.migrations.add(AddMedicalRecordPatientFields())
    app.migrations.add(AddHealthMeasurementTime())
    app.migrations.add(CreatePatientDocuments())
    app.migrations.add(CreateLabResults())
    app.migrations.add(CreateMedicationIntakes())
    app.migrations.add(AddAppleSignInFields())
    app.migrations.add(SeedAdminUser())

    // 6. FILE MIDDLEWARE (Serve files from /Public folder)
    // Ensure you create a folder named "Public" in your project root!
    let fileMiddleware = FileMiddleware(publicDirectory: app.directory.publicDirectory)
    app.middleware.use(fileMiddleware)

    try routes(app)
}