FASTSDCPU_VERSION ?= 6b85c54accb39213c96ac3f061515d8c0bb36eed
DOCKER_RUN_CMD ?= 
DOCKER_RUN_ARGS ?=
DOCKER_STAGES ?= webui api
DOCKER_REPOSITORY ?= docker.io/bornholm/

build: $(foreach target,$(DOCKER_STAGES),build-$(target))

build-%:
	docker build --target $* -t $(DOCKER_REPOSITORY)fastsdcpu-$*:$(FASTSDCPU_VERSION) --build-arg "FASTSDCPU_VERSION=$(FASTSDCPU_VERSION)" .

run-%:
	docker run \
		-it --rm \
		$(DOCKER_RUN_ARGS) \
		-v $(PWD)/data/lora_models:/app/lora_models \
		-v $(PWD)/data/controlnet_models:/app/controlnet_models \
		-v $(PWD)/data/huggingface_cache:/root/.cache/huggingface \
		-v $(PWD)/data/gguf/diffusion:/app/models/gguf/diffusion \
		-v $(PWD)/data/gguf/vae:/app/models/gguf/vae \
		-v $(PWD)/data/gguf/t5xxl:/app/models/gguf/t5xxl \
		-v $(PWD)/data/gguf/clip:/app/models/gguf/clip \
		$(DOCKER_REPOSITORY)fastsdcpu-$*:$(FASTSDCPU_VERSION) \
		$(DOCKER_RUN_CMD)

webui:
	$(MAKE) run-webui DOCKER_RUN_ARGS="-p 7860:7860 --name fastsdcpu-webui"

api:
	$(MAKE) run-api DOCKER_RUN_ARGS="-p 8888:8000 --name fastsdcpu-api"

	
release: $(foreach target,$(DOCKER_STAGES),release-$(target))

release-%:
	docker push $(DOCKER_REPOSITORY)fastsdcpu-$*:$(FASTSDCPU_VERSION)