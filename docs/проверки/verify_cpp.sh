set -euo pipefail
base=/mnt/c/Users/schet/AppData/Local/Temp/lr3_repair_20261126
project=$base/source/lw3/cpp
export LD_LIBRARY_PATH=$base/deps/root/usr/lib/x86_64-linux-gnu
export PYTHONPATH=$base/deps/root/usr/lib/python3/dist-packages
cmake --build $base/build-cpp -j 4 2>&1 | tee $base/build-cpp.log
ctest --test-dir $base/build-cpp --output-on-failure 2>&1 | tee $base/ctest.log
$base/build-cpp/tests_boost --report_level=short 2>&1 | tee $base/boost.log
$base/build-cpp/tests_gtest 2>&1 | tee $base/gtest.log
$base/build-cpp/tests_catch2 2>&1 | tee $base/catch2.log
cd $base
$base/build-cpp/lab3_demo data-cpp | tee $base/demo-cpp.log
mkdir -p $project/coverage
python3 -m gcovr -r $project $base/build-cpp --filter src/ --filter include/ --html $project/coverage/index.html --html-title 'ЛР3 Покрытие C++' --json-summary $project/coverage/summary.json --txt $project/coverage/summary.txt --print-summary 2>&1 | tee $base/cpp-coverage.log
cmake -S $project -B $base/build-release -DCMAKE_BUILD_TYPE=Release -DCMAKE_PREFIX_PATH=$base/deps/root/usr -DLAB3_TESTS=OFF -DLAB3_COVERAGE=OFF
cmake --build $base/build-release -j 4
$base/build-release/bench --benchmark_min_time=0.02s --benchmark_filter='BM_(ArrayPushBack|ArrayInsertFront|SinglyListPushFront|RBTreeInsert)' 2>&1 | tee $base/bench-cpp.log
