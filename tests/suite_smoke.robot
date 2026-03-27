*** Settings ***
Resource    ../resources/common.resource   # 通用：创建归档目录、HTTP 断言等
Resource    ../resources/redfish.resource  # Redfish：创建会话、GET并保存
Resource    ../resources/ssh.resource      # SSH：连接、执行命令并保存

Suite Setup       Setup Smoke              # 整个 suite 执行前做一次（建 artifacts 目录）
Suite Teardown    Teardown Smoke           # 整个 suite 执行后做一次（关闭SSH等清理）

*** Variables ***
# ===== BMC Redfish 登录信息（建议后续用变量文件/命令行注入，不要长期写死）=====
${BMC_IP}     172.14.8.101
${BMC_USER}   admin
${BMC_PASS}   Password@_

# ===== SSH 目标信息：一般连到 OS（SUT）或跳板机 =====
${OS_IP}      172.14.8.101
${OS_USER}    sysadmin
${OS_PASS}    superuser

*** Keywords ***
Setup Smoke
    # 创建当次运行独立的 artifacts 目录（例：artifacts\run_20260327_101010）
    ${ARTIFACT_DIR}=    Create Artifacts Dir
    # 设置为 Suite 级变量，供所有 test case 复用
    Set Suite Variable  ${ARTIFACT_DIR}

Teardown Smoke
    # 关闭 SSH 连接（即使只有部分用例开了连接，也统一在 suite teardown 收尾）
    SSH Close

*** Test Cases ***
Smoke - Redfish Root Should Be Accessible
    # 1) 创建 Redfish 会话（Basic Auth）
    Redfish Create Session    ${BMC_IP}    ${BMC_USER}    ${BMC_PASS}

    # 2) GET /redfish/v1，并把 JSON 保存到 artifacts 目录
    ${root}=    Redfish Get And Save    /redfish/v1    ${ARTIFACT_DIR}    redfish_v1.json

    # 3) 做一些最基础但非常有效的字段存在性断言
    Dictionary Should Contain Key    ${root}    Systems
    Dictionary Should Contain Key    ${root}    Managers

Smoke - SSH Basic Command
    # 1) 建立 SSH 连接（到 OS 或能执行你命令的节点）
    SSH Open    ${OS_IP}    ${OS_USER}    ${OS_PASS}

    # 2) 执行命令，并将输出保存到 artifacts（便于排查）
    ${out}=    SSH Run And Save    uname -a    ${ARTIFACT_DIR}    uname.txt

    # 3) 断言输出不为空（证明命令执行成功）
    Should Not Be Empty    ${out}