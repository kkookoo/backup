# CMake generated Testfile for 
# Source directory: /home/junekoo/PQCUDA/PQHybrid
# Build directory: /home/junekoo/PQCUDA/PQHybrid/build-cuda126
# 
# This file includes the relevant testing commands required for 
# testing this directory and lists subdirectories to be tested as well.
add_test([=[kyber_kat]=] "/home/junekoo/PQCUDA/PQHybrid/build-cuda126/pqcuda_kyber_kat_test" "/home/junekoo/PQCUDA/PQHybrid/tests/kat/kyber1024_round2.bin")
set_tests_properties([=[kyber_kat]=] PROPERTIES  SKIP_RETURN_CODE "77" _BACKTRACE_TRIPLES "/home/junekoo/PQCUDA/PQHybrid/CMakeLists.txt;209;add_test;/home/junekoo/PQCUDA/PQHybrid/CMakeLists.txt;0;")
add_test([=[common_crypto_roundtrip]=] "/home/junekoo/PQCUDA/PQHybrid/build-cuda126/pqcuda_common_crypto_roundtrip_test")
set_tests_properties([=[common_crypto_roundtrip]=] PROPERTIES  SKIP_RETURN_CODE "77" _BACKTRACE_TRIPLES "/home/junekoo/PQCUDA/PQHybrid/CMakeLists.txt;213;add_test;/home/junekoo/PQCUDA/PQHybrid/CMakeLists.txt;0;")
add_test([=[fips202_cpu]=] "/home/junekoo/PQCUDA/PQHybrid/build-cuda126/pqcuda_fips202_cpu_test")
set_tests_properties([=[fips202_cpu]=] PROPERTIES  _BACKTRACE_TRIPLES "/home/junekoo/PQCUDA/PQHybrid/CMakeLists.txt;217;add_test;/home/junekoo/PQCUDA/PQHybrid/CMakeLists.txt;0;")
add_test([=[fips202_cuda]=] "/home/junekoo/PQCUDA/PQHybrid/build-cuda126/pqcuda_fips202_cuda_test")
set_tests_properties([=[fips202_cuda]=] PROPERTIES  SKIP_RETURN_CODE "77" _BACKTRACE_TRIPLES "/home/junekoo/PQCUDA/PQHybrid/CMakeLists.txt;221;add_test;/home/junekoo/PQCUDA/PQHybrid/CMakeLists.txt;0;")
add_test([=[dilithium_launch]=] "/home/junekoo/PQCUDA/PQHybrid/build-cuda126/pqcuda_dilithium_launch_test")
set_tests_properties([=[dilithium_launch]=] PROPERTIES  _BACKTRACE_TRIPLES "/home/junekoo/PQCUDA/PQHybrid/CMakeLists.txt;226;add_test;/home/junekoo/PQCUDA/PQHybrid/CMakeLists.txt;0;")
add_test([=[benchmark_policy]=] "/home/junekoo/PQCUDA/PQHybrid/build-cuda126/pqcuda_benchmark_policy_test")
set_tests_properties([=[benchmark_policy]=] PROPERTIES  _BACKTRACE_TRIPLES "/home/junekoo/PQCUDA/PQHybrid/CMakeLists.txt;229;add_test;/home/junekoo/PQCUDA/PQHybrid/CMakeLists.txt;0;")
add_test([=[platform]=] "/home/junekoo/PQCUDA/PQHybrid/build-cuda126/pqcuda_platform_test")
set_tests_properties([=[platform]=] PROPERTIES  _BACKTRACE_TRIPLES "/home/junekoo/PQCUDA/PQHybrid/CMakeLists.txt;236;add_test;/home/junekoo/PQCUDA/PQHybrid/CMakeLists.txt;0;")
subdirs("common")
subdirs("cuDilithium")
