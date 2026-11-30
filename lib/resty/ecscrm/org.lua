--- EC Open API v2 架构和权限域（部门/用户/角色）
-- 文档: https://open.workec.com/newdoc/（接口文档 / 5. 架构和权限）
local _M = {}

function _M.new(client)
    return setmetatable({ _client = client }, { __index = _M })
end

-- 架构信息
function _M.struct_info(self, params, opts)
    return self._client:request("GET", "/v2/org/struct/info", params, opts)
end

-- ===== 角色 =====
function _M.role_add(self, params, opts)
    return self._client:request("POST", "/v2/role/add", params, opts)
end
function _M.role_delete(self, params, opts)
    return self._client:request("POST", "/v2/role/delete", params, opts)
end
function _M.role_change_name(self, params, opts)
    return self._client:request("POST", "/v2/role/changeName", params, opts)
end
function _M.role_change_privileges(self, params, opts)
    return self._client:request("POST", "/v2/role/changePrivileges", params, opts)
end
function _M.role_list(self, params, opts)
    return self._client:request("POST", "/v2/role/list", params, opts)
end
function _M.role_change_user_roles(self, params, opts)
    return self._client:request("POST", "/v2/role/changeUserRoles", params, opts)
end
function _M.role_change_users(self, params, opts)
    return self._client:request("POST", "/v2/role/changeUsers", params, opts)
end

-- ===== 用户/员工 =====
function _M.user_create(self, params, opts)
    return self._client:request("POST", "/v2/org/user/create", params, opts)
end
function _M.user_onoff(self, params, opts)
    return self._client:request("POST", "/v2/org/user/onoff", params, opts)
end
function _M.user_bind_wecom(self, params, opts)
    return self._client:request("POST", "/v2/idmapping", params, opts)
end
function _M.user_delete(self, params, opts)
    return self._client:request("POST", "/v2/org/user/delete", params, opts)
end
function _M.user_recover(self, params, opts)
    return self._client:request("POST", "/v2/org/user/recover", params, opts)
end
function _M.user_update(self, params, opts)
    return self._client:request("POST", "/v2/org/user/updateUser", params, opts)
end
function _M.user_info(self, params, opts)
    return self._client:request("POST", "/v2/org/user/findUserInfoById", params, opts)
end

-- ===== 部门 =====
function _M.dept_create(self, params, opts)
    return self._client:request("POST", "/v2/org/dept/create", params, opts)
end
function _M.dept_delete(self, params, opts)
    return self._client:request("POST", "/v2/org/dept/delete", params, opts)
end
function _M.dept_edit(self, params, opts)
    return self._client:request("POST", "/v2/org/dept/edit", params, opts)
end
function _M.dept_get(self, params, opts)
    return self._client:request("POST", "/v2/org/dept/getDeptInfosByIds", params, opts)
end

return _M
