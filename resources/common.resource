*** Settings ***
Library    OperatingSystem     # 文件/目录操作：Create Directory、Create File 等
Library    Collections         # 字典/列表断言：Dictionary Should Contain Key 等
Library    DateTime            # 获取时间戳：Get Time

*** Variables ***
${VERIFY_SSL}    False          # Redfish 常见为自签证书：False 表示不校验证书（测试环境常用）
${TIMEOUT}       10s            # 通用超时时间（SSH/OpenConnection 等会用到）

*** Keywords ***
Create Artifacts Dir
    [Arguments]    ${base_dir}=artifacts
    # 生成时间戳，保证每次执行都有独立目录，方便归档与定位
    ${ts}=    Evaluate    __import__('datetime').datetime.now().strftime('%Y%m%d_%H%M%S')
    # 拼接路径：使用 os.path.join 确保正确的路径分隔符
    ${out}=    Evaluate    __import__('os').path.join($base_dir, 'run_' + $ts)
    # 创建目录（存在也不报错）
    Create Directory    ${out}
    RETURN    ${out}

Should Be HTTP Success
    [Arguments]    ${status}    ${msg}=HTTP request failed
    # RequestsLibrary 返回的 status_code 通常是 int；转成字符串便于判断前缀 2xx
    ${s}=    Convert To String    ${status}
    # 只要是 2xx 就算成功；失败时给出清晰错误信息
    Should Start With    ${s}    2    ${msg}: status=${status}