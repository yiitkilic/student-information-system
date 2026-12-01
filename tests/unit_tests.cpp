#include "validator.hpp"

#include <iostream>
#include <string>

namespace {
int failures = 0;

void expect(bool condition, const std::string& description) {
    if (condition) {
        std::cout << "[PASS] " << description << '\n';
    } else {
        std::cerr << "[FAIL] " << description << '\n';
        ++failures;
    }
}
}  // namespace

int main() {
    expect(validator::is_positive_id(1), "positive ID is accepted");
    expect(!validator::is_positive_id(0), "zero ID is rejected");
    expect(!validator::is_positive_id(-5), "negative ID is rejected");
    expect(validator::is_non_empty("Computer Engineering"), "non-empty text is accepted");
    expect(!validator::is_non_empty("   "), "whitespace-only text is rejected");
    expect(validator::is_valid_email("student@example.edu"), "valid email is accepted");
    expect(!validator::is_valid_email("not-an-email"), "invalid email is rejected");

    if (failures != 0) {
        std::cerr << failures << " test(s) failed.\n";
        return 1;
    }
    std::cout << "All unit tests passed.\n";
    return 0;
}
