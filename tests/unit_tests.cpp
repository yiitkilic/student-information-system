#include "validator.hpp"

#include <iostream>
#include <string>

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
}  // namespace

int main() {
    expect(validator::is_positive_id(1), "positive ID is accepted");
    expect(!validator::is_positive_id(0), "zero ID is rejected");
    expect(!validator::is_positive_id(-5), "negative ID is rejected");
    expect(validator::is_non_empty("Computer Engineering"), "non-empty text is accepted");
    expect(!validator::is_non_empty("   "), "whitespace-only text is rejected");
    expect(!validator::is_non_empty(""), "empty text is rejected");
    expect(validator::is_valid_email("student@example.edu"), "valid email is accepted");
    expect(validator::is_valid_email("first.last+sis@dept.example.edu"),
           "email with plus tag and subdomain is accepted");
    expect(!validator::is_valid_email("not-an-email"), "malformed email is rejected");
    expect(!validator::is_valid_email("student@"), "email without a domain is rejected");
    expect(!validator::is_valid_email("@example.edu"), "email without a local part is rejected");
    expect(!validator::is_valid_email("student@example"), "email without a top-level domain is rejected");

    std::cout << total - failures << "/" << total << " tests passed.\n";
    return failures == 0 ? 0 : 1;
}
