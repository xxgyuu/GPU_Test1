*** Settings ***
Resource    ../resources/common.resource   # 通用：创建归档目录、HTTP 断言等
Resource    ../resources/redfish.resource  # Redfish：创建会话、GET并保存

Suite Setup       Setup Redfish Suite
Suite Teardown    Teardown Redfish Suite

*** Variables ***
# ===== BMC Redfish 登录信息 =====
${BMC_IP}     172.14.8.101
${BMC_USER}   admin
${BMC_PASS}   Password@_

*** Keywords ***
Setup Redfish Suite
    # 创建当次运行独立的 artifacts 目录
    ${ARTIFACT_DIR}=    Create Artifacts Dir
    Set Suite Variable  ${ARTIFACT_DIR}

    # 创建 Redfish 会话
    Redfish Create Session    ${BMC_IP}    ${BMC_USER}    ${BMC_PASS}

Teardown Redfish Suite
    # 关闭 Redfish 会话
    Delete All Sessions

*** Test Cases ***
Redfish - Get Systems Collection
    # 获取 Systems 集合
    ${systems}=    Redfish Get And Save    /redfish/v1/Systems    ${ARTIFACT_DIR}    systems.json

    # 断言 Systems 集合包含 Members 字段
    Dictionary Should Contain Key    ${systems}    Members

    # 获取 Systems 列表
    ${members}=    Get From Dictionary    ${systems}    Members

    # 断言至少有一个 System
    ${member_count}=    Get Length    ${members}
    Should Be True    ${member_count} > 0

Redfish - Get System 1 Details
    # 获取 System 1 的详细信息
    ${system}=    Redfish Get And Save    /redfish/v1/Systems/1    ${ARTIFACT_DIR}    system_1.json

    # 断言必需的字段存在
    Dictionary Should Contain Key    ${system}    Id
    Dictionary Should Contain Key    ${system}    Name
    Dictionary Should Contain Key    ${system}    ProcessorSummary
    Dictionary Should Contain Key    ${system}    MemorySummary

Redfish - Get GPU Collection
    # 获取 System 1 的 GPU 集合
    ${resp}=    GET On Session    rf    /redfish/v1/Systems/1/GPU    expected_status=any

    # 验证 HTTP 状态码
    ${status}=    Set Variable    ${resp.status_code}
    Should Be HTTP Success    ${status}    Redfish GET /redfish/v1/Systems/1/GPU

    # 获取 JSON 响应
    ${json}=    Set Variable    ${resp.json()}

    # 保存响应到文件
    ${out}=    Evaluate    __import__('os').path.join($ARTIFACT_DIR, 'gpu_collection.json')
    ${pretty}=    Evaluate    __import__("json").dumps($json, indent=2, ensure_ascii=False)
    Create File    ${out}    ${pretty}    encoding=UTF-8

    # 验证 GPU 接口返回值是否正常（根据实际响应结构调整）
    Dictionary Should Contain Key    ${json}    @odata.id
    Dictionary Should Contain Key    ${json}    @odata.type
    Dictionary Should Contain Key    ${json}    Id
    Dictionary Should Contain Key    ${json}    Name
    Dictionary Should Contain Key    ${json}    GPU

    # 验证 GPU 数组不为空
    ${gpu_list}=    Get From Dictionary    ${json}    GPU
    ${gpu_count}=    Get Length    ${gpu_list}
    Should Be True    ${gpu_count} > 0

    # 记录 GPU 信息
    ${first_gpu}=    Get From List    ${gpu_list}    0
    ${gpu_name}=    Get From Dictionary    ${first_gpu}    Name
    Log    First GPU Name: ${gpu_name}

Redfish - Get GPU 1 Details
    # 获取 GPU 集合，然后提取第一个 GPU 的详细信息
    ${gpu_collection}=    Redfish Get And Save    /redfish/v1/Systems/1/GPU    ${ARTIFACT_DIR}    gpu_collection.json

    # 从 GPU 集合中获取 GPU 数组
    ${gpu_list}=    Get From Dictionary    ${gpu_collection}    GPU

    # 获取第一个 GPU 的详细信息
    ${gpu}=    Get From List    ${gpu_list}    0

    # 验证 GPU 必需的字段存在
    Dictionary Should Contain Key    ${gpu}    ID
    Dictionary Should Contain Key    ${gpu}    Manufacture
    Dictionary Should Contain Key    ${gpu}    Model
    Dictionary Should Contain Key    ${gpu}    Name
    Dictionary Should Contain Key    ${gpu}    Status

    # 记录 GPU 信息
    ${gpu_id}=    Get From Dictionary    ${gpu}    ID
    ${gpu_model}=    Get From Dictionary    ${gpu}    Model
    ${gpu_status}=    Get From Dictionary    ${gpu}    Status
    Log    GPU ID: ${gpu_id}
    Log    GPU Model: ${gpu_model}
    Log    GPU Status: ${gpu_status}

    # 保存 GPU 详情到文件
    ${out}=    Evaluate    __import__('os').path.join($ARTIFACT_DIR, 'gpu_1_details.json')
    ${pretty}=    Evaluate    __import__("json").dumps($gpu, indent=2, ensure_ascii=False)
    Create File    ${out}    ${pretty}    encoding=UTF-8

Redfish - Verify GPU Interface Response
    # 直接测试 GPU 接口返回值是否正常
    ${resp}=    GET On Session    rf    /redfish/v1/Systems/1/GPU    expected_status=any

    # 验证 HTTP 状态码
    ${status}=    Set Variable    ${resp.status_code}
    Should Be HTTP Success    ${status}    Redfish GET /redfish/v1/Systems/1/GPU

    # 验证响应体是有效的 JSON
    ${json}=    Set Variable    ${resp.json()}

    # 保存响应到文件
    ${out}=    Evaluate    __import__('os').path.join($ARTIFACT_DIR, 'gpu_interface.json')
    ${pretty}=    Evaluate    __import__("json").dumps($json, indent=2, ensure_ascii=False)
    Create File    ${out}    ${pretty}    encoding=UTF-8

    # 验证 GPU 接口返回值是否正常（根据实际响应结构调整）
    Dictionary Should Contain Key    ${json}    @odata.id
    Dictionary Should Contain Key    ${json}    @odata.type
    Dictionary Should Contain Key    ${json}    Name
    Dictionary Should Contain Key    ${json}    GPU

    # 验证 @odata.id 值正确
    ${odata_id}=    Get From Dictionary    ${json}    @odata.id
    Should Be Equal    ${odata_id}    /redfish/v1/Systems/1/GPU

    # 验证 GPU 数组存在且包含数据
    ${gpu_list}=    Get From Dictionary    ${json}    GPU
    ${gpu_count}=    Get Length    ${gpu_list}
    Should Be True    ${gpu_count} > 0

    Log    GPU Interface Response Validated Successfully
