#!/bin/bash

echo "====================================="
echo " Ingesta de datos a MongoDB"
echo "====================================="

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${YELLOW}🔍 Verificando MongoDB...${NC}"
if ! docker ps | grep -q mongodb; then
    echo -e "${RED}❌ MongoDB no está corriendo${NC}"
    exit 1
fi

docker exec -i mongodb mongo -u admin -p admin123 --authenticationDatabase admin << 'EOF'

use web_logs;

db.access_logs.drop();
db.security_events.drop();

print(" Creando colecciones...");
db.createCollection("access_logs");
db.createCollection("security_events");

print("\n Insertando access_logs...");
var accessLogs = [
    {timestamp: "2024-01-15T10:30:00Z", user_id: "user123", ip: "192.168.1.1", method: "GET", endpoint: "/api/home", status: 200, response_time_ms: 45, browser: "Chrome"},
    {timestamp: "2024-01-15T10:31:00Z", user_id: "user456", ip: "192.168.1.2", method: "POST", endpoint: "/api/login", status: 201, response_time_ms: 120, browser: "Firefox"},
    {timestamp: "2024-01-15T10:32:00Z", user_id: "user123", ip: "192.168.1.1", method: "GET", endpoint: "/api/profile", status: 200, response_time_ms: 32, browser: "Chrome"},
    {timestamp: "2024-01-15T10:33:00Z", user_id: "user789", ip: "192.168.1.3", method: "GET", endpoint: "/api/data", status: 404, response_time_ms: 15, browser: "Safari"},
    {timestamp: "2024-01-15T10:34:00Z", user_id: "user456", ip: "192.168.1.2", method: "PUT", endpoint: "/api/update", status: 200, response_time_ms: 89, browser: "Firefox"},
    {timestamp: "2024-01-15T10:35:00Z", user_id: "admin", ip: "10.0.0.1", method: "GET", endpoint: "/api/admin/users", status: 200, response_time_ms: 150, browser: "Edge"},
    {timestamp: "2024-01-15T10:36:00Z", user_id: "user123", ip: "192.168.1.1", method: "DELETE", endpoint: "/api/item/5", status: 403, response_time_ms: 10, browser: "Chrome"},
    {timestamp: "2024-01-15T10:37:00Z", user_id: "user789", ip: "192.168.1.3", method: "GET", endpoint: "/api/search?q=hadoop", status: 200, response_time_ms: 234, browser: "Safari"},
    {timestamp: "2024-01-15T10:38:00Z", user_id: "user456", ip: "192.168.1.2", method: "POST", endpoint: "/api/logout", status: 200, response_time_ms: 12, browser: "Firefox"},
    {timestamp: "2024-01-15T10:39:00Z", user_id: "user123", ip: "192.168.1.1", method: "GET", endpoint: "/api/dashboard", status: 200, response_time_ms: 78, browser: "Chrome"},
    {timestamp: "2024-01-15T10:40:00Z", user_id: "anonymous", ip: "8.8.8.8", method: "GET", endpoint: "/api/public", status: 200, response_time_ms: 45, browser: "Unknown"}
];
var accessResult = db.access_logs.insertMany(accessLogs);
print(" Insertados " + accessResult.insertedIds.length + " documentos en access_logs");

