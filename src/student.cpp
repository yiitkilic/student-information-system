#include "student.hpp"

#include <iomanip>
#include <iostream>
#include <string>

void print_students(const std::vector<Student>& students) {
    if (students.empty()) {
        std::cout << "No students found.\\n";
        return;
    }
    std::cout << std::left << std::setw(8) << "ID" << std::setw(18) << "NAME"
              << std::setw(18) << "SURNAME" << std::setw(16) << "DEPARTMENT" << "EMAIL\\n";
    std::cout << std::string(78, '-') << '\\n';
    for (const auto& student : students) {
        std::cout << std::left << std::setw(8) << student.id << std::setw(18) << student.name
                  << std::setw(18) << student.surname << std::setw(16) << student.department
                  << student.email << '\\n';
    }
}
