# MeCab Dart - Linux FFI Plugin
cmake_minimum_required(VERSION 3.14)

set(PROJECT_NAME "mecab_dart")
project(${PROJECT_NAME} LANGUAGES CXX)

# Linux에서는 시스템에 설치된 libmecab.so 사용
# sudo apt install libmecab-dev mecab mecab-ipadic-utf8

# 커스텀 .so 파일이 있다면 번들링
set(MECAB_SO_NAME "libmecab_dart.so")
set(MECAB_SO_PATH "${CMAKE_CURRENT_SOURCE_DIR}/${MECAB_SO_NAME}")

if(EXISTS "${MECAB_SO_PATH}")
  message(STATUS "Custom MeCab SO found: ${MECAB_SO_PATH}")
  
  install(
    FILES "${MECAB_SO_PATH}"
    DESTINATION "${CMAKE_INSTALL_PREFIX}/lib"
    COMPONENT Runtime
  )

  set(mecab_dart_bundled_libraries
    "${MECAB_SO_PATH}"
    PARENT_SCOPE
  )
else()
  message(STATUS "Using system libmecab.so")
endif()
