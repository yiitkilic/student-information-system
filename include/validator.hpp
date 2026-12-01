#pragma once

#include <string>

namespace validator {
bool is_positive_id(int id);
bool is_non_empty(const std::string& value);
bool is_valid_email(const std::string& email);
}  // namespace validator
