#----------------------------------------------------------------
# Generated CMake target import file for configuration "Release".
#----------------------------------------------------------------

# Commands may need to know the format version.
set(CMAKE_IMPORT_FILE_VERSION 1)

# Import target "PQCUDA::pqcuda" for configuration "Release"
set_property(TARGET PQCUDA::pqcuda APPEND PROPERTY IMPORTED_CONFIGURATIONS RELEASE)
set_target_properties(PQCUDA::pqcuda PROPERTIES
  IMPORTED_LOCATION_RELEASE "${_IMPORT_PREFIX}/lib/libpqcuda.so"
  IMPORTED_SONAME_RELEASE "libpqcuda.so"
  )

list(APPEND _cmake_import_check_targets PQCUDA::pqcuda )
list(APPEND _cmake_import_check_files_for_PQCUDA::pqcuda "${_IMPORT_PREFIX}/lib/libpqcuda.so" )

# Import target "PQCUDA::pqcuda_static" for configuration "Release"
set_property(TARGET PQCUDA::pqcuda_static APPEND PROPERTY IMPORTED_CONFIGURATIONS RELEASE)
set_target_properties(PQCUDA::pqcuda_static PROPERTIES
  IMPORTED_LINK_INTERFACE_LANGUAGES_RELEASE "CUDA;CXX"
  IMPORTED_LOCATION_RELEASE "${_IMPORT_PREFIX}/lib/libpqcuda.a"
  )

list(APPEND _cmake_import_check_targets PQCUDA::pqcuda_static )
list(APPEND _cmake_import_check_files_for_PQCUDA::pqcuda_static "${_IMPORT_PREFIX}/lib/libpqcuda.a" )

# Import target "PQCUDA::kyber_gpu" for configuration "Release"
set_property(TARGET PQCUDA::kyber_gpu APPEND PROPERTY IMPORTED_CONFIGURATIONS RELEASE)
set_target_properties(PQCUDA::kyber_gpu PROPERTIES
  IMPORTED_LINK_INTERFACE_LANGUAGES_RELEASE "CUDA"
  IMPORTED_LOCATION_RELEASE "${_IMPORT_PREFIX}/lib/libkyber_gpu.a"
  )

list(APPEND _cmake_import_check_targets PQCUDA::kyber_gpu )
list(APPEND _cmake_import_check_files_for_PQCUDA::kyber_gpu "${_IMPORT_PREFIX}/lib/libkyber_gpu.a" )

# Import target "PQCUDA::cuDilithium2" for configuration "Release"
set_property(TARGET PQCUDA::cuDilithium2 APPEND PROPERTY IMPORTED_CONFIGURATIONS RELEASE)
set_target_properties(PQCUDA::cuDilithium2 PROPERTIES
  IMPORTED_LINK_INTERFACE_LANGUAGES_RELEASE "CUDA"
  IMPORTED_LOCATION_RELEASE "${_IMPORT_PREFIX}/lib/libcuDilithium2.a"
  )

list(APPEND _cmake_import_check_targets PQCUDA::cuDilithium2 )
list(APPEND _cmake_import_check_files_for_PQCUDA::cuDilithium2 "${_IMPORT_PREFIX}/lib/libcuDilithium2.a" )

# Import target "PQCUDA::cuDilithium3" for configuration "Release"
set_property(TARGET PQCUDA::cuDilithium3 APPEND PROPERTY IMPORTED_CONFIGURATIONS RELEASE)
set_target_properties(PQCUDA::cuDilithium3 PROPERTIES
  IMPORTED_LINK_INTERFACE_LANGUAGES_RELEASE "CUDA"
  IMPORTED_LOCATION_RELEASE "${_IMPORT_PREFIX}/lib/libcuDilithium3.a"
  )

list(APPEND _cmake_import_check_targets PQCUDA::cuDilithium3 )
list(APPEND _cmake_import_check_files_for_PQCUDA::cuDilithium3 "${_IMPORT_PREFIX}/lib/libcuDilithium3.a" )

