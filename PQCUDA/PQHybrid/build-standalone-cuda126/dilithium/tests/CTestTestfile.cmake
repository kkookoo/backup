# CMake generated Testfile for 
# Source directory: /home/junekoo/PQCUDA/ML-DSA/cuDilithium/tests
# Build directory: /home/junekoo/PQCUDA/PQHybrid/build-standalone-cuda126/dilithium/tests
# 
# This file includes the relevant testing commands required for 
# testing this directory and lists subdirectories to be tested as well.
add_test([=[test_cuDilithium2]=] "sh" "-c" "\"/home/junekoo/PQCUDA/PQHybrid/build-standalone-cuda126/dilithium/bin/test_cuDilithium2\" && echo \"a0835b0f41084881409e42866012996d2bf72fb8694535f190b2a2bfaf271660 tvecs2\" | sha256sum --check")
set_tests_properties([=[test_cuDilithium2]=] PROPERTIES  _BACKTRACE_TRIPLES "/home/junekoo/PQCUDA/ML-DSA/cuDilithium/tests/CMakeLists.txt;21;add_test;/home/junekoo/PQCUDA/ML-DSA/cuDilithium/tests/CMakeLists.txt;0;")
add_test([=[test_cuDilithium3]=] "sh" "-c" "\"/home/junekoo/PQCUDA/PQHybrid/build-standalone-cuda126/dilithium/bin/test_cuDilithium3\" && echo \"98c70f95be840482fd656b264a559fa770c0e693629d019504b42c8229bab123 tvecs3\" | sha256sum --check")
set_tests_properties([=[test_cuDilithium3]=] PROPERTIES  _BACKTRACE_TRIPLES "/home/junekoo/PQCUDA/ML-DSA/cuDilithium/tests/CMakeLists.txt;22;add_test;/home/junekoo/PQCUDA/ML-DSA/cuDilithium/tests/CMakeLists.txt;0;")
add_test([=[test_cuDilithium5]=] "sh" "-c" "\"/home/junekoo/PQCUDA/PQHybrid/build-standalone-cuda126/dilithium/bin/test_cuDilithium5\" && echo \"d702f8ae15b5d9f0234120a3a073e617f7aebc9d52df0beae7bb47e14a17c1d3 tvecs5\" | sha256sum --check")
set_tests_properties([=[test_cuDilithium5]=] PROPERTIES  _BACKTRACE_TRIPLES "/home/junekoo/PQCUDA/ML-DSA/cuDilithium/tests/CMakeLists.txt;23;add_test;/home/junekoo/PQCUDA/ML-DSA/cuDilithium/tests/CMakeLists.txt;0;")
