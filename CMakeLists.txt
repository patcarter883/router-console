cmake_minimum_required(VERSION 3.24)
project(router-console LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Strict warnings for first-party code. RC_WERROR=ON promotes them to errors —
# the per-PR check for agents and humans alike (`cmake -DRC_WERROR=ON`).
# -Wmissing-field-initializers is off: the config registry uses C++20 default
# member initializers inside aggregate inits, which gcc flags spuriously.
option(RC_WERROR "Treat compiler warnings as errors" OFF)
add_library(rc-warnings INTERFACE)
if(MSVC)
    target_compile_options(rc-warnings INTERFACE /W4)
    if(RC_WERROR)
        target_compile_options(rc-warnings INTERFACE /WX)
    endif()
else()
    target_compile_options(rc-warnings INTERFACE
        -Wall -Wextra -Wpedantic -Wno-missing-field-initializers)
    if(RC_WERROR)
        target_compile_options(rc-warnings INTERFACE -Werror)
    endif()
endif()

enable_testing()

add_subdirectory(src)
add_subdirectory(tests)
