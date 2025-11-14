// =============================================
// CONTROLADOR DE PACIENTES
// =============================================

package com.upeu.historiaclinicabackend.controller;

import com.upeu.historiaclinicabackend.model.Paciente;
import com.upeu.historiaclinicabackend.service.PacienteService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/pacientes")
@CrossOrigin(origins = "*")
public class PacienteController {

    @Autowired
    private PacienteService pacienteService;

    // GET: Buscar paciente por DNI - /api/v1/pacientes/{dni}
    @GetMapping("/{dni}")
    public ResponseEntity<Paciente> getPacienteByDni(@PathVariable String dni) {
        try {
            Paciente paciente = pacienteService.findByDni(dni);
            if (paciente != null) {
                return new ResponseEntity<>(paciente, HttpStatus.OK);
            } else {
                return new ResponseEntity<>(HttpStatus.NOT_FOUND);
            }
        } catch (Exception e) {
            return new ResponseEntity<>(HttpStatus.INTERNAL_SERVER_ERROR);
        }
    }

    // GET: Listar todos los pacientes - /api/v1/pacientes
    @GetMapping
    public ResponseEntity<List<Paciente>> getAllPacientes() {
        try {
            List<Paciente> pacientes = pacienteService.findAll();
            return new ResponseEntity<>(pacientes, HttpStatus.OK);
        } catch (Exception e) {
            return new ResponseEntity<>(HttpStatus.INTERNAL_SERVER_ERROR);
        }
    }

    // POST: Crear paciente - /api/v1/pacientes
    @PostMapping
    public ResponseEntity<Paciente> createPaciente(@RequestBody Paciente paciente) {
        try {
            Paciente newPaciente = pacienteService.save(paciente);
            return new ResponseEntity<>(newPaciente, HttpStatus.CREATED);
        } catch (Exception e) {
            return new ResponseEntity<>(HttpStatus.INTERNAL_SERVER_ERROR);
        }
    }
}

// =============================================
// CONTROLADOR DE MÉDICOS
// =============================================

package com.upeu.historiaclinicabackend.controller;

import com.upeu.historiaclinicabackend.model.Medico;
import com.upeu.historiaclinicabackend.service.MedicoService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/medicos")
@CrossOrigin(origins = "*")
public class MedicoController {

    @Autowired
    private MedicoService medicoService;

    // GET: Buscar médico por CMP - /api/v1/medicos/{cmp}
    @GetMapping("/{cmp}")
    public ResponseEntity<Medico> getMedicoByCmp(@PathVariable String cmp) {
        try {
            Medico medico = medicoService.findByCmp(cmp);
            if (medico != null) {
                return new ResponseEntity<>(medico, HttpStatus.OK);
            } else {
                return new ResponseEntity<>(HttpStatus.NOT_FOUND);
            }
        } catch (Exception e) {
            return new ResponseEntity<>(HttpStatus.INTERNAL_SERVER_ERROR);
        }
    }

    // GET: Listar todos los médicos - /api/v1/medicos
    @GetMapping
    public ResponseEntity<List<Medico>> getAllMedicos() {
        try {
            List<Medico> medicos = medicoService.findAll();
            return new ResponseEntity<>(medicos, HttpStatus.OK);
        } catch (Exception e) {
            return new ResponseEntity<>(HttpStatus.INTERNAL_SERVER_ERROR);
        }
    }

    // POST: Crear médico - /api/v1/medicos
    @PostMapping
    public ResponseEntity<Medico> createMedico(@RequestBody Medico medico) {
        try {
            Medico newMedico = medicoService.save(medico);
            return new ResponseEntity<>(newMedico, HttpStatus.CREATED);
        } catch (Exception e) {
            return new ResponseEntity<>(HttpStatus.INTERNAL_SERVER_ERROR);
        }
    }
}

// =============================================
// SERVICIOS NECESARIOS
// =============================================

// PacienteService.java
package com.upeu.historiaclinicabackend.service;

import com.upeu.historiaclinicabackend.model.Paciente;
import com.upeu.historiaclinicabackend.repository.PacienteRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Optional;

@Service
public class PacienteService {

    @Autowired
    private PacienteRepository pacienteRepository;

    public List<Paciente> findAll() {
        return pacienteRepository.findAll();
    }

    public Paciente findByDni(String dni) {
        Optional<Paciente> paciente = pacienteRepository.findByPacDni(dni);
        return paciente.orElse(null);
    }

    public Paciente save(Paciente paciente) {
        return pacienteRepository.save(paciente);
    }

    public void deleteByDni(String dni) {
        pacienteRepository.deleteByPacDni(dni);
    }
}

// MedicoService.java
package com.upeu.historiaclinicabackend.service;

import com.upeu.historiaclinicabackend.model.Medico;
import com.upeu.historiaclinicabackend.repository.MedicoRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Optional;

@Service
public class MedicoService {

    @Autowired
    private MedicoRepository medicoRepository;

    public List<Medico> findAll() {
        return medicoRepository.findAll();
    }

    public Medico findByCmp(String cmp) {
        Optional<Medico> medico = medicoRepository.findByMedCmp(cmp);
        return medico.orElse(null);
    }

    public Medico save(Medico medico) {
        return medicoRepository.save(medico);
    }

    public void deleteByCmp(String cmp) {
        medicoRepository.deleteByMedCmp(cmp);
    }
}

// =============================================
// REPOSITORIOS NECESARIOS
// =============================================

// PacienteRepository.java
package com.upeu.historiaclinicabackend.repository;

import com.upeu.historiaclinicabackend.model.Paciente;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface PacienteRepository extends JpaRepository<Paciente, String> {
    
    // Buscar por DNI (clave primaria)
    Optional<Paciente> findByPacDni(String pacDni);
    
    // Eliminar por DNI
    void deleteByPacDni(String pacDni);
    
    // Verificar si existe por DNI
    boolean existsByPacDni(String pacDni);
}

// MedicoRepository.java
package com.upeu.historiaclinicabackend.repository;

import com.upeu.historiaclinicabackend.model.Medico;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface MedicoRepository extends JpaRepository<Medico, String> {
    
    // Buscar por CMP (clave primaria)
    Optional<Medico> findByMedCmp(String medCmp);
    
    // Eliminar por CMP
    void deleteByMedCmp(String medCmp);
    
    // Verificar si existe por CMP
    boolean existsByMedCmp(String medCmp);
    
    // Buscar por especialidad
    List<Medico> findByEspeNombre(String espeNombre);
}