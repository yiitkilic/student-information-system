#include "database.hpp"

Database::Database(const std::string& connection_string)
    : connection_(connection_string) {}

void Database::initialize_schema() {
    pqxx::work transaction(connection_);
    transaction.exec(
        "CREATE TABLE IF NOT EXISTS students ("
        "id INTEGER PRIMARY KEY CHECK (id > 0),"
        "name TEXT NOT NULL,"
        "surname TEXT NOT NULL,"
        "department TEXT NOT NULL,"
        "email TEXT NOT NULL UNIQUE"
        ")");
    transaction.commit();
}

bool Database::add_student(const Student& student) {
    pqxx::work transaction(connection_);
    const auto result = transaction.exec_params(
        "INSERT INTO students (id, name, surname, department, email) "
        "VALUES ($1, $2, $3, $4, $5) ON CONFLICT DO NOTHING",
        student.id, student.name, student.surname, student.department, student.email);
    transaction.commit();
    return result.affected_rows() > 0;
}

std::vector<Student> Database::list_students() {
    pqxx::read_transaction transaction(connection_);
    const auto rows = transaction.exec(
        "SELECT id, name, surname, department, email FROM students ORDER BY id");

    std::vector<Student> students;
    students.reserve(rows.size());

    for (const auto& row : rows) {
        students.push_back(Student{row[0].as<int>(), row[1].as<std::string>(),
                                   row[2].as<std::string>(), row[3].as<std::string>(),
                                   row[4].as<std::string>()});
    }

    return students;
}

bool Database::update_student(const StudentUpdate& update) {
    pqxx::work transaction(connection_);

    // The boolean parameters tell PostgreSQL which fields should be changed.
    // This lets us update any combination of fields in one query.
    const auto result = transaction.exec_params(
        "UPDATE students SET "
        "name = CASE WHEN $2::boolean THEN $3::text ELSE name END, "
        "surname = CASE WHEN $4::boolean THEN $5::text ELSE surname END, "
        "department = CASE WHEN $6::boolean THEN $7::text ELSE department END, "
        "email = CASE WHEN $8::boolean THEN $9::text ELSE email END "
        "WHERE id = $1 AND (NOT $8::boolean OR NOT EXISTS ("
        "SELECT 1 FROM students AS other WHERE other.email = $9::text AND other.id <> $1))",
        update.id, update.name.has_value(), update.name.value_or(""),
        update.surname.has_value(), update.surname.value_or(""),
        update.department.has_value(), update.department.value_or(""),
        update.email.has_value(), update.email.value_or(""));

    transaction.commit();
    return result.affected_rows() > 0;
}

bool Database::delete_student(int id) {
    pqxx::work transaction(connection_);
    const auto result = transaction.exec_params("DELETE FROM students WHERE id = $1", id);
    transaction.commit();
    return result.affected_rows() > 0;
}
