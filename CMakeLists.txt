cmake_minimum_required(VERSION 3.16)
project(student_information_system VERSION 0.1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

find_package(PkgConfig REQUIRED)
pkg_check_modules(LIBPQXX REQUIRED IMPORTED_TARGET libpqxx=7.10.7)

add_library(sis_core
    src/cli_parser.cpp
    src/database.cpp
    src/logger.cpp
    src/student.cpp
    src/validator.cpp
)
target_include_directories(sis_core PUBLIC include)
target_link_libraries(sis_core PUBLIC PkgConfig::LIBPQXX)
target_compile_options(sis_core PRIVATE -Wall -Wextra -Wpedantic)

add_executable(sis src/main.cpp)
target_link_libraries(sis PRIVATE sis_core)
target_compile_options(sis PRIVATE -Wall -Wextra -Wpedantic)

include(CTest)
option(SIS_ENABLE_INTEGRATION_TESTS "Build tests that connect to a PostgreSQL database" OFF)

if(BUILD_TESTING)
    add_executable(sis_unit_tests tests/unit_tests.cpp src/validator.cpp)
    target_include_directories(sis_unit_tests PRIVATE include)
    target_compile_options(sis_unit_tests PRIVATE -Wall -Wextra -Wpedantic)
    add_test(NAME sis_unit_tests COMMAND sis_unit_tests)

    add_executable(sis_cli_parser_tests tests/cli_parser_tests.cpp src/cli_parser.cpp src/validator.cpp)
    target_include_directories(sis_cli_parser_tests PRIVATE include)
    target_compile_options(sis_cli_parser_tests PRIVATE -Wall -Wextra -Wpedantic)
    add_test(NAME sis_cli_parser_tests COMMAND sis_cli_parser_tests)

    if(SIS_ENABLE_INTEGRATION_TESTS)
        add_executable(sis_integration_tests tests/integration_tests.cpp)
        target_link_libraries(sis_integration_tests PRIVATE sis_core)
        target_compile_options(sis_integration_tests PRIVATE -Wall -Wextra -Wpedantic)
        add_test(NAME sis_integration_tests COMMAND sis_integration_tests)
    endif()
endif()
