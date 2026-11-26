# Copy the licence files that ship with the compiler into LICDIR: the Go
# licence, and the licence files of every module linked into the binary,
# one directory per module. Every one of those licences asks for its
# notice to ship with the binary, so a module without a licence file stops
# the build. go list prints a module once for each of its linked packages,
# so a module's files are copied again to the same paths.
#
#   make -f debian/licenses.mk GO=<go> LICDIR=<dir> MODLIST=<file>
#
# GOROOT is the Go distribution the compiler is built with.

licenses:
	mkdir -p $(LICDIR)/go
	install -m 0644 $(GOROOT)/LICENSE $(LICDIR)/go/LICENSE
	$(GO) list -deps -f '{{with .Module}}{{if not .Main}}{{.Path}} {{.Dir}}{{end}}{{end}}' . > $(MODLIST)
	set -e; while read -r mod dir; do \
	  n=0; \
	  for f in "$$dir"/LICENSE* "$$dir"/LICENCE* "$$dir"/COPYING* "$$dir"/NOTICE*; do \
	    [ -f "$$f" ] || continue; \
	    mkdir -p "$(LICDIR)/$$mod"; \
	    install -m 0644 "$$f" "$(LICDIR)/$$mod/$${f##*/}"; \
	    n=$$((n + 1)); \
	  done; \
	  if [ "$$n" = 0 ]; then echo "$$mod: no licence file in $$dir" >&2; exit 1; fi; \
	done < $(MODLIST)

.PHONY: licenses
