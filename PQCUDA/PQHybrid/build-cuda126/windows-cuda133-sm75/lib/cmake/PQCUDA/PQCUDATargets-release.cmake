#----------------------------------------------------------------
# Generated CMake target import file for configuration "Release".
#----------------------------------------------------------------

# Commands may need to know the format version.
set(CMAKE_IMPORT_FILE_VERSION 1)

# Import target "PQCUDA::pqcuda" for configuration "Release"
set_property(TARGET PQCUDA::pqcuda APPEND PROPERTY IMPORTED_CONFIGURATIONS RELEASE)
set_target_properties(PQCUDA::pqcuda PROPERTIES
  IMPORTED_IMPLIB_RELEASE "${_IMPORT_PREFIX}/lib/pqcuda.lib"
  IMPORTED_LOCATION_RELEASE "${_IMPORT_PREFIX}/bin/pqcuda.dll"
  )

list(APPEND _cmake_import_check_targets PQCUDA::pqcuda )
list(APPEND _cmake_import_check_files_for_PQCUDA::pqcuda "${_IMPORT_PREFIX}/lib/pqcuda.lib" "${_IMPORT_PREFIX}/bin/pqcuda.dll" )

# Import target "PQCUDA::pqcuda_static" for configuration "Release"
set_property(TARGET PQCUDA::pqcuda_static APPEND PROPERTY IMPORTED_CONFIGURATIONS RELEASE)
set_target_properties(PQCUDA::pqcuda_static PROPERTIES
  IMPORTED_LINK_INTERFACE_LANGUAGES_RELEASE "C;CUDA;CXX"
  IMPORTED_LOCATION_RELEASE "${_IMPORT_PREFIX}/lib/pqcuda_static.lib"
  )

list(APPEND _cmake_import_check_targets PQCUDA::pqcuda_static )
list(APPEND _cmake_import_check_files_for_PQCUDA::pqcuda_static "${_IMPORT_PREFIX}/lib/pqcuda_static.lib" )

# Import target "PQCUDA::kyber_gpu" for configuration "Release"
set_property(TARGET PQCUDA::kyber_gpu APPEND PROPERTY IMPORTED_CONFIGURATIONS RELEASE)
set_target_properties(PQCUDA::kyber_gpu PROPERTIES
  IMPORTED_LINK_INTERFACE_LANGUAGES_RELEASE "CUDA"
  IMPORTED_LOCATION_RELEASE "${_IMPORT_PREFIX}/lib/kyber_gpu.lib"
  )

list(APPEND _cmake_import_check_targets PQCUDA::kyber_gpu )
list(APPEND _cmake_import_check_files_for_PQCUDA::kyber_gpu "${_IMPORT_PREFIX}/lib/kyber_gpu.lib" )

# Import target "PQCUDA::cuDilithium2" for configuration "Release"
set_property(TARGET PQCUDA::cuDilithium2 APPEND PROPERTY IMPORTED_CONFIGURATIONS RELEASE)
set_target_properties(PQCUDA::cuDilithium2 PROPERTIES
  IMPORTED_LINK_INTERFACE_LANGUAGES_RELEASE "CUDA"
  IMPORTED_LOCATION_RELEASE "${_IMPORT_PREFIX}/lib/cuDilithium2.lib"
  )

list(APPEND _cmake_import_check_targets PQCUDA::cuDilithium2 )
list(APPEND _cmake_import_check_files_for_PQCUDA::cuDilithium2 "${_IMPORT_PREFIX}/lib/cuDilithium2.lib" )

# Import target "PQCUDA::cuDilithium3" for configuration "Release"
set_property(TARGET PQCUDA::cuDilithium3 APPEND PROPERTY IMPORTED_CONFIGURATIONS RELEASE)
set_target_properties(PQCUDA::cuDilithium3 PROPERTIES
  IMPORTED_LINK_INTERFACE_LANGUAGES_RELEASE "CUDA"
  IMPORTED_LOCATION_RELEASE "${_IMPORT_PREFIX}/lib/cuDilithium3.lib"
  )

list(APPEND _cmake_import_check_targets PQCUDA::cuDilithium3 )
list(APPEND _cmake_import_check_files_for_PQCUDA::cuDilithium3 "${_IMPORT_PREFIX}/lib/cuDilithium3.lib" )

# Import target "PQCUDA::cuDilithium5" for configuration "Release"
set_property(TARGET PQCUDA::cuDilithium5 APPEND PROPERTY IMPORTED_CONFIGURATIONS RELEASE)
set_target_properties(PQCUDA::cuDilithium5 PROPERTIES
  IMPORTED_LINK_INTERFACE_LANGUAGES_RELEASE "CUDA"
  IMPORTED_LOCATION_RELEASE "${_IMPORT_PREFIX}/lib/cuDilithium5.lib"
  )

list(APPEND _cmake_import_check_targets PQCUDA::cuDilithium5 )
list(APPEND _cmake_import_check_files_for_PQCUDA::cuDilithium5 "${_IMPORT_PREFIX}/lib/cuDilithium5.lib" )

# Import target "PQCUDA::fips202" for configuration "Release"
set_property(TARGET PQCUDA::fips202 APPEND PROPERTY IMPORTED_CONFIGURATIONS RELEASE)
set_target_properties(PQCUDA::fips202 PROPERTIES
  IMPORTED_LINK_INTERFACE_LANGUAGES_RELEASE "C;CUDA"
  IMPORTED_LOCATION_RELEASE "${_IMPORT_PREFIX}/lib/fips202.lib"
  )

list(APPEND _cmake_import_check_targets PQCUDA::fips202 )
list(APPEND _cmake_import_check_files_for_PQCUDA::fips202 "${_IMPORT_PREFIX}/lib/fips202.lib" )

# Commands beyond this point should not need to know the version.
set(CMAKE_IMPORT_FILE_VERSION)
