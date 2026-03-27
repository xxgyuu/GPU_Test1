*** Settings ***
Library    RequestsLibrary      # Robot 对 requests 的封装库：Create Session、GET On Session 等
Library    Collections          # 字典断言
Resource   common.resource      # 引入通用关键字/变量（例如 ${VERIFY_SSL}、Should Be HTTP Success）

*** Variables ***
${REDFISH_PREFIX}    /redfish/v1   # 给你留的前缀变量：后续可以用它拼接路径（可选）

*** Keywords ***
Redfish Create Session
    [Arguments]    ${bmc_ip}    ${user}    ${password}    ${verify}=${VERIFY_SSL}
    # 拼 base url：例如 https://192.168.1.100
    ${base}=    Catenate    SEPARATOR=    https://    ${bmc_ip}

    # 创建 HTTP 会话（session 名称为 rf）
    # auth=${user},${password}  -> 基本认证（Basic Auth）
    # verify=False              -> 不校验证书（自签名常见，否则会 SSL 报错）
    # disable_warnings=1        -> 关闭 InsecureRequestWarning，避免日志刷屏
    ${auth}=    Create List    ${user}    ${password}
    Create Session    rf    ${base}    auth=${auth}    verify=${verify}    disable_warnings=1

Redfish Get And Save
    [Arguments]    ${path}    ${artifact_dir}    ${name}=resp.json
    # 通过会话 rf 发 GET 请求；expected_status=any 表示不让库自动抛错，我们自己做断言
    ${resp}=    GET On Session    rf    ${path}    expected_status=any

    # 取 HTTP 状态码
    ${status}=  Set Variable    ${resp.status_code}

    # 统一断言：必须是 2xx，不是就失败并带上路径信息
    Should Be HTTP Success    ${status}    Redfish GET ${path}

    # 尝试把响应体解析为 JSON（Redfish 正常返回 JSON）
    ${json}=    Set Variable    ${resp.json()}

    # 拼接输出文件路径：artifacts/run_xxx/redfish_v1.json
    ${out}=    Evaluate    __import__('os').path.join($artifact_dir, $name)

    # 将 JSON 美化后写入文件（确保中文不转义，便于看）
    ${pretty}=  Evaluate    __import__("json").dumps($json, indent=2, ensure_ascii=False)

    # 写入文件（UTF-8）
    Create File    ${out}    ${pretty}    encoding=UTF-8

    # 返回 json 给上层测试用例做字段断言
    RETURN    ${json}

   
