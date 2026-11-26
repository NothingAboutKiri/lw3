set -euo pipefail
base=/mnt/c/Users/schet/AppData/Local/Temp/lr3_repair_20261126
export LD_LIBRARY_PATH=$base/deps/root/usr/lib/x86_64-linux-gnu
export PYTHONPATH=$base/deps/root/usr/lib/python3/dist-packages
cmake --build $base/build-cpp -j 4 2>&1 | tee $base/build-cpp.log
find $base/build-cpp -name '*.gcda' -delete
ctest --test-dir $base/build-cpp --output-on-failure 2>&1 | tee $base/ctest.log
$base/build-cpp/tests_boost --report_level=short 2>&1 | tee $base/boost.log
$base/build-cpp/tests_gtest 2>&1 | tee $base/gtest.log
$base/build-cpp/tests_catch2 2>&1 | tee $base/catch2.log
cd $base
$base/build-cpp/lab3_demo data-cpp > $base/demo-cpp.log
cd $base/source/lw3/cpp
python3 -m gcovr -r . $base/build-cpp --filter src/ --filter include/ --html coverage/index.html --html-title 'ЛР3 Покрытие C++' --json-summary coverage/summary.json --txt coverage/summary.txt --print-summary 2>&1 | tee $base/cpp-coverage.log
$base/deps/root/usr/lib/llvm-18/bin/clang-tidy -p $base/build-cpp src/*.cpp main.cpp --extra-arg=-isystem/usr/lib/gcc/x86_64-linux-gnu/13/include > $base/clang-tidy.log 2>&1
printf '\nclang-tidy exit status: 0\n' >> $base/clang-tidy.log
