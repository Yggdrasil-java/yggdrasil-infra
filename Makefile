.PHONY: compose-up compose-cluster compose-down compose-config helm-lint helm-template kubeconform kind-up kind-down tf-fmt tf-validate k6-smoke k6-sla

compose-up:
	docker compose -f docker/docker-compose.yml up -d

compose-cluster:
	YGGDRASIL_DATABASE_PROVIDER=MONGODB YGGDRASIL_CACHE_PROVIDER=REDIS YGGDRASIL_REDIS_EVENT_REPLICATION=true \
	docker compose -f docker/docker-compose.yml --profile mongodb --profile redis up -d

compose-down:
	docker compose -f docker/docker-compose.yml --profile mongodb --profile redis down

compose-config:
	docker compose -f docker/docker-compose.yml config -q

helm-lint:
	helm lint charts/yggdrasil -f charts/yggdrasil/values-dev.yaml
	helm lint charts/yggdrasil -f charts/yggdrasil/values-staging.yaml
	helm lint charts/yggdrasil -f charts/yggdrasil/values-prod.yaml

helm-template:
	helm template yggdrasil charts/yggdrasil -f charts/yggdrasil/values-prod.yaml > /dev/null

kubeconform:
	helm template yggdrasil charts/yggdrasil -f charts/yggdrasil/values-dev.yaml | kubeconform -strict -ignore-missing-schemas -summary
	helm template yggdrasil charts/yggdrasil -f charts/yggdrasil/values-prod.yaml | kubeconform -strict -ignore-missing-schemas -summary

kind-up:
	kind create cluster --config kind/kind-config.yaml
	helm upgrade --install yggdrasil charts/yggdrasil --namespace yggdrasil --create-namespace -f charts/yggdrasil/values-dev.yaml

kind-down:
	kind delete cluster --name yggdrasil-local

tf-fmt:
	terraform fmt -check -recursive terraform/

tf-validate:
	for env in dev staging prod; do (cd terraform/environments/$$env && terraform init -backend=false && terraform validate); done

k6-smoke:
	k6 run load-tests/smoke.js

k6-sla:
	k6 run load-tests/sla-stress.js
