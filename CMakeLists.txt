# nhl2k10 - ReXGlue Recompiled Project
#
# The SDK package provides rexglue_project and the rexglue_setup_* functions.

cmake_minimum_required(VERSION 3.25)
project(nhl2k10 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 23)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

if (REXSDK_DIR)
  add_subdirectory("${REXSDK_DIR}" rexglue-sdk)
else ()
  find_package(rexglue 0.15.0 REQUIRED CONFIG)
endif ()
rexglue_project(nhl2k10 OUTPUT_DIR generated/default)

# Host sources. src/main.cpp stays on the executable.
set(NHL2K10_HOST_SOURCES src/nhl2k10_hooks.cpp)

# OBJECT and never STATIC, an archive drops the REX_EXPORT symbols.
add_library(nhl2k10_common OBJECT ${NHL2K10_HOST_SOURCES})
rexglue_setup_host_library(nhl2k10_common)

if (WIN32)
  add_executable(nhl2k10 WIN32 src/main.cpp)
else ()
  add_executable(nhl2k10 src/main.cpp)
endif ()

rexglue_setup_target(nhl2k10)
target_link_libraries(nhl2k10 PRIVATE nhl2k10_common)
