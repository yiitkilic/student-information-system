#pragma once

#include <string>
#include <unordered_map>
#include <vector>

namespace cli {
using Options = std::unordered_map<std::string, std::string>;

Options parse_options(const std::vector<std::string>& arguments);
std::string required_option(const Options& options, const std::string& key);
int parse_positive_id(const std::string& value);
}  // namespace cli
