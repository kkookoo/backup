# PQCUDA: Linux / Windows 라이브러리 빌드

Kyber1024와 Dilithium-2/3/5의 C API를 공유·정적 라이브러리로 제공합니다.
공개 헤더는 `include/pqcuda.h`입니다.

| 플랫폼 | 공유 라이브러리 | 정적 라이브러리 |
| --- | --- | --- |
| Linux | `libpqcuda.so` | `libpqcuda.a` |
| Windows x64 / MSVC | `pqcuda.dll` + `pqcuda.lib` | `pqcuda_static.lib` |

Windows의 `pqcuda.lib`는 DLL 연결용 import library입니다.
정적 링크에는 `pqcuda_static.lib`를 사용합니다.

## 소스 배치

저장소 전체를 내려받고 다음 상대 경로를 유지합니다.

```text
PQCUDA/
  PQHybrid/
  ML-DSA/cuDilithium/
  ML-KEM/Kyber1024/Kyber_GPU_Batched/
```

## Windows 빌드

필요한 도구는 CMake 3.20 이상, Ninja, CUDA Toolkit,
해당 CUDA 버전이 지원하는 Visual Studio의 MSVC x64 C++ 빌드 도구와 Windows SDK입니다.
Visual Studio 설치 시 C++용 CMake 도구를 선택하면 CMake와 Ninja도 설치됩니다.
선택한 Visual Studio의 **x64 Native Tools Command Prompt**에서 실행합니다.
소스와 빌드 폴더는 `C:\work\PQCUDA`처럼 Windows 로컬 디스크에 둡니다.

현재 GTX 1070의 compute capability는 6.1입니다. 이 GPU용으로 빌드하려면
Windows CUDA 12.6과 그 버전이 지원하는 MSVC 193x 도구 집합(Visual Studio 2022)을 사용합니다.
CUDA 13.x에서는 Pascal(sm_61)용 오프라인 컴파일이 제거되었으므로
GTX 1070용 바이너리를 만들 수 없습니다.

```bat
cd C:\work\PQCUDA\PQHybrid
set "CUDACXX=C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v12.6\bin\nvcc.exe"
cmake -S . -B build-windows -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_CUDA_ARCHITECTURES=61
cmake --build build-windows --parallel 4
ctest --test-dir build-windows --output-on-failure
cmake --install build-windows --prefix dist/windows
```

다른 GPU에서는 `61`을 대상 GPU에 맞는 값으로 바꿉니다.
여러 GPU를 지원하려면 해당 Toolkit에서 지원하는 값들을 세미콜론으로 지정합니다
(예: `"-DCMAKE_CUDA_ARCHITECTURES=75;86;89"`).
CUDA나 컴파일러를 바꿀 때는 새 빌드 폴더를 사용합니다.
Visual Studio 생성기를 사용하는 경우에는 빌드·설치에 `--config Release`,
CTest에 `-C Release`를 추가합니다.

설치 결과:

```text
dist/windows/
  bin/pqcuda.dll
  bin/pqcuda_test.exe
  bin/pqcuda_test_static.exe
  lib/pqcuda.lib
  lib/pqcuda_static.lib
  lib/kyber_gpu.lib
  lib/cuDilithium2.lib
  lib/cuDilithium3.lib
  lib/cuDilithium5.lib
  lib/fips202.lib
  lib/cmake/PQCUDA/...
  include/pqcuda.h
```

실행할 때는 호환되는 NVIDIA 드라이버와 빌드에 사용한 CUDA의 런타임 DLL이 필요합니다.
개발 PC에서는 해당 CUDA의 `bin` 폴더를 `PATH`에 추가하고 실행합니다.
MSVC 런타임은 CMake 기본값인 Release `/MD`, Debug `/MDd`를 사용합니다.
정적 PQCUDA 라이브러리를 선택해도 CUDA·MSVC 런타임까지 모두 정적 링크되는 것은 아닙니다.

