#!/bin/bash
#
# 运行所有 JSONImportService 测试
# 使用方法: ./Tests/run_all_tests.sh
#

cd "$(dirname "$0")/.." || exit 1

echo "============================================================"
echo "运行所有 JSONImportService 测试"
echo "============================================================"
echo ""

# 颜色输出
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

total_passed=0
total_failed=0

# 测试 1: FullImportValidation
echo "1. 运行完整导入验证测试..."
if swift Tests/FullImportValidation.swift > /tmp/test_output_1.txt 2>&1; then
    echo -e "${GREEN}✅ 通过${NC}"
    cat /tmp/test_output_1.txt | tail -5
    total_passed=$((total_passed + 1))
else
    echo -e "${RED}❌ 失败${NC}"
    cat /tmp/test_output_1.txt | tail -10
    total_failed=$((total_failed + 1))
fi
echo ""

# 测试 2: TestTagSchemaDecoding
echo "2. 运行 tag_schema 解码测试..."
if swift Tests/TestTagSchemaDecoding.swift > /tmp/test_output_2.txt 2>&1; then
    echo -e "${GREEN}✅ 通过${NC}"
    cat /tmp/test_output_2.txt | tail -5
    total_passed=$((total_passed + 1))
else
    echo -e "${RED}❌ 失败${NC}"
    cat /tmp/test_output_2.txt | tail -10
    total_failed=$((total_failed + 1))
fi
echo ""

# 测试 3: VerifyFix
echo "3. 运行 generated_at 修复验证..."
if swift Tests/VerifyFix.swift > /tmp/test_output_3.txt 2>&1; then
    echo -e "${GREEN}✅ 通过${NC}"
    cat /tmp/test_output_3.txt | tail -5
    total_passed=$((total_passed + 1))
else
    echo -e "${RED}❌ 失败${NC}"
    cat /tmp/test_output_3.txt | tail -10
    total_failed=$((total_failed + 1))
fi
echo ""

# 汇总
echo "============================================================"
echo "测试汇总"
echo "============================================================"
echo "通过: $total_passed"
echo "失败: $total_failed"
echo "总计: $((total_passed + total_failed))"
echo ""

if [ $total_failed -eq 0 ]; then
    echo -e "${GREEN}🎉 所有测试通过！${NC}"
    exit 0
else
    echo -e "${RED}❌ 有 $total_failed 个测试套件失败${NC}"
    exit 1
fi

