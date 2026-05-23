package com.example.workermanage.repository;

import com.example.workermanage.model.Employee;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface EmployeeRepository extends JpaRepository<Employee, Long> {
	org.springframework.data.domain.Page<com.example.workermanage.model.Employee> findByNameContainingIgnoreCaseOrEmailContainingIgnoreCase(
			String name, String email, org.springframework.data.domain.Pageable pageable);
}

