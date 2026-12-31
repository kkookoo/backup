# CMake generated Testfile for 
# Source directory: /home/junekoo/PQCUDA/PQHybrid
# Build directory: /home/junekoo/PQCUDA/PQHybrid/build-mlkem-cuda126
# 
# This file includes the relevant testing commands required for 
# testing this directory and lists subdirectories to be tested as well.
add_test([=[mlkem_cli_pqcuda_test]=] "/usr/bin/python3" "/home/junekoo/PQCUDA/PQHybrid/tests/mlkem_cli_test.py" "/home/junekoo/PQCUDA/PQHybrid/build-mlkem-cuda126/pqcuda_test" "/home/junekoo/PQCUDA/PQHybrid/tests/acvp/mlkem1024.txt")
set_tests_properties([=[mlkem_cli_pqcuda_test]=] PROPERTIES  _BACKTRACE_TRIPLES "/home/junekoo/PQCUDA/PQHybrid/CMakeLists.txt;207;add_test;/home/junekoo/PQCUDA/PQHybrid/CMakeLists.txt;0;")
add_test([=[mlkem_cli_pqcuda_test_static]=] "/usr/bin/python3" "/home/junekoo/PQCUDA/PQHybrid/tests/mlkem_cli_test.py" "/home/junekoo/PQCUDA/PQHybrid/build-mlkem-cuda126/pqcuda_test_static" "/home/junekoo/PQCUDA/PQHybrid/tests/acvp/mlkem1024.txt")
set_tests_properties([=[mlkem_cli_pqcuda_test_static]=] PROPERTIES  _BACKTRACE_TRIPLES "/home/junekoo/PQCUDA/PQHybrid/CMakeLists.txt;207;add_test;/home/junekoo/PQCUDA/PQHybrid/CMakeLists.txt;0;")
add_test([=[mlkem_keygen_json_v1_1_0_41]=] "/usr/bin/python3" "/home/junekoo/PQCUDA/PQHybrid/tests/mlkem_keygen_json_test.py" "--driver" "/home/junekoo/PQCUDA/PQHybrid/build-mlkem-cuda126/pqcuda_mlkem_keygen_driver" "--vectors" "/home/junekoo/PQCUDA/PQHybrid/tests/acvp/v1.1.0.41/ML-KEM-keyGen-FIPS203")
set_tests_properties([=[mlkem_keygen_json_v1_1_0_41]=] PROPERTIES  SKIP_RETURN_CODE "77" _BACKTRACE_TRIPLES "/home/junekoo/PQCUDA/PQHybrid/CMakeLists.txt;219;add_test;/home/junekoo/PQCUDA/PQHybrid/CMakeLists.txt;0;")
add_test([=[mlkem_encapdecap_json_v1_1_0_41]=] "/usr/bin/python3" "-B" "/home/junekoo/PQCUDA/PQHybrid/tests/mlkem_encapdecap_json_test.py" "--driver" "/home/junekoo/PQCUDA/PQHybrid/build-mlkem-cuda126/pqcuda_mlkem_encapdecap_driver" "--vectors" "/home/junekoo/PQCUDA/PQHybrid/tests/acvp/v1.1.0.41/ML-KEM-encapDecap-FIPS203")
set_tests_properties([=[mlkem_encapdecap_json_v1_1_0_41]=] PROPERTIES  SKIP_RETURN_CODE "77" _BACKTRACE_TRIPLES "/home/junekoo/PQCUDA/PQHybrid/CMakeLists.txt;231;add_test;/home/junekoo/PQCUDA/PQHybrid/CMakeLists.txt;0;")
add_test([=[mlkem_acvp]=] "/home/junekoo/PQCUDA/PQHybrid/build-mlkem-cuda126/pqcuda_mlkem_acvp_test" "/home/junekoo/PQCUDA/PQHybrid/tests/acvp/mlkem1024.txt")
set_tests_properties([=[mlkem_acvp]=] PROPERTIES  SKIP_RETURN_CODE "77" _BACKTRACE_TRIPLES "/home/junekoo/PQCUDA/PQHybrid/CMakeLists.txt;242;add_test;/home/junekoo/PQCUDA/PQHybrid/CMakeLists.txt;0;")
add_test([=[mlkem_support]=] "/home/junekoo/PQCUDA/PQHybrid/build-mlkem-cuda126/pqcuda_mlkem_support_test" "/home/junekoo/PQCUDA/PQHybrid/tests/acvp/mlkem1024.txt")
set_tests_properties([=[mlkem_support]=] PROPERTIES  _BACKTRACE_TRIPLES "/home/junekoo/PQCUDA/PQHybrid/CMakeLists.txt;247;add_test;/home/junekoo/PQCUDA/PQHybrid/CMakeLists.txt;0;")
add_test([=[common_crypto_roundtrip]=] "/home/junekoo/PQCUDA/PQHybrid/build-mlkem-cuda126/pqcuda_common_crypto_roundtrip_test")
set_tests_properties([=[common_crypto_roundtrip]=] PROPERTIES  SKIP_RETURN_CODE "77" _BACKTRACE_TRIPLES "/home/junekoo/PQCUDA/PQHybrid/CMakeLists.txt;250;add_test;/home/junekoo/PQCUDA/PQHybrid/CMakeLists.txt;0;")
add_test([=[fips202_cpu]=] "/home/junekoo/PQCUDA/PQHybrid/build-mlkem-cuda126/pqcuda_fips202_cpu_test")
set_tests_properties([=[fips202_cpu]=] PROPERTIES  _BACKTRACE_TRIPLES "/home/junekoo/PQCUDA/PQHybrid/CMakeLists.txt;254;add_test;/home/junekoo/PQCUDA/PQHybrid/CMakeLists.txt;0;")
add_test([=[fips202_cuda]=] "/home/junekoo/PQCUDA/PQHybrid/build-mlkem-cuda126/pqcuda_fips202_cuda_test")
set_tests_properties([=[fips202_cuda]=] PROPERTIES  SKIP_RETURN_CODE "77" _BACKTRACE_TRIPLES "/home/junekoo/PQCUDA/PQHybrid/CMakeLists.txt;258;add_test;/home/junekoo/PQCUDA/PQHybrid/CMakeLists.txt;0;")
add_test([=[dilithium_launch]=] "/home/junekoo/PQCUDA/PQHybrid/build-mlkem-cuda126/pqcuda_dilithium_launch_test")
set_tests_properties([=[dilithium_launch]=] PROPERTIES  _BACKTRACE_TRIPLES "/home/junekoo/PQCUDA/PQHybrid/CMakeLists.txt;263;add_test;/home/junekoo/PQCUDA/PQHybrid/CMakeLists.txt;0;")
add_test([=[benchmark_policy]=] "/home/junekoo/PQCUDA/PQHybrid/build-mlkem-cuda126/pqcuda_benchmark_policy_test")
set_tests_properties([=[benchmark_policy]=] PROPERTIES  _BACKTRACE_TRIPLES "/home/junekoo/PQCUDA/PQHybrid/CMakeLists.txt;266;add_test;/home/junekoo/PQCUDA/PQHybrid/CMakeLists.txt;0;")
add_test([=[platform]=] "/home/junekoo/PQCUDA/PQHybrid/build-mlkem-cuda126/pqcuda_platform_test")
set_tests_properties([=[platform]=] PROPERTIES  _BACKTRACE_TRIPLES "/home/junekoo/PQCUDA/PQHybrid/CMakeLists.txt;273;add_test;/home/junekoo/PQCUDA/PQHybrid/CMakeLists.txt;0;")
subdirs("common")
subdirs("cuDilithium")
