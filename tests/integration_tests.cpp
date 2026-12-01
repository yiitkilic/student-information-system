#include "database.hpp"

#include <algorithm>
#include <cstdlib>
#include <iostream>
#include <string>
#include <vector>

namespace {
int failures = 0;
int total = 0;

void expect(bool condition, const std::string& description) {
    ++total;
    if (condition) {
        std::cout << "[PASS] " << description << '\n';
    } else {
        std::cerr << "[FAIL] " << description << '\n';
        ++failures;
    }
}

bool contains_student(const std::vector<Student>& students, int id,
                      const std::string& email = {}) {
    return std::any_of(students.begin(), students.end(), [&](const Student& student) {
        return student.id == id && (email.empty() || student.email == email);
    });
}

int count_student_id(const std::vector<Student>& students, int id) {
    return static_cast<int>(std::count_if(
        students.begin(), students.end(),
        [id](const Student& student) { return student.id == id; }));
}
}  // namespace

int main() {
    const char* connection_string = std::getenv("TEST_DATABASE_URL");
    if (connection_string == nullptr || std::string(connection_string).empty()) {
        std::cerr << "TEST_DATABASE_URL must contain a PostgreSQL connection string.\n";
        return 2;
    }

    try {
        Database database(connection_string);
        database.initialize_schema();

        constexpr int student_id = 190001;
        constexpr int duplicate_email_id = 190002;
        database.delete_student(student_id);
        database.delete_student(duplicate_email_id);

        const Student student{
            student_id, "Ada", "Lovelace", "CSE", "ada.lovelace@example.edu"
        };
        database.add_student(student);
        expect(contains_student(database.list_students(), student_id,
                                "ada.lovelace@example.edu"),
               "inserted student can be read back");

        bool duplicate_id_rejected = false;
        try {
            database.add_student(Student{
                student_id, "Duplicate", "Identifier", "CSE", "other@example.edu"
            });
        } catch (const pqxx::unique_violation&) {
            duplicate_id_rejected = true;
        }
        expect(duplicate_id_rejected, "duplicate student ID is rejected");
        expect(count_student_id(database.list_students(), student_id) == 1,
               "failed insert leaves the original row unchanged");

        StudentUpdate update;
        update.id = student_id;
        update.name = "Augusta";
        update.email = "ada.updated@example.edu";
        expect(database.update_student(update), "existing student can be updated");
        expect(contains_student(database.list_students(), student_id,
                                "ada.updated@example.edu"),
               "updated fields are persisted");

        bool duplicate_email_rejected = false;
        try {
            database.add_student(Student{
                duplicate_email_id, "Grace", "Hopper", "CSE", "ada.updated@example.edu"
            });
        } catch (const pqxx::unique_violation&) {
            duplicate_email_rejected = true;
        }
        expect(duplicate_email_rejected, "duplicate email is rejected");

        StudentUpdate missing_update;
        missing_update.id = 199999;
        missing_update.email = "missing@example.edu";
        expect(!database.update_student(missing_update),
               "updating a missing student returns false");

        expect(database.delete_student(student_id), "existing student can be deleted");
        expect(!contains_student(database.list_students(), student_id),
               "deleted student is no longer returned");
        expect(!database.delete_student(student_id),
               "deleting a missing student returns false");

        database.delete_student(duplicate_email_id);
    } catch (const std::exception& error) {
        std::cerr << "Integration test error: " << error.what() << '\n';
        return 1;
    }

    std::cout << total - failures << "/" << total << " integration tests passed.\n";
    return failures == 0 ? 0 : 1;
}
