#include "cli_parser.hpp"

#include <iostream>
#include <limits>
#include <stdexcept>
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

template <typename Function>
void expect_invalid_argument(Function&& function, const std::string& description) {
    bool rejected = false;
    try {
        function();
    } catch (const std::invalid_argument&) {
        rejected = true;
    }
    expect(rejected, description);
}
}  // namespace

int main() {
    const auto parsed = cli::parse_options({
        "--id", "42", "--name", "Ada Lovelace", "--email", "ada@example.edu"
    });
    expect(parsed.size() == 3, "valid option/value pairs are parsed");
    expect(cli::required_option(parsed, "name") == "Ada Lovelace",
           "required option returns its complete value");

    expect_invalid_argument(
        [] { cli::parse_options({"--id"}); },
        "option without a value is rejected");
    expect_invalid_argument(
        [] { cli::parse_options({"id", "42"}); },
        "option without the double-dash prefix is rejected");
    expect_invalid_argument(
        [] { cli::parse_options({"--id", "42", "--id", "43"}); },
        "duplicate options are rejected");
    expect_invalid_argument(
        [] { cli::parse_options({"--id", "--name"}); },
        "an option token cannot be used as another option's value");
    expect_invalid_argument(
        [] { cli::required_option({}, "id"); },
        "missing required option is rejected");
    expect_invalid_argument(
        [] { cli::required_option({{"email", "   "}}, "email"); },
        "whitespace-only required option is rejected");

    expect(cli::parse_positive_id("1") == 1, "positive integer ID is parsed");
    expect(cli::parse_positive_id("2147483647") == std::numeric_limits<int>::max(),
           "maximum supported integer ID is parsed");
    expect_invalid_argument(
        [] { cli::parse_positive_id("0"); },
        "zero ID is rejected");
    expect_invalid_argument(
        [] { cli::parse_positive_id("-1"); },
        "negative ID is rejected");
    expect_invalid_argument(
        [] { cli::parse_positive_id("abc"); },
        "non-numeric ID is rejected");
    expect_invalid_argument(
        [] { cli::parse_positive_id("12abc"); },
        "ID with trailing characters is rejected");
    expect_invalid_argument(
        [] { cli::parse_positive_id("999999999999999999999999"); },
        "integer overflow is rejected");

    std::cout << total - failures << "/" << total << " CLI parser tests passed.\n";
    return failures == 0 ? 0 : 1;
}
