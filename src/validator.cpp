#include "validator.hpp"

#include <cctype>
#include <regex>

namespace validator {
bool is_positive_id(int id) {
    return id > 0;
}

bool is_non_empty(const std::string& value) {
    for (const char character : value) {
        if (!std::isspace(static_cast<unsigned char>(character))) {
            return true;
        }
    }
    return false;
}

bool is_valid_email(const std::string& email) {
    static const std::regex pattern(
        R"(^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$)");
    return std::regex_match(email, pattern);
}
}  // namespace validator