print("\n Insertando security_events...");
var securityEvents = [
    {timestamp: "2024-01-15T10:30:00Z", event_type: "login_success", user_id: "user123", ip: "192.168.1.1", severity: "info", description: "Login exitoso desde IP conocida"},
    {timestamp: "2024-01-15T10:31:00Z", event_type: "failed_login", user_id: "user456", ip: "10.0.0.1", severity: "warning", description: "Contraseña incorrecta"},
    {timestamp: "2024-01-15T10:32:00Z", event_type: "data_access", user_id: "user789", ip: "192.168.1.3", severity: "info", description: "Acceso a datos sensibles"},
    {timestamp: "2024-01-15T10:33:00Z", event_type: "permission_denied", user_id: "user123", ip: "192.168.1.1", severity: "error", description: "Intento de acceso no autorizado"},
    {timestamp: "2024-01-15T10:34:00Z", event_type: "login_success", user_id: "admin", ip: "10.0.0.2", severity: "info", description: "Admin login desde red interna"},
    {timestamp: "2024-01-15T10:35:00Z", event_type: "brute_force", user_id: "unknown", ip: "45.33.22.11", severity: "critical", description: "Múltiples intentos de login fallidos"},
    {timestamp: "2024-01-15T10:36:00Z", event_type: "config_change", user_id: "admin", ip: "10.0.0.2", severity: "warning", description: "Cambio en configuración de seguridad"},
    {timestamp: "2024-01-15T10:37:00Z", event_type: "login_success", user_id: "user123", ip: "192.168.1.5", severity: "info", description: "Login desde nueva IP"},
    {timestamp: "2024-01-15T10:38:00Z", event_type: "sql_injection", user_id: "unknown", ip: "185.130.5.253", severity: "critical", description: "Posible intento de SQL injection"},
    {timestamp: "2024-01-15T10:39:00Z", event_type: "logout", user_id: "user456", ip: "192.168.1.2", severity: "info", description: "Cierre de sesión normal"}
];
var securityResult = db.security_events.insertMany(securityEvents);
print(" Insertados " + securityResult.insertedIds.length + " documentos en security_events");

print("\n🔧 Creando índices para optimizar consultas...");
db.access_logs.createIndex({ timestamp: -1 });
db.access_logs.createIndex({ status: 1 });
db.access_logs.createIndex({ user_id: 1 });
db.access_logs.createIndex({ endpoint: 1 });
print(" Índices creados en access_logs");

db.security_events.createIndex({ severity: 1 });
db.security_events.createIndex({ timestamp: -1 });
db.security_events.createIndex({ event_type: 1 });
print(" Índices creados en security_events");

print("\n=====================================");
print(" RESULTADOS FINALES");
print("=====================================");
print(" access_logs: " + db.access_logs.count() + " documentos");
print(" security_events: " + db.security_events.count() + " documentos");
print("=====================================");

print("\n Ejemplo de access_logs (últimos 3):");
db.access_logs.find().sort({timestamp: -1}).limit(3).forEach(function(doc) {
    print("  - " + doc.timestamp + " | " + doc.user_id + " | " + doc.endpoint + " | Status: " + doc.status);
});

print("\n Ejemplo de security_events (críticos):");
db.security_events.find({severity: "critical"}).forEach(function(doc) {
    print("  - ⚠️ " + doc.timestamp + " | " + doc.event_type + " | " + doc.description);
});

print("\n Estadísticas adicionales:");
var statusCounts = db.access_logs.aggregate([
    {$group: {_id: "$status", count: {$sum: 1}}},
    {$sort: {_id: 1}}
]);
print("  Distribución por status HTTP:");
statusCounts.forEach(function(s) {
    print("    Status " + s._id + ": " + s.count + " requests");
});

var severityCounts = db.security_events.aggregate([
    {$group: {_id: "$severity", count: {$sum: 1}}},
    {$sort: {_id: 1}}
]);
print("  Distribución por severidad:");
severityCounts.forEach(function(s) {
    print("    " + s._id + ": " + s.count + " eventos");
});

print("\n Consultas de ejemplo:");
print("  Top 3 usuarios más activos:");
db.access_logs.aggregate([
    {$group: {_id: "$user_id", requests: {$sum: 1}}},
    {$sort: {requests: -1}},
    {$limit: 3}
]).forEach(function(u) {
    print("    " + u._id + ": " + u.requests + " requests");
});

print("\n Ingesta completada exitosamente!");
EOF

if [ $? -eq 0 ]; then
    echo -e "\n${GREEN} Ingesta completada exitosamente${NC}"
else
    echo -e "\n${RED}❌ Error en la ingesta${NC}"
    exit 1
fi
