--- EC Open API v2 枚举常量
-- 参考文档: 主动推送(1jTSbKY3c)、主动推送回调(30ksnVNELb)、轨迹类型(1jPZyYjTY)
local _M = {}

--- 主动推送类型
_M.PUSH_TYPE = {
    ADD_CUSTOMER        = 1,   -- 新增客户
    UPDATE_CUSTOMER     = 2,   -- 更新客户资料
    ADD_CUSTOMER_DATA   = 3,   -- 新增客户资料
    UPDATE_TAG          = 4,   -- 更新客户标签
    ADD_SALE            = 5,   -- 新增订单
    UPDATE_SALE         = 6,   -- 更新订单
    MERGE_CUSTOMER      = 7,   -- 合并客户
    ABANDON_CUSTOMER    = 8,   -- 放弃客户
    TRANSFER_CUSTOMER   = 9,   -- 客户转让
    TAKE_CUSTOMER       = 10,  -- 领取客户
    ASSIGN_CUSTOMER     = 11,  -- 分配客户
    DELETE_CUSTOMER     = 12,  -- 删除客户
    ADD_CONTACT         = 13,  -- 新增联系人
    ADD_CONTACT_DATA    = 14,  -- 新增联系人资料
    UPDATE_CONTACT_DATA = 15,  -- 更新联系人资料
    DELETE_CONTACT      = 16,  -- 删除联系人
    UPDATE_STEP         = 17,  -- 修改客户进展
    ADD_FOLLOW          = 18,  -- 新增跟进记录
    CONVERT_TYPE        = 19,  -- 转换客户类型
    SHARE_CHANGE        = 20,  -- 共享关系变更
    CONTACT_PHONE       = 30,  -- 客户联系-电话
    CONTACT_SMS         = 31,  -- 客户联系-短信
    CONTACT_QQ          = 32,  -- 客户联系-QQ
    CONTACT_EMAIL       = 33,  -- 客户联系-邮件
    CALL_ADD            = 201, -- 新增通话记录
    CALL_RECORD_READY   = 202, -- 新增通话录音（录音路径就绪）
    AI_CALL             = 203, -- AI 外呼通话记录（含对话文字）
    USER_CREATE         = 500, -- 创建用户
    USER_DISABLE        = 501, -- 禁用用户
    USER_ENABLE         = 502, -- 解禁用户
    USER_MODIFY         = 503, -- 修改用户
    USER_RESIGN         = 504, -- 用户离职
    USER_ACTIVE         = 505, -- 启用用户
    USER_ACCOUNT_UPDATE = 509, -- 更新账号
    USER_DELETE         = 511, -- 离职后删除
}

--- 电话类型 callType（通话记录回调）
_M.CALL_TYPE = {
    LANDLINE   = 1,  -- 座机
    EC_CLOUD   = 2,  -- EC 云呼
    SWITCHBOARD = 3, -- 总机
    MOBILE     = 4,  -- 手机
    EC_CLOUD_EXT = 5, -- EC 云总机
    EXTERNAL   = 6,  -- 外部电话
    MINI_NUM   = 11, -- 小号
    AI_OUTBOUND = 97, -- AI 外呼
}

--- 呼入呼出类型
_M.IN_OUT_TYPE = {
    IN  = 1, -- 呼入
    OUT = 2, -- 呼出
}

--- 客户性别
_M.GENDER = {
    UNKNOWN = 0, -- 无(未知)
    MALE    = 1, -- 男
    FEMALE  = 2, -- 女
}

--- 客户类型
_M.CRM_TYPE = {
    PERSON = 0, -- 个人客户
    COMPANY = 1, -- 企业客户
}

--- 最后联系类型（ApiLastContactTime.type）
_M.LAST_CONTACT_TYPE = {
    QQ       = 1,  -- QQ 联系
    CALL     = 2,  -- 拨打电话
    EMAIL    = 3,  -- 发送邮件
    SMS      = 4,  -- 发送短信
    FOLLOW   = 5,  -- 添加跟进记录
    VISIT    = 6,  -- 拜访客户
    EC       = 7,  -- EC 联系
    WECHAT   = 11, -- 微信联系
    CARD     = 15, -- 名片会话
    WEB_CHAT = 16, -- 网站客服
}

--- AI 外呼意向度（type=203）
_M.AI_INTENTION = {
    HIGH    = 1, -- 高意向
    NORMAL  = 2, -- 一般意向
    LOW     = 3, -- 低意向
    NONE    = 4, -- 无意向
}

--- AI 外呼通话标记（type=203）
_M.AI_MARK = {
    CONNECTED      = 1, -- 已接通
    EMPTY_NUMBER   = 2, -- 空号
    POWERED_OFF    = 3, -- 关机
    SUSPENDED      = 4, -- 停机
    NOT_IN_SERVICE = 5, -- 不在服务区
    CALLEE_BUSY    = 6, -- 被叫忙
    NETWORK_BUSY   = 7, -- 网络忙
    INBOUND_LIMIT  = 8, -- 呼入限制
    OTHER          = 9, -- 其他
}

return _M
