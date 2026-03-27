*** Settings ***
Library    SSHLibrary          # Robot 的 SSH 客户端库：Open Connection、Login、Execute Command 等
Library    OperatingSystem     # 写文件/建目录等
Resource   common.resource     # 复用 ${TIMEOUT} 与通用关键字

*** Variables ***
${SSH_PORT}    22              # SSH 默认端口（如果你环境改了，改这里或用参数覆盖）

*** Keywords ***
SSH Open
    [Arguments]    ${host}    ${user}    ${password}    ${port}=${SSH_PORT}
    # 打开 TCP 连接，timeout 用 common.resource 里的 ${TIMEOUT}
    Open Connection    ${host}    port=${port}    timeout=${TIMEOUT}
    # 登录认证（用户名密码）
    Login    ${user}    ${password}

SSH Run And Save
    [Arguments]    ${cmd}    ${artifact_dir}    ${name}=cmd.txt
    # 执行命令：
    # return_stdout=True  -> 返回标准输出
    # return_stderr=False -> 不返回标准错误（只关心标准输出）
    ${out}=    Execute Command    ${cmd}    return_stdout=True    return_stderr=False

    # 将命令输出归档保存，方便问题定位
    ${file}=    Evaluate    __import__('os').path.join($artifact_dir, $name)
    Create File    ${file}    ${out}    encoding=UTF-8

    # 返回输出给上层做断言
    RETURN    ${out}

SSH Close
    # 关闭所有 SSH 连接（放在 Suite Teardown 最安全）
    Close All Connections