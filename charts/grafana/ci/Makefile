# renovate: docker=quay.io/kiwigrid/k8s-sidecar
SIDECAR_TEST_IMAGE_TAG := 2.16.0

.PHONY: sidecar-reload-tests
sidecar-reload-tests:
	docker run --rm --network none --read-only \
		--mount "type=bind,source=$(CURDIR)/charts/grafana,target=/chart,readonly" \
		--entrypoint python quay.io/kiwigrid/k8s-sidecar:$(SIDECAR_TEST_IMAGE_TAG) \
		-B -m unittest discover -s /chart/tests -p '*_test.py'
