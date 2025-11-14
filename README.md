# Historias Clínicas - Flutter App

## 📱 Descripción del Proyecto

Aplicación móvil desarrollada en **Flutter** que consume servicios REST de un backend **Spring Boot** para gestionar historias clínicas. Implementa **Material Design 3** y funcionalidades CRUD completas.

## ✨ Características Principales

### 🎯 **Funcionalidades CRUD**
- ✅ **Listar** historias clínicas
- ✅ **Crear** nueva historia clínica
- ✅ **Editar** historia clínica existente
- ✅ **Eliminar** historia clínica

### 🧠 **Funcionalidades Avanzadas**
- 🔍 **Autocompletado inteligente** de pacientes por DNI
- 🔍 **Autocompletado inteligente** de médicos por CMP
- ✅ **Validación en tiempo real** de formularios
- 🎨 **Material Design 3** con colorScheme personalizado
- 📱 **Navegación fluida** entre pantallas
- ⚠️ **Manejo robusto de errores**

## 🛠️ Tecnologías Utilizadas

### Frontend (Flutter)
- **Flutter SDK** - Framework multiplataforma
- **Material Design 3** - Diseño moderno y consistente
- **Provider** - Gestión de estado
- **HTTP** - Consumo de APIs REST
- **Dart** - Lenguaje de programación

### Backend (Spring Boot)
- **Spring Boot 3.x** - Framework backend
- **Spring Data JPA** - Persistencia de datos
- **PostgreSQL** - Base de datos
- **Bean Validation** - Validaciones con @Valid
- **REST APIs** - Servicios web

## 📋 Modelo de Datos

El proyecto maneja las siguientes entidades:

- **👤 Paciente**: DNI, nombre, apellidos, dirección, teléfono
- **👨‍⚕️ Médico**: CMP, nombre, apellidos, especialidad
- **📝 Historia Clínica**: Fecha, diagnóstico, análisis, tratamiento

## 🚀 Instalación y Configuración

### Prerrequisitos
- Flutter SDK (>=3.0.0)
- Android Studio / VS Code
- Emulador Android o dispositivo físico
- Backend Spring Boot ejecutándose en puerto 8080

### Pasos de Instalación

1. **Clonar el repositorio**
```bash
git clone https://github.com/leloucho/clinica.git
cd clinica
```

2. **Instalar dependencias**
```bash
flutter pub get
```

3. **Configurar backend**
- Asegúrate de que el backend Spring Boot esté ejecutándose en `localhost:8080`
- Ejecuta el script `database_seed.sql` para poblar datos de prueba

4. **Ejecutar la aplicación**
```bash
flutter run
```

## 📊 Datos de Prueba

### 👥 Pacientes Disponibles:
- **12345678** - Juan Perez Garcia
- **87654321** - María González López
- **11223344** - Carlos Rodríguez Martín
- **44332211** - Ana Fernández Ruiz
- **99887766** - Luis Torres Vega

### 👨‍⚕️ Médicos Disponibles:
- **CMP1001** - Dra. Ana Lopez Soto (Cardiología)
- **CMP2002** - Dr. Roberto Mendoza Silva (Pediatría)
- **CMP3003** - Dra. Carmen Vásquez Torres (Dermatología)
- **CMP4004** - Dr. Miguel Herrera Cruz (Neurología)
- **CMP5005** - Dra. Patricia Morales Díaz (Medicina General)

## 🎯 Cómo Usar la Aplicación

1. **📱 Lista de Historias**: Pantalla principal con todas las historias
2. **➕ Crear Historia**: 
   - Escribe un DNI válido (ej: 12345678) → Se autocompletarán los datos del paciente
   - Escribe un CMP válido (ej: CMP1001) → Se autocompletarán los datos del médico
   - Llena los campos de historia clínica
3. **✏️ Editar Historia**: Toca los 3 puntos → Selecciona "Editar"
4. **🗑️ Eliminar Historia**: Toca los 3 puntos → Selecciona "Eliminar"

## 📁 Estructura del Proyecto

```
lib/
├── main.dart                 # Aplicación principal con toda la lógica
├── models/                   # Modelos de datos (Paciente, Medico, HistoriaClinica)
├── services/                 # Servicios API
├── providers/                # Gestión de estado
└── pages/                    # Pantallas de la aplicación
```

## 🌐 Endpoints del Backend

- **GET** `/api/v1/historias-clinicas` - Listar historias
- **POST** `/api/v1/historias-clinicas` - Crear historia
- **PUT** `/api/v1/historias-clinicas/{id}` - Actualizar historia
- **DELETE** `/api/v1/historias-clinicas/{id}` - Eliminar historia
- **GET** `/api/v1/pacientes/{dni}` - Buscar paciente por DNI
- **GET** `/api/v1/medicos/{cmp}` - Buscar médico por CMP

## 👨‍💻 Desarrollador

**Jherson** - [GitHub](https://github.com/leloucho)

## 📄 Licencia

Este proyecto está bajo la Licencia MIT.

---

**⭐ Si te gustó el proyecto, no olvides darle una estrella en GitHub!**
