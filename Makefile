# ============================================================
# smalltodo Makefile（Docker版）
# ============================================================

RESOLVER_DIR          := lambda/resolver
POST_CONFIRMATION_DIR := lambda/post-confirmation
CDK_DIR               := cdk
DOCKER_IMAGE          := smalltodo-lambda-builder
DOCKERFILE            := docker/lambda/Dockerfile

.DEFAULT_GOAL := help

help:
	@echo ""
	@echo "使い方："
	@echo "  make setup          初回セットアップ"
	@echo "  make build          Lambdaをビルド（Docker）"
	@echo "  make deploy         ビルド → CDKデプロイ"
	@echo "  make diff           デプロイ差分の確認"
	@echo "  make destroy        AWSリソースを全削除"
	@echo "  make clean          ビルド成果物を削除"
	@echo "  make logs           Lambdaのログを確認"
	@echo ""

.PHONY: setup
setup: setup-cdk setup-docker
	@echo "✅ セットアップ完了"

setup-cdk:
	@echo "=== CDK セットアップ ==="
	cd $(CDK_DIR) && npm install
	cd $(CDK_DIR) && npx cdk bootstrap

setup-docker:
	@echo "=== Dockerイメージのビルド ==="
	docker build \
	  -t $(DOCKER_IMAGE) \
	  -f $(DOCKERFILE) \
	  docker/lambda
	@echo "--- Dockerイメージのビルド完了 ---"

.PHONY: build
build:
	@echo "=== Lambda ビルド（Docker）==="
	mkdir -p $(RESOLVER_DIR)/dist
	mkdir -p $(POST_CONFIRMATION_DIR)/dist
	docker run --rm \
	  -v $(PWD)/lambda:/src \
	  -v $(PWD)/$(RESOLVER_DIR)/dist:/dist/resolver \
	  -v $(PWD)/$(POST_CONFIRMATION_DIR)/dist:/dist/post-confirmation \
	  $(DOCKER_IMAGE)
	@echo "✅ ビルド完了"

.PHONY: deploy
deploy: build
	@echo "=== CDK デプロイ ==="
	cd $(CDK_DIR) && npx cdk deploy --require-approval never
	@echo "✅ デプロイ完了"

.PHONY: diff
diff: build
	@echo "=== CDK 差分確認 ==="
	cd $(CDK_DIR) && npx cdk diff

.PHONY: logs
logs:
	@echo "=== Lambda ログ確認 ==="
	@echo "1: resolver"
	@echo "2: post-confirmation"
	@read -p "番号を選択: " n; \
	  if [ "$$n" = "1" ]; then \
	    aws logs tail /aws/lambda/smalltodo-resolver --follow; \
	  elif [ "$$n" = "2" ]; then \
	    aws logs tail /aws/lambda/smalltodo-post-confirmation --follow; \
	  fi

.PHONY: clean
clean:
	rm -rf $(RESOLVER_DIR)/dist
	rm -rf $(POST_CONFIRMATION_DIR)/dist
	@echo "✅ クリーン完了"

.PHONY: destroy
destroy:
	@echo "=== AWSリソースを全削除 ==="
	@read -p "本当に削除しますか？ (yes/no): " confirm; \
	  if [ "$$confirm" = "yes" ]; then \
	    cd $(CDK_DIR) && npx cdk destroy; \
	  else \
	    echo "キャンセルしました"; \
	  fi
