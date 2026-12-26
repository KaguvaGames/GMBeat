# =============================================================================
# third_party:
#  - kissfft (BSD-3-Clause, kissfft/COPYING): the FFT. Its own twiddle factors are replaced at start-up by GMBeat's (src/core/bt_fft.cpp)
#  - miniaudio 0.11 (public domain or MIT-0, miniaudio/LICENSE): WAV, FLAC and MP3 decoders, compiled inside src/core/bt_decode.cpp
#    with none of its names visible outside, and without its SIMD paths
#  - stb_vorbis 1.25 (public domain or MIT, end of stb_vorbis/stb_vorbis.c): OGG Vorbis, also inside bt_decode.cpp, with
#    GMBeat's sin, cos, exp, log and pow
# kissfft is an OBJECT library whose objects go straight into our library (EXT_MAIN_TARGET): static libraries (iOS) do not
# absorb the static libraries they link.
# =============================================================================
enable_language(C)
set(TP "${CMAKE_CURRENT_LIST_DIR}")
if(NOT EXT_MAIN_TARGET)
  set(EXT_MAIN_TARGET "${PROJECT_NAME}")
endif()

add_library(tp_kissfft OBJECT "${TP}/kissfft/kiss_fft.c")
set_target_properties(tp_kissfft PROPERTIES POSITION_INDEPENDENT_CODE ON C_VISIBILITY_PRESET hidden)
target_include_directories(tp_kissfft PRIVATE "${TP}/kissfft")
if(MSVC)
  file(TO_NATIVE_PATH "${TP}/" _TP_TRIM)
  string(REGEX REPLACE "[\\\\]*$" "" _TP_TRIM "${_TP_TRIM}")
  target_compile_options(tp_kissfft PRIVATE /W0 /O2 /fp:precise "/d1trimfile:${_TP_TRIM}\\")
else()
  target_compile_options(tp_kissfft PRIVATE -w -O2 -ffp-contract=off -fno-fast-math "-ffile-prefix-map=${TP}=third_party")
endif()
target_sources(${EXT_MAIN_TARGET} PRIVATE $<TARGET_OBJECTS:tp_kissfft>)
target_include_directories(${EXT_MAIN_TARGET} SYSTEM PRIVATE "${TP}/kissfft" "${TP}/miniaudio" "${TP}/stb_vorbis")

find_package(Threads)
if(Threads_FOUND)
  target_link_libraries(${EXT_MAIN_TARGET} PRIVATE Threads::Threads)
endif()
if(ANDROID)
  target_link_libraries(${EXT_MAIN_TARGET} PRIVATE log m)
  target_link_options(${EXT_MAIN_TARGET} PRIVATE -Wl,-z,defs -Wl,--gc-sections)
elseif(NOT APPLE AND NOT WIN32)
  target_link_libraries(${EXT_MAIN_TARGET} PRIVATE m)
  target_link_options(${EXT_MAIN_TARGET} PRIVATE -Wl,-z,defs -Wl,--gc-sections)
endif()
