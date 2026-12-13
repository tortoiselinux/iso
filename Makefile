ROOTFS=profile/airootfs

INSTALLERDIR=install
SRCDIR=$(INSTALLERDIR)/src
SCRIPTS = $(SRCDIR)/configure.sh $(SRCDIR)/install.sh
LIB = $(INSTALLERDIR)/lib/lib.sh
CONFIGS = $(INSTALLERDIR)/config/egginstall.conf
STATICFILES = $(INSTALLERDIR)/files
PACKAGECONFIGDIR= $(INSTALLERDIR)/packages

SCRIPTDIR= /usr/local/bin
LIBDIR= /usr/lib/tortoise
CONFIGDIR= /etc/tortoise
STATICDIR= /usr/share/tortoise

build:
	sudo ./mkiso.sh

prepare: 
	echo "clone git repo"
	cd install/ && make bootstrap
	echo "done!"

bootstrap:
	@echo "Verificando e limpando arquivos antigos..."
	@[ -e $(ROOTFS)/$(SCRIPTDIR)/egginstall ] && rm -f $(ROOTFS)/$(SCRIPTDIR)/egginstall || true
	@[ -e $(ROOTFS)/$(SCRIPTDIR)/configure ] && rm -f $(ROOTFS)/$(SCRIPTDIR)/configure || true
	@[ -e $(ROOTFS)/$(LIBDIR)/lib.sh ] && rm -f $(ROOTFS)/$(LIBDIR)/lib.sh || true
	@[ -d $(ROOTFS)/$(CONFIGDIR)/$(PACKAGECONFIGDIR) ] && rm -rf $(ROOTFS)/$(CONFIGDIR)/$(PACKAGECONFIGDIR) || true
	@[ -d $(ROOTFS)/$(STATICDIR)/$(STATICFILES) ] && rm -rf $(ROOTFS)/$(STATICDIR)/$(STATICFILES) || true

	@echo "Make directories..."
	mkdir -p $(ROOTFS)/$(SCRIPTDIR) $(ROOTFS)/$(LIBDIR) $(ROOTFS)/$(CONFIGDIR) $(ROOTFS)/$(STATICDIR)

	@echo "Copying scripts..."
	install -m 755 -C $(SCRIPTS) $(ROOTFS)/$(SCRIPTDIR)
	install -m 755 -C $(ROOTFS)/$(SCRIPTDIR)/install.sh $(ROOTFS)/$(SCRIPTDIR)/egginstall
	install -m 755 -C $(ROOTFS)/$(SCRIPTDIR)/configure.sh $(ROOTFS)/$(SCRIPTDIR)/configure
	rm -f $(ROOTFS)/$(SCRIPTDIR)/install.sh $(ROOTFS)/$(SCRIPTDIR)/configure.sh

	@echo "Copying config Files..."
	install -m 644 -C $(CONFIGS) $(ROOTFS)/$(CONFIGDIR)
	install -d $(ROOTFS)/$(CONFIGDIR)/$(PACKAGECONFIGDIR)
	cp -r $(PACKAGECONFIGDIR)/* $(ROOTFS)/$(CONFIGDIR)/$(PACKAGECONFIGDIR)/ 2>/dev/null || true

	@echo "Copying lib Files..."
	install -m 644 -C $(LIB) $(ROOTFS)/$(LIBDIR)

	@echo "Copying directories..."
	install -d $(ROOTFS)/$(STATICDIR)
	cp -r $(STATICFILES) $(ROOTFS)/$(STATICDIR)/
	@echo "Installation done!"


.PHONY: build prepare bootstrap
