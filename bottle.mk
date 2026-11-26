# The GopherJS compiler as a Homebrew bottle for the Macs: bin/gopherjs,
# built with the Go 1.21 distribution of the golang-1.21 bottle, and the
# licences of what it links in. The Debian package builds from debian/.
#
#   make -f bottle.mk clean bottle put VERSION=<version>

GOROOT         ?= /opt/homebrew/opt/golang-1.21/share/go-1.21
GO             := $(GOROOT)/bin/go
FORMULA        := gopherjs
VERSION        ?= 1.21.0.0
TAG            := arm64_darwin
BOTTLE         := $(FORMULA)-$(VERSION).$(TAG).tar.gz
BOTTLEROOT     := bottleroot
BREWBOTTLESCTL ?= brewbottlesctl
BREW_ENDPOINT  ?= brew.mallorn.de:21070
BREW_CA        ?=

# The compiler is built with the Go release it compiles against, and
# GOTOOLCHAIN=local keeps the go command from fetching another one.
export GOROOT
export GOTOOLCHAIN := local
export CGO_ENABLED := 0

bottle: $(BOTTLE)

$(BOTTLE):
	@[ "$$(uname -s)/$$(uname -m)" = Darwin/arm64 ] || { \
	    echo "ERROR: the bottle is built on darwin arm64, not on $$(uname -s)/$$(uname -m)" >&2; exit 1; }
	@[ -x $(GO) ] || { echo "ERROR: $(GO) does not exist: brew install golang-1.21, or set GOROOT" >&2; exit 1; }
	rm -rf $(BOTTLEROOT) $(BOTTLEROOT).modules
	$(GO) build -trimpath -o $(BOTTLEROOT)/bin/gopherjs .
	$(MAKE) -f debian/licenses.mk GO=$(GO) LICDIR=$(BOTTLEROOT)/share/doc/gopherjs/licenses MODLIST=$(BOTTLEROOT).modules
	COPYFILE_DISABLE=true tar czf $@.part -C $(BOTTLEROOT) .
	mv $@.part $@

put: $(BOTTLE)
	$(BREWBOTTLESCTL) put \
	    --grpc-endpoint $(BREW_ENDPOINT) \
	    $(if $(BREW_CA),--grpc-tls-ca-bundle $(BREW_CA),) \
	    --formula $(FORMULA) --version $(VERSION) --tag $(TAG) \
	    --homepage https://github.com/mkke/gopherjs --license BSD-2-Clause \
	    --desc "GopherJS compiler from Go to JavaScript, mkke fork" \
	    --caveats "Needs the Go 1.21 distribution: brew install golang-1.21" \
	    $(BOTTLE)

clean:
	rm -rf $(BOTTLEROOT) $(BOTTLEROOT).modules $(FORMULA)-*.tar.gz*

.PHONY: bottle put clean
