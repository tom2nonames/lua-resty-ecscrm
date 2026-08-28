-- EC 租户配置模板（复制为 conf/tenants.lua 后填入真实值；conf/tenants.lua 已 gitignore）
return {
    {
        name = "示例企业-上游",
        type = "up",
        origin = "ec",
        appkey = "your_app_id",
        appsecret = "your_app_secret",
        cid = "your_corp_id",
        state = "enable",
    },
}
