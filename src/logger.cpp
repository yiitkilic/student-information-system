#include "logger.hpp"

#include <chrono>
#include <ctime>
#include <iomanip>
#include <iostream>
#include <sstream>

namespace {
std::string timestamp() {
    const auto now = std::chrono::system_clock::now();
    const auto value = std::chrono::system_clock::to_time_t(now);
    std::tm local_time{};
#if defined(_WIN32)
    localtime_s(&local_time, &value);
#else
    localtime_r(&value, &local_time);
#endif
    std::ostringstream output;
    output << std::put_time(&local_time, "%Y-%m-%d %H:%M:%S");
    return output.str();
}
}  // namespace

namespace logger {
void info(const std::string& message) {
    std::clog << timestamp() << " [INFO] " << message << '\\n';
}
void error(const std::string& message) {
    std::cerr << timestamp() << " [ERROR] " << message << '\\n';
}
}  // namespace logger