# Import target "PQCUDA::cuDilithium5" for configuration "Release"
set_property(TARGET PQCUDA::cuDilithium5 APPEND PROPERTY IMPORTED_CONFIGURATIONS RELEASE)
set_target_properties(PQCUDA::cuDilithium5 PROPERTIES
  IMPORTED_LINK_INTERFACE_LANGUAGES_RELEASE "CUDA"
  IMPORTED_LOCATION_RELEASE "${_IMPORT_PREFIX}/lib/libcuDilithium5.a"
  )

list(APPEND _cmake_import_check_targets PQCUDA::cuDilithium5 )
list(APPEND _cmake_import_check_files_for_PQCUDA::cuDilithium5 "${_IMPORT_PREFIX}/lib/libcuDilithium5.a" )

# Import target "PQCUDA::pqcuda_fips202_cpu" for configuration "Release"
set_property(TARGET PQCUDA::pqcuda_fips202_cpu APPEND PROPERTY IMPORTED_CONFIGURATIONS RELEASE)
set_target_properties(PQCUDA::pqcuda_fips202_cpu PROPERTIES
  IMPORTED_LINK_INTERFACE_LANGUAGES_RELEASE "C"
  IMPORTED_LOCATION_RELEASE "${_IMPORT_PREFIX}/lib/libpqcuda_fips202_cpu.a"
  )

list(APPEND _cmake_import_check_targets PQCUDA::pqcuda_fips202_cpu )
list(APPEND _cmake_import_check_files_for_PQCUDA::pqcuda_fips202_cpu "${_IMPORT_PREFIX}/lib/libpqcuda_fips202_cpu.a" )

# Import target "PQCUDA::pqcuda_fips202_cuda_thread" for configuration "Release"
set_property(TARGET PQCUDA::pqcuda_fips202_cuda_thread APPEND PROPERTY IMPORTED_CONFIGURATIONS RELEASE)
set_target_properties(PQCUDA::pqcuda_fips202_cuda_thread PROPERTIES
  IMPORTED_LINK_INTERFACE_LANGUAGES_RELEASE "CUDA"
  IMPORTED_LOCATION_RELEASE "${_IMPORT_PREFIX}/lib/libpqcuda_fips202_cuda_thread.a"
  )

list(APPEND _cmake_import_check_targets PQCUDA::pqcuda_fips202_cuda_thread )
list(APPEND _cmake_import_check_files_for_PQCUDA::pqcuda_fips202_cuda_thread "${_IMPORT_PREFIX}/lib/libpqcuda_fips202_cuda_thread.a" )

# Import target "PQCUDA::pqcuda_fips202_cuda_warp" for configuration "Release"
set_property(TARGET PQCUDA::pqcuda_fips202_cuda_warp APPEND PROPERTY IMPORTED_CONFIGURATIONS RELEASE)
set_target_properties(PQCUDA::pqcuda_fips202_cuda_warp PROPERTIES
  IMPORTED_LINK_INTERFACE_LANGUAGES_RELEASE "CUDA"
  IMPORTED_LOCATION_RELEASE "${_IMPORT_PREFIX}/lib/libpqcuda_fips202_cuda_warp.a"
  )

list(APPEND _cmake_import_check_targets PQCUDA::pqcuda_fips202_cuda_warp )
list(APPEND _cmake_import_check_files_for_PQCUDA::pqcuda_fips202_cuda_warp "${_IMPORT_PREFIX}/lib/libpqcuda_fips202_cuda_warp.a" )

# Import target "PQCUDA::pqcuda_random" for configuration "Release"
set_property(TARGET PQCUDA::pqcuda_random APPEND PROPERTY IMPORTED_CONFIGURATIONS RELEASE)
set_target_properties(PQCUDA::pqcuda_random PROPERTIES
  IMPORTED_LINK_INTERFACE_LANGUAGES_RELEASE "C"
  IMPORTED_LOCATION_RELEASE "${_IMPORT_PREFIX}/lib/libpqcuda_random.a"
  )

list(APPEND _cmake_import_check_targets PQCUDA::pqcuda_random )
list(APPEND _cmake_import_check_files_for_PQCUDA::pqcuda_random "${_IMPORT_PREFIX}/lib/libpqcuda_random.a" )

# Commands beyond this point should not need to know the version.
set(CMAKE_IMPORT_FILE_VERSION)
