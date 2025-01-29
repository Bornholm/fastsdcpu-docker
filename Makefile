FASTSDCPU_VERSION ?= v1.0.0-beta.100
DOCKER_RUN_CMD ?= 
DOCKER_RUN_ARGS ?=
DOCKER_STAGES ?= webui api
DOCKER_REPOSITORY ?= docker.io/bornholm/

build: $(foreach target,$(DOCKER_STAGES),build-$(target))

build-%:
	docker build -t $(DOCKER_REPOSITORY)fastsdcpu-$*:$(FASTSDCPU_VERSION) --build-arg "FASTSDCPU_VERSION=$(FASTSDCPU_VERSION)" .

run-%:
	docker run \
		-it --rm \
		$(DOCKER_RUN_ARGS) \
		-v fastsdcpu_models:/app/lora_models \
		-v fastsdcpu_controlnet_models:/app/controlnet_models \
		-v fastsdcpu_huggingface_cache:/root/.cache/huggingface \
		$(DOCKER_REPOSITORY)fastsdcpu-$*:$(FASTSDCPU_VERSION) \
		$(DOCKER_RUN_CMD)

webui:
	$(MAKE) run-webui DOCKER_RUN_ARGS="-p 7860:7860 --name fastsdcpu-webui"

api:
	$(MAKE) run-api DOCKER_RUN_ARGS="-p 8888:8000 --name fastsdcpu-api"


release: $(foreach target,$(DOCKER_STAGES),release-$(target))

release-%:
	docker push $(DOCKER_REPOSITORY)fastsdcpu-$*:$(FASTSDCPU_VERSION)