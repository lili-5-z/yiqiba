#!/usr/bin/env bash
# 非 GUI 阶梯压测：10 / 30 / 50 / 100 并发依次各 30 秒（5 秒爬坡），串行执行。
# 用法：bash 测试/run_non_gui.sh   （Windows 可用 Git Bash；也可直接运行 run_non_gui.bat）
set -euo pipefail
cd "$(dirname "$0")"

JMETER_BIN="${JMETER_BIN:-C:/Users/chash/Desktop/apache-jmeter-5.6.2/bin/jmeter.bat}"
STAMP="$(date +%Y%m%d_%H%M%S)"
JTL="result_non_gui_${STAMP}.jtl"
REPORT="perf_non_gui_${STAMP}"

"$JMETER_BIN" -n -t "yiqiba_step_load_cli.jmx" -l "$JTL" -j "jmeter_non_gui_${STAMP}.log" -e -o "$REPORT"
echo "非 GUI 压测完成：$JTL，报告：$REPORT/index.html"
