#include "cli_parser.hpp"

#include "validator.hpp"

#include <stdexcept>

namespace cli {

Options parse_options(const std::vector<std::string>& arguments) {
    Options options;
    for (std::size_t index = 0; index < arguments.size(); index += 2) {
        const std::string& key = arguments[index];
        if (key.rfind("--", 0) != 0 || key.size() < 3 || index + 1 >= arguments.size()) {
            throw std::invalid_argument("Expected option/value pairs, near: " + key);
        }

        const std::string& value = arguments[index + 1];
        if (value.rfind("--", 0) == 0 || !options.emplace(key.substr(2), value).second) {
            throw std::invalid_argument("Missing value or duplicate option: " + key);
        }
    }
    return options;
}

std::string required_option(const Options& options, const std::string& key) {
    const auto found = options.find(key);
    if (found == options.end() || !validator::is_non_empty(found->second)) {
        throw std::invalid_argument("Missing or empty required option: --" + key);
    }
    return found->second;
}

int parse_positive_id(const std::string& value) {
    std::size_t parsed = 0;
    int id = 0;
    try {
        id = std::stoi(value, &parsed);
    } catch (const std::exception&) {
        throw std::invalid_argument("Student ID must be a positive integer.");
    }
    if (parsed != value.size() || !validator::is_positive_id(id)) {
        throw std::invalid_argument("Student ID must be a positive integer.");
    }
    return id;
}

}  // namespace cli
