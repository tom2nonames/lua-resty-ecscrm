#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""依据真实字段定义表生成 field_key_loader 初始映射草稿
输入: /tmp/ec_field_defs.json (examples/dump_field_defs.lua 产出)
输出: conf/field_keys.lua (gitignore) + /tmp/field_keys_preview.md
"""
import json, re

# 常见业务词 -> 英文键
DICT = {
    "行业类型": "industry_type", "所属街道、镇": "street_town", "客户代码": "customer_code",
    "服务部门": "service_department", "分部归属": "branch_belong", "社会识别码": "social_code",
    "户名": "bank_account_name", "银行账号": "bank_account_no", "开户银行": "bank_name",
    "其他银行名称": "bank_name_other", "支行名称": "bank_branch_name",
    "绿环签约公司": "lvhuan_contract_company", "合同到期日期": "contract_expiry_date",
    "固废申报方式": "solid_waste_report_method", "客户方分成比例": "customer_share_ratio",
    "低废核算方式": "low_waste_accounting", "保底费用": "guarantee_fee",
    "保底重量": "guarantee_weight", "超保底单价": "over_guarantee_price",
    "产废情况": "waste_gen_situation", "现处置价格": "current_disposal_price",
    "是否适合放压缩箱": "fit_compactor", "主要物料种类": "main_material_type",
    "竞争对手名称": "competitor_name", "竞对合同到期时间": "competitor_contract_expiry",
    "竞争对手是否驻厂": "competitor_on_site", "竞对是否现场分拣": "competitor_site_sorting",
    "竞争对手拉运车辆": "competitor_vehicles", "废料清运频次": "waste_clearance_freq",
    "竞争对手备注": "competitor_memo", "低废客户类型": "low_waste_customer_type",
    "低值废弃物分类": "low_value_waste_class", "是否有危废处置": "has_hazardous_disposal",
    "危废合同到期时间": "hazardous_contract_expiry", "危废处置类别": "hazardous_disposal_class",
    "销售对象": "sales_target", "月可接收量": "monthly_accept_qty", "排污处理装置": "pollution_device",
    "跨省转移手续": "cross_province_transfer", "经营类型": "business_type",
    "统一社会信用代码": "uscc", "客户对接部门": "customer_contact_dept",
    "主要采购物料": "main_purchase_material", "结算方式": "settlement_method",
    "是否对公": "is_corporate", "税率": "tax_rate", "月结开始时间": "monthly_settle_start",
    "月结结束时间": "monthly_settle_end", "客户编码/简称": "customer_code_short",
    "对应绿环专项": "lvhuan_project", "办公地址": "office_address", "车间面积": "workshop_area",
    "设备产能": "equipment_capacity", "月需求": "monthly_demand", "生产工艺流程": "production_process",
    "供货方式": "supply_method", "清运频率": "clearance_frequency", "营业执照": "business_license",
    "排污许可证": "pollution_permit", "环评批复报告": "eia_approval",
    "可支持固废平台账号": "solid_waste_platform_account", "固废可处置代码": "solid_waste_disposal_code",
    "跨省转移资质": "cross_province_qualification", "是否承担税点": "bear_tax_point",
    "环保认证需求": "eco_cert_demand", "车间设备种类": "workshop_equipment_type",
    "车间设备数量": "workshop_equipment_qty", "年营业额": "annual_revenue",
    "erp职务角色": "erp_job_role",
}

TYPE_NAME = {1: "text", 6: "time", 7: "money", 8: "select", 9: "radio", 10: "checkbox",
             11: "select_text", 12: "phone", 13: "email", 14: "tel", 15: "cascade",
             16: "wechat", 17: "url", 18: "number", 19: "user", 20: "serial", 21: "region"}

def derive_key(name, field_id):
    name = (name or "").strip()
    if not name:
        return f"custom_{field_id}"
    # 精确匹配（含 _1/_2 后缀）
    for cn, en in DICT.items():
        if name == cn:
            return en
        if name.startswith(cn + "_"):
            return en + name[len(cn):]  # 保留 _1/_2/_3
    # 模糊：去掉括号/单位后精确匹配
    stripped = re.sub(r"[（(].*?[)）]", "", name)
    for cn, en in DICT.items():
        if stripped == cn:
            return en
    return f"custom_{field_id}"

def main():
    data = json.load(open("/tmp/ec_field_defs.json"))
    out_lines = [
        "-- field_key_loader 初始映射草稿（依据真实字段定义表自动生成，请按业务命名习惯调整）",
        "-- 生成时间见 git；配置形态: field_key_loader = function(c) return MAPPING end",
        "-- 或按需合并到 conf/tenants.lua 的 defaults 中",
        "",
        "return {",
    ]
    preview = ["# field_key 初始映射草稿\n"]

    for tenant, tv in data.items():
        slug = tenant.replace("绿环再生资料", "lvhuan").replace("永源新材料", "yongyuan")
        slug = slug.replace("-上游", "_up").replace("-下游", "_down")
        out_lines.append(f"    -- ===== {tenant} =====")
        preview.append(f"\n## {tenant}\n")
        out_lines.append(f"    [\"{tenant}\"] = {{")
        for mod, fields in (tv.get("modules") or {}).items():
            if isinstance(fields, dict) and "error" in fields:
                continue
            # 展开订单/产品分组
            flat = []
            for d in fields or []:
                if isinstance(d, dict) and "fields" in d:
                    flat.extend(d["fields"])
                else:
                    flat.append(d)
            out_lines.append(f"        {mod} = {{")
            preview.append(f"\n### {mod}\n\n| fieldId | 字段名 | 类型 | 业务键(草稿) |")
            preview.append("| --- | --- | --- | --- |")
            seen = set()
            for d in flat:
                fid = d.get("fieldId") or d.get("id")
                fname = d.get("fieldName") or d.get("text") or d.get("name") or ""
                ftype = d.get("filedType") or d.get("fieldType") or d.get("type") or ""
                if fid is None or (fid, mod) in seen:
                    continue
                seen.add((fid, mod))
                key = derive_key(fname, fid)
                tn = TYPE_NAME.get(ftype, ftype)
                out_lines.append(f"            [{fid}] = \"{key}\",  -- {fname} ({tn})")
                preview.append(f"| {fid} | {fname} | {tn} | `{key}` |")
            out_lines.append("        },")
        out_lines.append("    },")
    out_lines.append("}")
    pathlib_out = "/Users/tom/dev/lua-resty-ecscrm/conf/field_keys.lua"
    open(pathlib_out, "w", encoding="utf-8").write("\n".join(out_lines) + "\n")
    open("/tmp/field_keys_preview.md", "w", encoding="utf-8").write("\n".join(preview) + "\n")
    print("written:", pathlib_out)
    print("preview: /tmp/field_keys_preview.md")

if __name__ == "__main__":
    main()
