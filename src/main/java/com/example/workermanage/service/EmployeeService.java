package com.example.workermanage.service;

import com.example.workermanage.model.Employee;
import com.example.workermanage.repository.EmployeeRepository;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Optional;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;

@Service
public class EmployeeService {
    private final EmployeeRepository repository;

    public EmployeeService(EmployeeRepository repository) {
        this.repository = repository;
    }

    public List<Employee> findAll() {
        return repository.findAll();
    }

    public Page<Employee> search(String keyword, Pageable pageable) {
        if (keyword == null || keyword.isEmpty()) {
            return repository.findAll(pageable);
        }
        return repository.findByNameContainingIgnoreCaseOrEmailContainingIgnoreCase(keyword, keyword, pageable);
    }

    public Optional<Employee> findById(Long id) {
        return repository.findById(id);
    }

    public Employee save(Employee e) {
        return repository.save(e);
    }

    public void deleteById(Long id) {
        repository.deleteById(id);
    }
}

