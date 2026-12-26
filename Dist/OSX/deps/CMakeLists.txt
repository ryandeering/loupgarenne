# Static universal builds of Lugaru's macOS dependencies, see COMPILING.md

cmake_minimum_required(VERSION 3.24)
project(lugaru-macos-deps NONE)

include(ExternalProject)

set(DEPS_ARCHITECTURES "x86_64;arm64" CACHE STRING "Architectures to build")
set(DEPS_DEPLOYMENT_TARGET "11.0" CACHE STRING "Minimum macOS version")
set(DEPS_PREFIX "${CMAKE_BINARY_DIR}/prefix")

string(REPLACE ";" "|" DEPS_ARCHITECTURES_ESCAPED "${DEPS_ARCHITECTURES}")

function(add_dep name url sha256 license)
    cmake_parse_arguments(DEP "" "" "OPTIONS;DEPENDS" ${ARGN})
    ExternalProject_Add(${name}
        URL ${url}
        URL_HASH SHA256=${sha256}
        DOWNLOAD_EXTRACT_TIMESTAMP OFF
        DEPENDS ${DEP_DEPENDS}
        LIST_SEPARATOR |
        CMAKE_ARGS
            -DCMAKE_BUILD_TYPE=Release
            -DCMAKE_INSTALL_PREFIX=${DEPS_PREFIX}
            -DCMAKE_INSTALL_LIBDIR=lib
            -DCMAKE_PREFIX_PATH=${DEPS_PREFIX}
            "-DCMAKE_IGNORE_PREFIX_PATH=/opt/homebrew|/usr/local"
            "-DCMAKE_OSX_ARCHITECTURES=${DEPS_ARCHITECTURES_ESCAPED}"
            -DCMAKE_OSX_DEPLOYMENT_TARGET=${DEPS_DEPLOYMENT_TARGET}
            -DCMAKE_POLICY_VERSION_MINIMUM=3.5
            -DBUILD_SHARED_LIBS=OFF
            ${DEP_OPTIONS}
        BUILD_COMMAND ${CMAKE_COMMAND} --build <BINARY_DIR> --config Release --parallel
    )
    ExternalProject_Add_Step(${name} license
        COMMAND ${CMAKE_COMMAND} -E make_directory ${DEPS_PREFIX}/licenses
        COMMAND ${CMAKE_COMMAND} -E copy <SOURCE_DIR>/${license} ${DEPS_PREFIX}/licenses/${name}.txt
        DEPENDEES install
    )
endfunction()

add_dep(SDL2
    https://github.com/libsdl-org/SDL/releases/download/release-2.32.10/SDL2-2.32.10.tar.gz
    5f5993c530f084535c65a6879e9b26ad441169b3e25d789d83287040a9ca5165
    LICENSE.txt
    OPTIONS -DSDL_SHARED=OFF -DSDL_STATIC=ON -DSDL_TEST=OFF
)

add_dep(libpng
    https://github.com/pnggroup/libpng/archive/refs/tags/v1.6.59.tar.gz
    2540302a1844ad2b2b501977abecfa850f265f97b78f065a712ab4074a89f5b5
    LICENSE
    # SIMD breaks universal builds
    OPTIONS -DPNG_SHARED=OFF -DPNG_STATIC=ON -DPNG_FRAMEWORK=OFF -DPNG_TESTS=OFF -DPNG_TOOLS=OFF
            -DPNG_HARDWARE_OPTIMIZATIONS=OFF
            -DCMAKE_C_FLAGS=-DPNG_ARM_NEON_OPT=0
)

add_dep(libjpeg-turbo
    https://github.com/libjpeg-turbo/libjpeg-turbo/releases/download/3.2.2/libjpeg-turbo-3.2.2.tar.gz
    6d47c2b56790451c118a7a5d6a905c7a0f0ca51ba7adeaf5321f576d95ed385a
    LICENSE.md
    # SIMD breaks universal builds
    OPTIONS -DENABLE_SHARED=OFF -DENABLE_STATIC=ON -DWITH_SIMD=OFF -DWITH_TURBOJPEG=OFF
)

add_dep(libogg
    https://github.com/xiph/ogg/releases/download/v1.3.6/libogg-1.3.6.tar.gz
    83e6704730683d004d20e21b8f7f55dcb3383cdf84c0daedf30bde175f774638
    COPYING
    OPTIONS -DBUILD_TESTING=OFF -DINSTALL_DOCS=OFF
)

add_dep(libvorbis
    https://github.com/xiph/vorbis/releases/download/v1.3.7/libvorbis-1.3.7.tar.gz
    0e982409a9c3fc82ee06e08205b1355e5c6aa4c36bca58146ef399621b0ce5ab
    COPYING
    DEPENDS libogg
)

add_dep(jsoncpp
    https://github.com/open-source-parsers/jsoncpp/archive/refs/tags/1.9.8.tar.gz
    51828cf3574281d2b79ec2a1c56a9e4c20cc1103711321ea96384cffb8d2d904
    LICENSE
    OPTIONS -DBUILD_STATIC_LIBS=ON -DBUILD_OBJECT_LIBS=OFF -DJSONCPP_WITH_TESTS=OFF
            -DJSONCPP_WITH_POST_BUILD_UNITTEST=OFF
)
