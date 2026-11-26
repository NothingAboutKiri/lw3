set -euo pipefail
base=/mnt/c/Users/schet/AppData/Local/Temp/lr3_repair_20261126
project=$base/source/lw3/cpp
export LD_LIBRARY_PATH=$base/deps/root/usr/lib/x86_64-linux-gnu
export PYTHONPATH=$base/deps/root/usr/lib/python3/dist-packages
cd $project
python3 -m gcovr -r . $base/build-cpp --filter src/ --filter include/ --html coverage/index.html --html-title 'ЛР3 Покрытие C++' --json-summary coverage/summary.json --txt coverage/summary.txt --print-summary 2>&1 | tee $base/cpp-coverage.log
set +e
$base/deps/root/usr/lib/llvm-18/bin/clang-tidy -p $base/build-cpp src/*.cpp main.cpp --extra-arg=-isystem/usr/lib/gcc/x86_64-linux-gnu/13/include > $base/clang-tidy.log 2>&1
result=$?
printf '\nclang-tidy exit status: %s\n' "$result" >> $base/clang-tidy.log
exit $result
