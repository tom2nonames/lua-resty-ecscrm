#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""由 examples/samples/*-org.json 生成写库 SQL（crm.sys_dept / crm.sys_role / crm.sys_user）

映射（已与用户确认）:
  sys_dept : id<-deptId, name<-deptName, parent_id<-parentDeptId, cid<-租户cid
  sys_role : id<-roleId, name<-roleName, cid<-租户cid, sort<-sort
  sys_user : id<-userId, cid<-租户cid, dept_id<-struct.users[userId].deptId,
             username<-account, password<-占位串(待后台重置), real_name<-name,
             phone<-mobile, email<-email(空->NULL), role_code<-NULL(先不填),
             title<-title(职位), is_active<-status==1, is_deleted<-discard==1
  tenants  : 跳过（已存在一致的 4 行）

用法:
  python3 tools/gen_org_sql.py --username-mode original  > /tmp/org_original.sql
  python3 tools/gen_org_sql.py --username-mode suffixed  > /tmp/org_suffixed.sql
"""
import argparse, json, pathlib

FILES = ["lvhuan_up-org.json", "lvhuan_down-org.json", "yongyuan_up-org.json", "yongyuan_down-org.json"]
SAMPLES = pathlib.Path(__file__).resolve().parent.parent / "examples" / "samples"
PASSWORD_PLACEHOLDER = "EC_SYNC_TEMP_NO_LOGIN"   # 临时占位，待后台统一重置


def q(v):
    """SQL 字面量转义"""
    if v is None:
        return "NULL"
    if isinstance(v, bool):
        return "TRUE" if v else "FALSE"
    if isinstance(v, (int, float)):
        return str(v)
    s = str(v)
    if s == "":
        return "NULL"
    return "'" + s.replace("'", "''") + "'"


def load():
    out = []
    for f in FILES:
        d = json.loads((SAMPLES / f).read_text(encoding="utf-8"))
        out.append(d)
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--username-mode", choices=["original", "suffixed"], default="original",
                    help="original=原号(需复合唯一索引); suffixed=冲突账号加 _cid 后缀")
    args = ap.parse_args()

    data = load()
    # 统计账号出现次数，用于 suffixed 模式判定冲突
    seen = {}
    lines = []
    lines.append("-- 由 tools/gen_org_sql.py 生成；用户名模式: %s" % args.username_mode)
    lines.append("BEGIN;")

    n_dept = n_role = n_user = 0
    for d in data:
        cid = d["cid"]
        # ---------- sys_dept ----------
        for dp in d["departments"]:
            lines.append(
                "INSERT INTO crm.sys_dept (id, name, parent_id, cid) VALUES (%s, %s, %s, %s);"
                % (q(str(dp["deptId"])), q(dp.get("deptName")), q(str(dp.get("parentDeptId"))), q(cid))
            )
            n_dept += 1
        # ---------- sys_role ----------
        for r in d["roles"]:
            lines.append(
                "INSERT INTO crm.sys_role (id, name, cid, sort) VALUES (%s, %s, %s, %s);"
                % (q(str(r["roleId"])), q(r.get("roleName")), q(cid), q(r.get("sort")))
            )
            n_role += 1
        # ---------- sys_user ----------
        su = {u["userId"]: u for u in d["struct"]["users"]}
        for e in d["employees"]:
            uid = e["userId"]
            u = su.get(uid, {})
            account = e.get("account") or ""
            username = account
            if args.username_mode == "suffixed":
                seen.setdefault(account, 0)
                if seen[account] > 0:
                    username = "%s_%s" % (account, cid[-4:])
                seen[account] += 1
            email = e.get("email") or None
            lines.append(
                "INSERT INTO crm.sys_user (id, cid, dept_id, username, password, real_name, phone, email, "
                "role_code, title, is_active, is_deleted) VALUES (%s, %s, %s, %s, %s, %s, %s, %s, NULL, %s, %s, %s);"
                % (q(str(uid)), q(cid), q(str(u.get("deptId")) if u.get("deptId") is not None else None),
                   q(username), q(PASSWORD_PLACEHOLDER), q(e.get("name")), q(e.get("mobile")), q(email),
                   q(e.get("title")),
                   "TRUE" if u.get("status") == 1 else "FALSE",
                   "TRUE" if e.get("discard") == 1 else "FALSE")
            )
            n_user += 1

    lines.append("COMMIT;")
    lines.append("-- 统计: sys_dept=%d, sys_role=%d, sys_user=%d" % (n_dept, n_role, n_user))
    print("\n".join(lines))


if __name__ == "__main__":
    main()
