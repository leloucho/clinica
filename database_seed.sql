-- Script para poblar la base de datos con datos de prueba
-- Base de datos: hclinica

-- =============================================
-- INSERTAR PACIENTES
-- =============================================

INSERT INTO paciente (pac_dni, pac_nombre, pac_apellido_paterno, pac_apellido_materno, pac_direccion, pac_telefono) VALUES
('12345678', 'Juan', 'Perez', 'Garcia', 'Av. Siempre Viva 123', '987654321'),
('87654321', 'María', 'González', 'López', 'Jr. Los Álamos 456', '912345678'),
('11223344', 'Carlos', 'Rodríguez', 'Martín', 'Calle Las Flores 789', '998877665'),
('44332211', 'Ana', 'Fernández', 'Ruiz', 'Av. Los Pinos 321', '955443322'),
('99887766', 'Luis', 'Torres', 'Vega', 'Jr. San Martín 654', '977889900')
ON CONFLICT (pac_dni) DO NOTHING;

-- =============================================
-- INSERTAR MÉDICOS (usando tu estructura real)
-- =============================================

INSERT INTO medico (med_cmp, med_nombre, med_apellidos, espe_nombre) VALUES
('CMP1001', 'Dra. Ana', 'Lopez Soto', 'Cardiología'),
('CMP2002', 'Dr. Roberto', 'Mendoza Silva', 'Pediatría'),
('CMP3003', 'Dra. Carmen', 'Vásquez Torres', 'Dermatología'),
('CMP4004', 'Dr. Miguel', 'Herrera Cruz', 'Neurología'),
('CMP5005', 'Dra. Patricia', 'Morales Díaz', 'Medicina General')
ON CONFLICT (med_cmp) DO NOTHING;

-- =============================================
-- VERIFICAR DATOS INSERTADOS
-- =============================================

-- Ver pacientes
SELECT * FROM paciente;

-- Ver médicos
SELECT * FROM medico;

-- Opcional: Insertar algunas historias clínicas de ejemplo
INSERT INTO historia_clinica (pac_dni, med_cmp, hist_fecha_atencion, hist_diagnostico, hist_analisis, hist_tratamiento) VALUES
('87654321', 'CMP2002', CURRENT_DATE, 'Control pediátrico rutinario', 'Examen físico completo', 'Vitaminas y seguimiento'),
('11223344', 'CMP3003', CURRENT_DATE, 'Dermatitis atópica', 'Biopsia de piel', 'Crema hidratante y antihistamínicos');

-- =============================================
-- DATOS DISPONIBLES PARA FLUTTER
-- =============================================

/*
PACIENTES (DNI disponibles):
- 12345678 (Juan Perez Garcia)
- 87654321 (María González López)
- 11223344 (Carlos Rodríguez Martín)
- 44332211 (Ana Fernández Ruiz)
- 99887766 (Luis Torres Vega)

MÉDICOS (CMP disponibles):
- CMP1001 (Dra. Ana Lopez Soto - Cardiología)
- CMP2002 (Dr. Roberto Mendoza Silva - Pediatría)
- CMP3003 (Dra. Carmen Vásquez Torres - Dermatología)
- CMP4004 (Dr. Miguel Herrera Cruz - Neurología)
- CMP5005 (Dra. Patricia Morales Díaz - Medicina General)
*/