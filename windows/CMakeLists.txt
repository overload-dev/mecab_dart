# MeCab Dart - Windows FFI Plugin
cmake_minimum_required(VERSION 3.14)

set(PROJECT_NAME "mecab_dart")
project(${PROJECT_NAME} LANGUAGES CXX)

# DLL 파일 경로 설정
set(MECAB_DLL_NAME "libmecab.dll")

# 가능한 DLL 경로들
set(MECAB_DLL_PATHS
        "${CMAKE_CURRENT_SOURCE_DIR}/${MECAB_DLL_NAME}"
        "${CMAKE_CURRENT_SOURCE_DIR}/../${MECAB_DLL_NAME}"
        "${CMAKE_CURRENT_SOURCE_DIR}/../../native/${MECAB_DLL_NAME}"
)

# DLL 찾기
set(MECAB_DLL_FOUND "")
foreach(DLL_PATH ${MECAB_DLL_PATHS})
  if(EXISTS "${DLL_PATH}")
    set(MECAB_DLL_FOUND "${DLL_PATH}")
    break()
  endif()
endforeach()

# DLL이 발견되면 번들에 추가
if(MECAB_DLL_FOUND)
  message(STATUS "MeCab DLL found: ${MECAB_DLL_FOUND}")

  # 실행 파일 디렉토리에 DLL 복사
  install(
          FILES "${MECAB_DLL_FOUND}"
          DESTINATION "${CMAKE_INSTALL_PREFIX}"
          COMPONENT Runtime
  )

  # Flutter FFI 플러그인 번들링 (변수명은 프로젝트명과 일치해야 함)
  set(${PROJECT_NAME}_bundled_libraries
          "${MECAB_DLL_FOUND}"
          PARENT_SCOPE
  )
else()
  message(FATAL_ERROR
          "MeCab DLL not found. Please place ${MECAB_DLL_NAME} in one of the following locations:\n"
          "${MECAB_DLL_PATHS}"
  )
endif()