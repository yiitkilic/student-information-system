#include "cli_parser.hpp"
#include "database.hpp"
#include "logger.hpp"
#include "student.hpp"
#include "validator.hpp"

#include <cstdlib>
#include <iostream>
#include <stdexcept>
#include <string>
#include <vector>

namespace {
void print_usage() {
    std::cout << "Student Information System\n\n"
              << "Usage:\n"
              << "  sis add --id ID --name NAME --surname SURNAME --dept DEPARTMENT --email EMAIL\n"
              << "  sis list\n"
              << "  sis update --id ID [--name NAME] [--surname SURNAME] [--dept DEPARTMENT] [--email EMAIL]\n"
              << "  sis delete --id ID\n"
              << "  sis --help\n";
}

std::string env(const char* key, const char* fallback) {
    const char* value = std::getenv(key);
    return value == nullptr ? fallback : value;
}

std::string quote_conn_value(const std::string& value) {
    std::string escaped;
    escaped.reserve(value.size());

    for (const char character : value) {
        if (character == '\\' || character == static_cast<char>(39)) {
            escaped.push_back('\\');
        }
        escaped.push_back(character);
    }

    return std::string(1, static_cast<char>(39)) + escaped + static_cast<char>(39);
}

std::string connection_string() {
    return "host=" + quote_conn_value(env("DB_HOST", "127.0.0.1")) +
           " port=" + quote_conn_value(env("DB_PORT", "5432")) +
           " dbname=" + quote_conn_value(env("DB_NAME", "sis_db")) +
           " user=" + quote_conn_value(env("DB_USER", "sis_user")) +
           " password=" + quote_conn_value(env("DB_PASSWORD", ""));
}

void validate_student(const Student& student) {
    if (!validator::is_positive_id(student.id)) {
        throw std::invalid_argument("Student ID must be positive.");
    }

    if (!validator::is_non_empty(student.name) ||
        !validator::is_non_empty(student.surname) ||
        !validator::is_non_empty(student.department)) {
        throw std::invalid_argument("Name, surname, and department cannot be empty.");
    }

    if (!validator::is_valid_email(student.email)) {
        throw std::invalid_argument("Please provide a valid email address.");
    }
}
}  // namespace

int main(int argc, char* argv[]) {
    if (argc < 2 || std::string(argv[1]) == "--help" || std::string(argv[1]) == "-h") {
        print_usage();
        return argc < 2 ? 1 : 0;
    }

    try {
        const std::string command = argv[1];
        std::vector<std::string> arguments;

        for (int index = 2; index < argc; ++index) {
            arguments.emplace_back(argv[index]);
        }

        const cli::Options options = cli::parse_options(arguments);
        if (command == "list" && !options.empty()) {
            throw std::invalid_argument("The list command does not accept options.");
        }

        Database database(connection_string());
        database.initialize_schema();

        if (command == "add") {
            Student student{
                cli::parse_positive_id(cli::required_option(options, "id")),
                cli::required_option(options, "name"),
                cli::required_option(options, "surname"),
                cli::required_option(options, "dept"),
                cli::required_option(options, "email")
            };

            validate_student(student);
            if (database.add_student(student)) {
                logger::info("Added student ID " + std::to_string(student.id));
                std::cout << "Student added successfully.\n";
            } else {
                logger::info("Student was not added because its ID or email already exists.");
                std::cout << "A student with this ID or email already exists.\n";
            }
        } else if (command == "list") {
            const auto students = database.list_students();
            print_students(students);
            logger::info("Listed " + std::to_string(students.size()) + " student(s)");
        } else if (command == "update") {
            StudentUpdate update;
            update.id = cli::parse_positive_id(cli::required_option(options, "id"));

            if (const auto found = options.find("name"); found != options.end()) {
                update.name = found->second;
            }
            if (const auto found = options.find("surname"); found != options.end()) {
                update.surname = found->second;
            }
            if (const auto found = options.find("dept"); found != options.end()) {
                update.department = found->second;
            }
            if (const auto found = options.find("email"); found != options.end()) {
                update.email = found->second;
            }

            if (!update.name && !update.surname && !update.department && !update.email) {
                throw std::invalid_argument("Provide at least one field to update.");
            }

            if ((update.name && !validator::is_non_empty(*update.name)) ||
                (update.surname && !validator::is_non_empty(*update.surname)) ||
                (update.department && !validator::is_non_empty(*update.department))) {
                throw std::invalid_argument("Updated text fields cannot be empty.");
            }

            if (update.email && !validator::is_valid_email(*update.email)) {
                throw std::invalid_argument("Please provide a valid email address.");
            }

            if (database.update_student(update)) {
                logger::info("Updated student ID " + std::to_string(update.id));
                std::cout << "Student updated successfully.\n";
            } else {
                std::cout << "Student not found or email is already in use.\n";
            }
        } else if (command == "delete") {
            const int id = cli::parse_positive_id(cli::required_option(options, "id"));

            if (database.delete_student(id)) {
                logger::info("Deleted student ID " + std::to_string(id));
                std::cout << "Student deleted successfully.\n";
            } else {
                std::cout << "Student not found.\n";
            }
        } else {
            print_usage();
            throw std::invalid_argument("Unknown command: " + command);
        }
    } catch (const pqxx::sql_error& error) {
        logger::error(error.what());
        return 1;
    } catch (const std::exception& error) {
        logger::error(error.what());
        return 1;
    }

    return 0;
}