```bat
set "PATH=C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v12.6\bin;%PATH%"
dist\windows\bin\pqcuda_test.exe
```

## 다른 CMake 프로젝트에서 사용

설치 폴더 전체를 유지하고 `CMAKE_PREFIX_PATH`로 지정합니다.
정적 라이브러리는 CUDA device link와 내부 라이브러리가 필요하므로
다음과 같이 CMake의 제공 타깃으로 연결합니다.

```cmake
cmake_minimum_required(VERSION 3.20)
project(MyApp LANGUAGES C CXX CUDA)
find_package(PQCUDA CONFIG REQUIRED)
add_executable(my_app main.c)
target_link_libraries(my_app PRIVATE PQCUDA::pqcuda)
# 정적 링크를 선택하려면 위 타깃을 PQCUDA::pqcuda_static으로 변경합니다.
set_target_properties(my_app PROPERTIES
    LINKER_LANGUAGE CXX
    CUDA_RESOLVE_DEVICE_SYMBOLS ON)
```

```bat
cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_CUDA_ARCHITECTURES=61 -DCMAKE_PREFIX_PATH=C:/work/PQCUDA/PQHybrid/dist/windows
cmake --build build
```

DLL 사용 시 `pqcuda.dll`을 실행 파일 옆에 놓거나 DLL이 있는 폴더를 `PATH`에 추가합니다.
CMake 타깃은 정적 링크용 `PQCUDA_STATIC` 정의와 의존 라이브러리를 자동으로 전달합니다.
직접 MSVC 프로젝트에 연결하는 경우 정적 링크에는 `PQCUDA_STATIC`을 정의하고,
위 내부 `.lib`들과 CUDA device link, CUDA 및 `bcrypt.lib` 등의 링크 의존성도 구성해야 합니다.
`PQCUDA_BUILD_SHARED`는 DLL 자체를 빌드할 때만 사용하는 정의입니다.

## Linux 빌드

```sh
cmake -S . -B build-cuda126 -DCMAKE_CUDA_COMPILER=/usr/local/cuda-12.6/bin/nvcc -DCMAKE_CUDA_ARCHITECTURES=61 -DCMAKE_BUILD_TYPE=Release
cmake --build build-cuda126 --parallel 4
ctest --test-dir build-cuda126 --output-on-failure
./build-cuda126/pqcuda_test
```

`ctest`는 GPU 없이 긴 줄 입력, EOF/CRLF 처리, OS 난수 생성, 단조 시계를 검사합니다.
실제 GPU 키 생성·캡슐화·서명 동작은 대상 GPU에서 별도로 확인해야 합니다.

## 검증한 환경

- Linux: GCC 13.3 / CUDA 12.6 / sm_61. 공유·정적 빌드와 설치 패키지의 C 링크,
  플랫폼 테스트를 통과했습니다. GTX 1070에서 Kyber1024 및 Dilithium-2/3/5 연산도 확인했습니다.
- Windows: MSVC 19.51 / CUDA 13.3 / sm_75. DLL·정적 LIB 빌드, 공개 API 29개 export,
  설치 패키지의 공유·정적 C 링크, CLI 메뉴, 플랫폼 테스트를 통과했습니다.
  이 sm_75 검증용 바이너리는 GTX 1070에서 실행할 수 없으며 Windows GPU 연산은 검증하지 않았습니다.

참고: [CUDA 12.6 Windows 지원 도구](https://docs.nvidia.com/cuda/archive/12.6.2/cuda-installation-guide-microsoft-windows/index.html),
[CUDA 13.0 릴리스 노트](https://docs.nvidia.com/cuda/archive/13.0.1/cuda-toolkit-release-notes/index.html),
[Windows 난수 API](https://learn.microsoft.com/en-us/windows/win32/api/bcrypt/nf-bcrypt-bcryptgenrandom),
[Windows 고해상도 시계](https://learn.microsoft.com/en-us/windows/win32/sysinfo/acquiring-high-resolution-time-stamps).
