#pragma once

#include "student.hpp"

#include <pqxx/pqxx>
#include <string>
#include <vector>

class Database {
public:
    explicit Database(const std::string& connection_string);
    void initialize_schema();
    void add_student(const Student& student);
    std::vector<Student> list_students();
    bool update_student(const StudentUpdate& update);
    bool delete_student(int id);

private:
    pqxx::connection connection_;
};
