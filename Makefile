# lua-resty-ecscrm 测试

.PHONY: test unit integration all

## 本地 perl 依赖目录（`cpanm -L .perl5 Test::Nginx::Socket` 安装时存在）
LOCAL_PERL5 := $(CURDIR)/.perl5/lib/perl5

## 单元/契约测试（busted，resty 环境下运行以获得真实 ngx.* 与 shared dict）
unit:
	resty -I lib --shdict 'ecscrm_limits 10m' -e 'arg = { [0]="busted", [1]="spec" }; require("busted.runner")({ standalone = false })'

## 集成测试（Test::Nginx：真实 OpenResty + mock EC 上游）
integration:
	PERL5LIB="$(LOCAL_PERL5):$$PERL5LIB" \
	ECSCRM_LUA_PATH="$(CURDIR)/lib/?.lua;$(CURDIR)/lib/?/init.lua;" prove -v t/

## 全部测试
test: unit integration
	@echo "=== all tests passed ==="
