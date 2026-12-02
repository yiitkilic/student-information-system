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
    std::cout.setf(std::ios::unitbuf);
    std::cerr.setf(std::ios::unitbuf);

    const char* connection_string = std::getenv("TEST_DATABASE_URL");
    if (connection_string == nullptr || std::string(connection_string).empty()) {
        std::cerr << "TEST_DATABASE_URL must contain a PostgreSQL connection string.\n";
        return 2;
    }

    try {
        Database database(connection_string);
        database.initialize_schema();

        constexpr int student_id = 190001;
        constexpr int second_student_id = 190002;
        constexpr int rollback_student_id = 190003;
        database.delete_student(student_id);
        database.delete_student(second_student_id);
        database.delete_student(rollback_student_id);

        const Student student{
            student_id, "Ada", "Lovelace", "CSE", "ada.lovelace@example.edu"
        };
        expect(database.add_student(student), "new student can be inserted");
        expect(contains_student(database.list_students(), student_id,
                                "ada.lovelace@example.edu"),
               "inserted student can be read back");

        expect(!database.add_student(Student{
                   student_id, "Duplicate", "Identifier", "CSE", "other@example.edu"}),
               "duplicate student ID is rejected without aborting the process");
        expect(count_student_id(database.list_students(), student_id) == 1,
               "duplicate ID attempt leaves the original row unchanged");

        bool zero_id_rejected = false;
        try {
            database.add_student(Student{
                0, "Invalid", "ZeroId", "CSE", "invalid.zero@example.edu"
            });
        } catch (const pqxx::sql_error&) {
            zero_id_rejected = true;
        }
        expect(zero_id_rejected, "PostgreSQL CHECK constraint rejects a zero student ID");
        expect(!contains_student(database.list_students(), 0),
               "zero student ID is not persisted");

        bool negative_id_rejected = false;
        try {
            database.add_student(Student{
                -1, "Invalid", "NegativeId", "CSE", "invalid.negative@example.edu"
            });
        } catch (const pqxx::sql_error&) {
            negative_id_rejected = true;
        }
        expect(negative_id_rejected, "PostgreSQL CHECK constraint rejects a negative student ID");
        expect(!contains_student(database.list_students(), -1),
               "negative student ID is not persisted");

        const Student second_student{
            second_student_id, "Grace", "Hopper", "CSE", "grace.hopper@example.edu"
        };
        expect(database.add_student(second_student), "second student can be inserted");
        expect(!database.add_student(Student{
                   190004, "Another", "Student", "CSE", "grace.hopper@example.edu"}),
               "duplicate email is rejected without aborting the process");

        StudentUpdate update;
        update.id = student_id;
        update.name = "Augusta";
        update.email = "ada.updated@example.edu";
        expect(database.update_student(update), "existing student can be updated");
        expect(contains_student(database.list_students(), student_id,
                                "ada.updated@example.edu"),
               "updated fields are persisted");

        StudentUpdate conflicting_update;
        conflicting_update.id = student_id;
        conflicting_update.email = "grace.hopper@example.edu";
        expect(!database.update_student(conflicting_update),
               "update to another student's email is rejected");
        expect(contains_student(database.list_students(), student_id,
                                "ada.updated@example.edu"),
               "rejected email update leaves the original value unchanged");

        StudentUpdate missing_update;
        missing_update.id = 199999;
        missing_update.email = "missing@example.edu";
        expect(!database.update_student(missing_update),
               "updating a missing student returns false");

        {
            pqxx::connection rollback_connection(connection_string);
            pqxx::work transaction(rollback_connection);
            transaction.exec_params(
                "INSERT INTO students (id, name, surname, department, email) "
                "VALUES ($1, $2, $3, $4, $5)",
                rollback_student_id, "Rolled", "Back", "CSE", "rollback@example.edu");
            transaction.abort();
        }
        expect(!contains_student(database.list_students(), rollback_student_id),
               "explicit transaction rollback removes an uncommitted insert");

        expect(database.delete_student(student_id), "existing student can be deleted");
        expect(!contains_student(database.list_students(), student_id),
               "deleted student is no longer returned");
        expect(!database.delete_student(student_id),
               "deleting a missing student returns false");

        expect(database.delete_student(second_student_id),
               "cleanup removes the second test student");
        expect(!contains_student(database.list_students(), second_student_id),
               "cleanup leaves no second test student behind");
    } catch (const std::exception& error) {
        std::cerr << "Integration test error: " << error.what() << '\n';
        return 1;
    }

    std::cout << total - failures << "/" << total << " integration tests passed.\n";
    return failures == 0 ? 0 : 1;
}
