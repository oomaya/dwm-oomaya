# dwm - dynamic window manager
# See LICENSE file for copyright and license details.

.SILENT:

include config.mk

OWNER ?= $(or $(SUDO_USER),$(USER))
USER_HOME ?= $(shell getent passwd "${OWNER}" 2>/dev/null | cut -d: -f6)
XDG_CONFIG_HOME ?= ${USER_HOME}/.config
XDG_DATA_HOME ?= ${USER_HOME}/.local/share
DATA_DIR  := ${XDG_DATA_HOME}/dwm-oomaya
CFG_DIR   := ${XDG_CONFIG_HOME}
BG_DIR    ?= ${USER_HOME}/Pictures/backgrounds
DATADIR   ?= ${PREFIX}/share
SYSTEMDUSERDIR ?= ${PREFIX}/lib/systemd/user
CAPITAINE_DARK_THEME = Capitaine-Cursors
CAPITAINE_LIGHT_THEME = Capitaine-Cursors-White
CAPITAINE_LICENSE_DIR = ${DATADIR}/licenses/dwm-oomaya/capitaine-cursors
run_managed_test = if [ -n "$${DWM_TEST_WORKSPACE:-}" ] && [ -n "$${DWM_TEST_RUNNER_TOKEN:-}" ] && [ "$${TMPDIR:-}" = "$${DWM_TEST_WORKSPACE}" ] && [ -f "$${DWM_TEST_WORKSPACE}/.runner" ] && [ ! -L "$${DWM_TEST_WORKSPACE}/.runner" ] && [ "$$(cat "$${DWM_TEST_WORKSPACE}/.runner" 2>/dev/null)" = "$${DWM_TEST_RUNNER_TOKEN}" ]; then $(1); else scripts/run-tests $(1); fi

SRC = drw.c dwm.c util.c tomlparser.c
OBJ = ${SRC:.c=.o}

INSTALL_COMMANDS = \
	scripts/active-audio \
	scripts/agy-update \
	scripts/dwm-accessibility-settings \
	scripts/dwm-app-install \
	scripts/check-deps.sh \
	scripts/dmenu-find \
	scripts/dwm-clock \
	scripts/dwm-controlcenter \
	scripts/dwm-cursor-reload \
	scripts/dwm-default-apps \
	scripts/dwm-diagnostics \
	scripts/dwm-display-profile \
	scripts/dwm-display-setup \
	scripts/dwm-flow \
	scripts/dwm-keybinds \
	scripts/dwm-keybind-exec \
	scripts/dwm-lock \
	scripts/dwm-lock-watch \
	scripts/dwm-panel-settings \
	scripts/dwm-status \
	scripts/dwm-system-health \
	scripts/dwm-system-management \
	scripts/dwm-polkit \
	scripts/dwm-packages.sh \
	scripts/dwm-oomaya-release \
	scripts/dwm-scratchpad \
	scripts/dwm-screenshot \
	scripts/dwm-settings \
	scripts/dwm-settings-hub \
	scripts/dwm-shell-mode \
	scripts/dwm-settings-display \
	scripts/dwm-settings-display-profiles \
	scripts/dwm-settings-input \
	scripts/dwm-settings-appearance \
	scripts/dwm-settings-font \
	scripts/dwm-settings-personalization \
	scripts/dwm-settings-wallpaper \
	scripts/dwm-settings-theme \
	scripts/dwm-settings-provider \
	scripts/dwm-session-launch \
	scripts/dwm-volume \
	scripts/dwm-weather \
	scripts/dwm-xsettings \
	scripts/dwm-terminal \
	scripts/dwm-utils.sh \
	scripts/dwm-xdg-autostart \
	scripts/install-herdr \
	scripts/nvidia-gpu \
	scripts/nvidia-suspend-test.sh \
	scripts/nvidia-temp \
	scripts/pkg-scan.py \
	scripts/power-management.sh \
	scripts/protonrestart \
	scripts/seed-default-apps.sh \
	scripts/theme-apply.sh \
	scripts/webapp-create \
	scripts/webapp-launch \
	scripts/xdg-enable-autostart.sh \
	scripts/xscreensaver-setup.sh
INSTALL_COMMAND_NAMES = $(notdir ${INSTALL_COMMANDS})
DEFAULT_APP_SHIMS = \
	desktop/dwm-default-file-manager.desktop \
	desktop/dwm-default-browser.desktop \
	desktop/dwm-default-editor.desktop \
	desktop/dwm-default-terminal.desktop
DEFAULT_APP_SHIM_NAMES = $(notdir ${DEFAULT_APP_SHIMS})
PRIVILEGED_HELPERS = scripts/dwm-settings-display-root
PRIVILEGED_HELPER_DIR = ${PREFIX}/libexec/dwm-oomaya

RELEASE_NAME = dwm-oomaya-${VERSION}
RELEASE_ARCHIVE = release/${RELEASE_NAME}.tar.gz
SOURCE_DATE_EPOCH ?= $(shell git log -1 --format=%ct 2>/dev/null || printf '0')

all: dwm ipc tools

.c.o:
	${CC} ${CPPFLAGS} ${CFLAGS} -c $<

${OBJ}: config.h config.mk Makefile
drw.o: drw.h util.h
dwm.o: drw.h util.h tomlparser.h
util.o: util.h
tomlparser.o: tomlparser.h

config.h: config.def.h
	cp config.def.h $@

dwm: check-build-deps ${OBJ}
	${CC} -o $@ ${OBJ} ${LDFLAGS} ${LDLIBS}

check-build-deps:
	@command -v "${PKG_CONFIG}" >/dev/null 2>&1 || { \
		echo "Missing required command: ${PKG_CONFIG}" >&2; \
		exit 1; \
	}
	@missing="$$(for module in ${PKG_MODULES}; do \
		"${PKG_CONFIG}" --exists "$$module" || printf '%s ' "$$module"; \
	done)"; \
	if [ -n "$$missing" ]; then \
		echo "Missing required pkg-config modules: $$missing" >&2; \
		echo "Run ./install.sh or install the matching development packages." >&2; \
		exit 1; \
	fi

check-deps:
	scripts/check-deps.sh

deps install-deps:
	./install.sh --profile=recommended

ipc:
	$(MAKE) -f Makefile.ipc daemon

tools:
	$(MAKE) -f Makefile.ipc tools

test-ipc:
	$(MAKE) -f Makefile.ipc test_all

check-ipc: test-ipc
	status=0; tests/test-x11-bridge.sh || status=$$?; \
		if [ "$$status" -eq 77 ]; then exit 0; fi; \
		exit "$$status"

clean:
	rm -f dwm ${OBJ} *.orig *.rej
	$(MAKE) -f Makefile.ipc clean || true

native:
	$(MAKE) clean
	$(MAKE) OPTIMISATIONS="${NATIVE_OPTIMISATIONS}" all

install:
	if [ -z "${DESTDIR}" ] && [ "$$(id -u)" -eq 0 ] && \
		{ [ -z "${OWNER}" ] || [ "${OWNER}" = root ]; }; then \
		echo "Refusing to install user files as root. Run install-user as the target user." >&2; \
		exit 1; \
	fi
	if [ "$$(id -u)" -eq 0 ] && [ -n "${OWNER}" ] && [ "${OWNER}" != root ]; then \
		test -n "${USER_HOME}" || { echo "USER_HOME could not be determined." >&2; exit 1; }; \
		command -v runuser >/dev/null 2>&1 || { \
			echo "runuser is required to build user-owned sources without root privileges." >&2; \
			exit 1; \
		}; \
		runuser -u "${OWNER}" -- env HOME="${USER_HOME}" $(MAKE) all; \
	else \
		$(MAKE) all; \
	fi
	$(MAKE) install-system
	if [ -z "${DESTDIR}" ]; then \
		if [ "$$(id -u)" -eq 0 ]; then \
			target_user="${OWNER}"; \
			if [ -z "$$target_user" ] || [ "$$target_user" = root ]; then \
				echo "Refusing to install user files as root. Run install-user as the target user." >&2; \
				exit 1; \
			fi; \
			command -v runuser >/dev/null 2>&1 || { \
				echo "runuser is required to install user files without root privileges." >&2; \
				exit 1; \
			}; \
			target_uid="$$(id -u "$$target_user")"; \
			runuser -u "$$target_user" -- env -u DBUS_SESSION_BUS_ADDRESS \
				HOME="${USER_HOME}" XDG_RUNTIME_DIR="/run/user/$$target_uid" \
				$(MAKE) install-user \
				USER_HOME="${USER_HOME}" OWNER="$$target_user" \
				XDG_CONFIG_HOME="${XDG_CONFIG_HOME}" \
				XDG_DATA_HOME="${XDG_DATA_HOME}"; \
		else \
			$(MAKE) install-user; \
		fi; \
	else \
		echo "==> DESTDIR set; skipping user configuration."; \
	fi

install-system:
	@test -x dwm || { echo "dwm is not built. Run make before install-system." >&2; exit 1; }
	@for input in ${SRC} ${OBJ} drw.h util.h tomlparser.h config.h config.mk Makefile; do \
		test -e "$$input" || { echo "dwm build input is missing: $$input. Run make before install-system." >&2; exit 1; }; \
		test ! "$$input" -nt dwm || { echo "dwm is stale. Run make before install-system." >&2; exit 1; }; \
	done
	@test -x tools/oomaya-ctl || { echo "oomaya-ctl is not built. Run make before install-system." >&2; exit 1; }
	$(MAKE) install-cursors
	@echo ""
	@echo "==> Installing system files..."
	install -Dm755 dwm ${DESTDIR}${PREFIX}/bin/dwm
	ln -sf dwm ${DESTDIR}${PREFIX}/bin/dwm-oomaya
	@if [ -f dwm-oomayad ]; then install -Dm755 dwm-oomayad ${DESTDIR}${PREFIX}/bin/dwm-oomayad; fi
	install -Dm755 tools/oomaya-ctl ${DESTDIR}${PREFIX}/bin/oomaya-ctl
	@if [ -f tools/dwm-msg-compat.sh ]; then \
		install -Dm755 tools/dwm-msg-compat.sh ${DESTDIR}${PREFIX}/bin/dwm-msg-compat; \
		ln -sf dwm-msg-compat ${DESTDIR}${PREFIX}/bin/dwm-msg; \
	fi
	@if [ -f systemd/dwm-oomayad.service ]; then \
		sed "s|@PREFIX@|${PREFIX}|g" systemd/dwm-oomayad.service | \
			install -Dm644 /dev/stdin ${DESTDIR}${SYSTEMDUSERDIR}/dwm-oomayad.service; \
	fi
	sed "s/VERSION/${VERSION}/g" dwm.1 | install -Dm644 /dev/stdin ${DESTDIR}${MANPREFIX}/man1/dwm.1
	sed "s|@PREFIX@|${PREFIX}|g" dwm.desktop | \
		install -Dm644 /dev/stdin ${DESTDIR}${XSESSIONSDIR}/dwm.desktop
	@echo "==> Installing default-app launcher shims..."
	for f in ${DEFAULT_APP_SHIMS}; do \
		install -Dm644 "$$f" ${DESTDIR}${DATADIR}/applications/$$(basename "$$f"); \
	done
	@echo "==> Installing scripts to PATH..."
	for f in ${INSTALL_COMMANDS}; do \
		install -Dm755 "$$f" ${DESTDIR}${PREFIX}/bin/$$(basename "$$f"); \
	done
	@echo "==> Installing privileged helpers..."
	for f in ${PRIVILEGED_HELPERS}; do \
		sed "s|@PREFIX@|${PREFIX}|g" "$$f" | \
			install -Dm755 /dev/stdin ${DESTDIR}${PRIVILEGED_HELPER_DIR}/$$(basename "$$f"); \
	done

install-cursors:
	@echo "==> Installing Capitaine cursor themes..."
	rm -rf \
		"${DESTDIR}${DATADIR}/icons/${CAPITAINE_DARK_THEME}" \
		"${DESTDIR}${DATADIR}/icons/${CAPITAINE_LIGHT_THEME}"
	mkdir -p "${DESTDIR}${DATADIR}/icons"
	cp -a "assets/cursors/${CAPITAINE_DARK_THEME}" \
		"${DESTDIR}${DATADIR}/icons/"
	cp -a "assets/cursors/${CAPITAINE_LIGHT_THEME}" \
		"${DESTDIR}${DATADIR}/icons/"
	install -Dm644 assets/cursors/COPYING \
		"${DESTDIR}${CAPITAINE_LICENSE_DIR}/COPYING"

install-local: dwm
	$(MAKE) install-user

DMENU_DIR ?= $(firstword $(wildcard ../dmenu-oomaya ${USER_HOME}/.local/src/dmenu-oomaya))

install-dmenu:
	@if [ -n "${DMENU_DIR}" ] && [ -f "${DMENU_DIR}/Makefile" ]; then \
		echo "==> Building and installing dmenu-oomaya from ${DMENU_DIR}..."; \
		$(MAKE) -C "${DMENU_DIR}" all; \
		$(MAKE) -C "${DMENU_DIR}" install PREFIX="${PREFIX}"; \
	else \
		echo "dmenu-oomaya source not found in ../dmenu-oomaya or ${USER_HOME}/.local/src/dmenu-oomaya." >&2; \
		echo "Run ./install.sh to automatically clone and install dmenu-oomaya." >&2; \
	fi

install-scripts:
	@test -n "${USER_HOME}" || { echo "USER_HOME could not be determined." >&2; exit 1; }
	@test "$$(id -u)" -ne 0 || { echo "Refusing to install user files as root. Run install-scripts as the target user." >&2; exit 1; }
	@echo "==> Installing utility scripts to ${USER_HOME}/.local/bin..."
	@mkdir -p "${USER_HOME}/.local/bin"
	@installed_count=0; \
	for f in scripts/*; do \
		[ -f "$$f" ] || continue; \
		base="$$(basename "$$f")"; \
		case "$$base" in \
			.xinitrc|dwm-settings-display-root|run-tests|configure-build.sh|dev-sync-install.sh|*.orig|*.rej|*.bak|*~) continue ;; \
		esac; \
		if [ -x "$$f" ]; then \
			install -Dm755 "$$f" "${USER_HOME}/.local/bin/$$base"; \
			echo "  [installed] $$base -> ${USER_HOME}/.local/bin/$$base"; \
			installed_count=$$((installed_count + 1)); \
		fi; \
	done; \
	echo "==> Installed $$installed_count utility scripts to ${USER_HOME}/.local/bin."

install-user:
	@test -n "${USER_HOME}" || { echo "USER_HOME could not be determined." >&2; exit 1; }
	@if [ -f dwm ] && [ ! -x tools/oomaya-ctl ]; then \
		echo "oomaya-ctl is not built. Run make before install-user." >&2; \
		exit 1; \
	fi
	@test "$$(id -u)" -ne 0 || { echo "Refusing to install user files as root. Run install-user as the target user." >&2; exit 1; }
	@echo "==> Installing user files for ${OWNER}..."
	@mkdir -p "${USER_HOME}/.local/bin"
	@if [ -f dwm ]; then \
		echo "==> Installing dwm to ${USER_HOME}/.local/bin/dwm..."; \
		install -Dm755 dwm "${USER_HOME}/.local/bin/dwm"; \
	fi
	@if [ -f dwm-oomayad ]; then \
		echo "==> Installing dwm-oomayad to ${USER_HOME}/.local/bin/dwm-oomayad..."; \
		install -Dm755 dwm-oomayad "${USER_HOME}/.local/bin/dwm-oomayad"; \
	fi
	@if [ -f tools/oomaya-ctl ]; then \
		install -Dm755 tools/oomaya-ctl "${USER_HOME}/.local/bin/oomaya-ctl"; \
	fi
	@if [ -f tools/dwm-msg-compat.sh ]; then \
		install -Dm755 tools/dwm-msg-compat.sh "${USER_HOME}/.local/bin/dwm-msg-compat"; \
		ln -sf dwm-msg-compat "${USER_HOME}/.local/bin/dwm-msg"; \
	fi
	@echo "==> Installing scripts to user PATH..."
	$(MAKE) install-scripts USER_HOME="${USER_HOME}" OWNER="${OWNER}"
	@echo "==> Installing default-app launcher shims..."
	for f in ${DEFAULT_APP_SHIMS}; do \
		install -Dm644 "$$f" "${XDG_DATA_HOME}/applications/$$(basename "$$f")"; \
	done
	if [ ! -e "${USER_HOME}/.xinitrc" ]; then \
		install -Dm644 scripts/.xinitrc "${USER_HOME}/.xinitrc"; \
	else \
		echo "  Preserving existing ${USER_HOME}/.xinitrc"; \
	fi
	@echo "==> Syncing local repo to data dir..."
	mkdir -p ${DATA_DIR}
	if [ "$$(realpath .)" != "$$(realpath ${DATA_DIR})" ]; then \
		rm -rf "${DATA_DIR}/config" "${DATA_DIR}/scripts" "${DATA_DIR}/schema" "${DATA_DIR}/examples"; \
		cp -a --no-preserve=ownership config scripts schema examples "${DATA_DIR}/"; \
	fi
	@echo "==> Seeding application config without overwriting user files..."
	mkdir -p ${CFG_DIR}
	for dir in config/*/; do \
		b=$$(basename "$$dir"); \
		dst=${CFG_DIR}/$$b; \
		if [ -L "$$dst" ]; then \
			echo "  Preserving symlink $$dst"; \
			continue; \
		fi; \
		mkdir -p "$$dst"; \
		cp -aL -n --no-preserve=ownership "$$dir"/. "$$dst"/; \
	done
	@echo "==> Seeding dwm-scoped XDG autostart overrides..."
	HOME="${USER_HOME}" XDG_CONFIG_HOME="${XDG_CONFIG_HOME}" \
		XDG_CONFIG_DIRS="${XDG_CONFIG_DIRS}" \
		scripts/seed-autostart-overrides.sh
	@echo "==> Seeding user config (skipping existing files)..."
	mkdir -p ${CFG_DIR}/dwm-oomaya
	test -f ${CFG_DIR}/dwm-oomaya/hotkeys.toml || install -Dm644 config/hotkeys.toml ${CFG_DIR}/dwm-oomaya/hotkeys.toml
	test -f ${CFG_DIR}/dwm-oomaya/themes.toml  || install -Dm644 config/themes.toml  ${CFG_DIR}/dwm-oomaya/themes.toml
	test -f ${CFG_DIR}/dwm-oomaya/window-rules.toml || install -Dm644 config/window-rules.toml ${CFG_DIR}/dwm-oomaya/window-rules.toml
	@echo "==> Seeding default wallpaper (skipping existing file)..."
	mkdir -p "${BG_DIR}"
	if [ -f assets/dwm-oomaya-wallpaper.jpg ] && [ ! -f "${BG_DIR}/dwm-oomaya-wallpaper.jpg" ]; then \
		install -Dm644 assets/dwm-oomaya-wallpaper.jpg "${BG_DIR}/dwm-oomaya-wallpaper.jpg"; \
	fi
	@echo "==> Migrating legacy graphical-session startup..."
	HOME="${USER_HOME}" XDG_CONFIG_HOME="${XDG_CONFIG_HOME}" scripts/migrate-graphical-session.sh
	@echo "==> Installing Meslo font aliases..."
	mkdir -p ${CFG_DIR}/fontconfig/conf.d
	if [ ! -f ${CFG_DIR}/fontconfig/conf.d/50-meslolgs-nerd-font-aliases.conf ]; then \
		{ \
			printf '%s\n' '<?xml version="1.0"?>'; \
			printf '%s\n' '<!DOCTYPE fontconfig SYSTEM "fonts.dtd">'; \
			printf '%s\n' '<fontconfig>'; \
			printf '%s\n' '  <alias>'; \
			printf '%s\n' '    <family>MesloLGS NF</family>'; \
			printf '%s\n' '    <prefer>'; \
			printf '%s\n' '      <family>MesloLGS Nerd Font</family>'; \
			printf '%s\n' '      <family>MesloLGS Nerd Font Mono</family>'; \
			printf '%s\n' '    </prefer>'; \
			printf '%s\n' '  </alias>'; \
			printf '%s\n' '  <alias>'; \
			printf '%s\n' '    <family>MesloLGS Nerd Font</family>'; \
			printf '%s\n' '    <prefer>'; \
			printf '%s\n' '      <family>MesloLGS NF</family>'; \
			printf '%s\n' '      <family>MesloLGS Nerd Font Mono</family>'; \
			printf '%s\n' '    </prefer>'; \
			printf '%s\n' '  </alias>'; \
			printf '%s\n' '  <alias>'; \
			printf '%s\n' '    <family>MesloLGS Nerd Font Mono</family>'; \
			printf '%s\n' '    <prefer>'; \
			printf '%s\n' '      <family>MesloLGS NF</family>'; \
			printf '%s\n' '      <family>MesloLGS Nerd Font</family>'; \
			printf '%s\n' '    </prefer>'; \
			printf '%s\n' '  </alias>'; \
			printf '%s\n' '</fontconfig>'; \
		} > ${CFG_DIR}/fontconfig/conf.d/50-meslolgs-nerd-font-aliases.conf; \
	else \
		echo "  Preserving existing Meslo font alias file."; \
	fi
	fc-cache -f >/dev/null 2>&1 || true
	@echo "==> Fixing executable permissions..."
	find ${DATA_DIR} \( -name '*.sh' -o -name '*.py' \) -print0 | xargs -0 -r chmod +x
	for dir in config/*/; do \
		b=$$(basename $$dir); \
		if [ ! -L "${CFG_DIR}/$$b" ]; then \
			find "${CFG_DIR}/$$b" \( -name '*.sh' -o -name '*.py' \) -print0 2>/dev/null | xargs -0 -r chmod +x; \
		fi; \
	done
	@echo ""
	@echo "  dwm installed successfully."
	@echo "  Log out and select 'dwm', or start with: startx"
	@echo ""

uninstall:
	rm -f ${DESTDIR}${PREFIX}/bin/dwm \
		${DESTDIR}${PREFIX}/bin/dwm-oomaya \
		${DESTDIR}${PREFIX}/bin/dwm-oomayad \
		${DESTDIR}${PREFIX}/bin/oomaya-ctl \
		${DESTDIR}${PREFIX}/bin/dwm-msg-compat \
		${DESTDIR}${PREFIX}/bin/dwm-msg \
		${DESTDIR}${SYSTEMDUSERDIR}/dwm-oomayad.service \
		${DESTDIR}${MANPREFIX}/man1/dwm.1 \
		${DESTDIR}${XSESSIONSDIR}/dwm.desktop
	rm -rf \
		"${DESTDIR}${DATADIR}/icons/${CAPITAINE_DARK_THEME}" \
		"${DESTDIR}${DATADIR}/icons/${CAPITAINE_LIGHT_THEME}" \
		"${DESTDIR}${CAPITAINE_LICENSE_DIR}"
	for name in ${INSTALL_COMMAND_NAMES}; do \
		rm -f ${DESTDIR}${PREFIX}/bin/$$name; \
	done
	for name in ${DEFAULT_APP_SHIM_NAMES}; do \
		rm -f ${DESTDIR}${DATADIR}/applications/$$name; \
	done
	rm -f ${DESTDIR}${PRIVILEGED_HELPER_DIR}/dwm-settings-display-root

release: dwm
	@work="$$(mktemp -d)"; \
	trap 'rm -rf "$$work"' EXIT; \
	root="$$work/${RELEASE_NAME}"; \
	mkdir -p "$$root" release; \
	install -Dm755 dwm "$$root/dwm"; \
	install -Dm644 LICENSE "$$root/LICENSE"; \
	install -Dm644 scripts/.xinitrc "$$root/.xinitrc"; \
	sed "s|@PREFIX@|${PREFIX}|g" dwm.desktop > "$$root/dwm.desktop"; \
	cp -a assets config desktop scripts "$$root/"; \
	find "$$root" -exec touch -h -d "@${SOURCE_DATE_EPOCH}" {} +; \
	tar --sort=name \
		--mtime="@${SOURCE_DATE_EPOCH}" \
		--owner=0 --group=0 --numeric-owner \
		--format=ustar \
		-C "$$work" -cf - "${RELEASE_NAME}" | gzip -n > "${RELEASE_ARCHIVE}"; \
	echo "==> Created ${RELEASE_ARCHIVE}"

check-shell:
	shellcheck --severity=warning install.sh scripts/dwm-accessibility-settings scripts/dwm-default-apps scripts/dwm-diagnostics scripts/dwm-display-profile scripts/dwm-display-setup scripts/dwm-lock scripts/dwm-lock-watch scripts/dwm-keybinds scripts/dwm-panel-settings scripts/dwm-settings scripts/dwm-settings-hub scripts/dwm-shell-mode scripts/dwm-settings-appearance scripts/dwm-settings-font scripts/dwm-settings-personalization scripts/dwm-settings-wallpaper scripts/dwm-settings-theme scripts/dwm-settings-provider scripts/dwm-session-launch scripts/dwm-status scripts/dwm-system-health scripts/dwm-terminal scripts/dwm-xdg-autostart scripts/dwm-xsettings scripts/install-herdr scripts/run-tests scripts/webapp-launch scripts/*.sh tests/*.sh

check-format:
	@if command -v shfmt >/dev/null 2>&1; then \
		shfmt -d install.sh scripts/dwm-accessibility-settings scripts/dwm-default-apps scripts/dwm-diagnostics scripts/dwm-display-profile scripts/dwm-display-setup scripts/dwm-lock scripts/dwm-lock-watch scripts/dwm-keybinds scripts/dwm-panel-settings scripts/dwm-settings scripts/dwm-settings-hub scripts/dwm-shell-mode scripts/dwm-settings-appearance scripts/dwm-settings-font scripts/dwm-settings-personalization scripts/dwm-settings-wallpaper scripts/dwm-settings-theme scripts/dwm-settings-provider scripts/dwm-session-launch scripts/dwm-status scripts/dwm-system-health scripts/dwm-terminal scripts/dwm-xdg-autostart scripts/dwm-xsettings scripts/install-herdr scripts/run-tests scripts/webapp-launch scripts/*.sh tests/*.sh; \
	else \
		echo "shfmt not found, skipping format check (installed in CI)."; \
	fi

check-session-guards:
	tests/test-autostart.sh
	tests/test-autostop.sh

check-session-migration:
	tests/test-graphical-session-migration.sh

check-webapp-launch:
	tests/test-webapp-launch.sh

check-screenshot:
	tests/test-dwm-screenshot.sh

check-release-helper:
	tests/test-release-helper.sh

check-xvfb-runtime: all
	status=0; tests/test-xvfb-runtime.sh || status=$$?; \
		if [ "$$status" -eq 77 ]; then exit 0; fi; \
		exit "$$status"

check-build-config:
	tests/test-configure-build.sh

check-dev-sync-install:
	tests/test-dev-sync-install.sh

check-terminal:
	tests/test-dwm-terminal.sh

check-hotkeys:
	scripts/validate-hotkeys config/hotkeys.toml

check-oomaya-config:
	tests/test-oomaya-config.sh

check-docs-drift:
	scripts/oomaya-gen-docs --check

check-herdr-install:
	tests/test-install-herdr.sh

check-lock:
	tests/test-dwm-lock.sh

check-default-apps:
	tests/test-dwm-default-apps.sh

check-xdg-autostart:
	tests/test-dwm-xdg-autostart.sh

check-display-profile:
	tests/test-dwm-display-profile.sh

check-display-setup:
	tests/test-dwm-display-setup.sh

check-diagnostics:
	tests/test-dwm-diagnostics.sh

check-status:
	tests/test-dwm-status.sh
	tests/test-dwm-weather.sh

check-ipc-tools:
	tests/test-ipc-tools-build.sh

check-audio-consumers: ipc tools
	tests/test-audio-consumers.sh

check-ipc-watch: ipc tools
	tests/test-ipc-watch.sh

check-monitor-tags:
	tests/test-monitor-tag-switching.sh

check-accessibility:
	tests/test-dwm-accessibility-settings.sh

check-system-health:
	tests/test-system-health.sh

check-system-management:
	/usr/bin/python3 tests/test-system-management.py

check-settings:
	tests/test-settings.sh
	tests/test-settings-input.sh
	tests/test-dwm-controlcenter.sh
	tests/test-dwm-shell-mode.sh
	python3 tests/test-display-profiles.py
	$(MAKE) check-settings-display-security

check-settings-display-security:
	@status=0; tests/test-settings-display-security.sh || status=$$?; \
		if [ "$$status" -eq 77 ]; then exit 0; fi; \
		exit "$$status"

check-appearance:
	tests/test-dwm-settings-appearance.sh
	tests/test-dwm-settings-appearance-inventory.sh
	tests/test-dwm-settings-font.sh
	tests/test-dwm-settings-personalization.sh
	tests/test-dwm-settings-wallpaper.sh
	tests/test-dwm-settings-theme.sh
	tests/test-dwm-xsettings.sh

check-lightdm-config:
	tests/test-lightdm-config.sh

check-fedora-platform:
	@$(call run_managed_test,tests/test-fedora-platform.sh)

check-fedora-packages:
	tests/test-fedora-packages.sh

check-packaging:
	tests/test-packaging.sh

check-install: check-install-manifest

check-install-manifest: all
	@set -eu; \
	stage="$$(mktemp -d)"; \
	before="$$(mktemp)"; \
	after="$$(mktemp)"; \
	actual="$$(mktemp)"; \
	expected="$$(mktemp)"; \
	trap 'rm -rf "$$stage" "$$before" "$$after" "$$actual" "$$expected"' EXIT; \
	install -Dm644 /dev/null "$$stage/pre-existing"; \
	find "$$stage" \( -type f -o -type l \) -printf '%P\n' | sort > "$$before"; \
	$(MAKE) install-system \
		DESTDIR="$$stage" PREFIX=/usr XSESSIONSDIR=/usr/share/xsessions; \
	{ \
		printf '%s\n' \
			pre-existing \
			usr/bin/dwm \
			usr/bin/dwm-oomaya \
			usr/libexec/dwm-oomaya/dwm-settings-display-root \
			usr/share/man/man1/dwm.1 \
			usr/share/xsessions/dwm.desktop; \
		if [ -f dwm-oomayad ]; then printf 'usr/bin/dwm-oomayad\n'; fi; \
		printf 'usr/bin/oomaya-ctl\n'; \
		if [ -f tools/dwm-msg-compat.sh ]; then printf 'usr/bin/dwm-msg\nusr/bin/dwm-msg-compat\n'; fi; \
		if [ -f systemd/dwm-oomayad.service ]; then printf 'usr/lib/systemd/user/dwm-oomayad.service\n'; fi; \
		for name in ${INSTALL_COMMAND_NAMES}; do \
			printf 'usr/bin/%s\n' "$$name"; \
		done; \
		find "assets/cursors/${CAPITAINE_DARK_THEME}" \
			\( -type f -o -type l \) \
			-printf 'usr/share/icons/${CAPITAINE_DARK_THEME}/%P\n'; \
		find "assets/cursors/${CAPITAINE_LIGHT_THEME}" \
			\( -type f -o -type l \) \
			-printf 'usr/share/icons/${CAPITAINE_LIGHT_THEME}/%P\n'; \
		printf '%s\n' \
			usr/share/licenses/dwm-oomaya/capitaine-cursors/COPYING; \
	} | sort > "$$expected"; \
	find "$$stage" \( -type f -o -type l \) -printf '%P\n' | sort > "$$actual"; \
	cmp "$$expected" "$$actual"; \
	for name in dwm ${INSTALL_COMMAND_NAMES}; do \
		test -x "$$stage/usr/bin/$$name"; \
	done; \
	test -x "$$stage/usr/libexec/dwm-oomaya/dwm-settings-display-root"; \
	grep -Fqx 'Exec=/usr/bin/dwm' \
		"$$stage/usr/share/xsessions/dwm.desktop"; \
	test -f "$$stage/usr/share/icons/${CAPITAINE_DARK_THEME}/cursors/default"; \
	test -f "$$stage/usr/share/icons/${CAPITAINE_LIGHT_THEME}/cursors/default"; \
	$(MAKE) uninstall \
		DESTDIR="$$stage" PREFIX=/usr XSESSIONSDIR=/usr/share/xsessions; \
	find "$$stage" \( -type f -o -type l \) -printf '%P\n' | sort > "$$after"; \
	cmp "$$before" "$$after"; \
	echo "==> Install manifest and uninstall symmetry validated."

check-install-preservation:
	tests/test-install-preservation.sh

check-test-runner:
	@$(call run_managed_test,tests/test-run-tests.sh)

release-check: all
	@set -eu; \
	first="$$(mktemp)"; \
	listing="$$(mktemp)"; \
	trap 'rm -f "$$first" "$$listing"' EXIT; \
	$(MAKE) release; \
	test -f "${RELEASE_ARCHIVE}"; \
	cp "${RELEASE_ARCHIVE}" "$$first"; \
	$(MAKE) release; \
	cmp "$$first" "${RELEASE_ARCHIVE}"; \
	tar -tzf "${RELEASE_ARCHIVE}" > "$$listing"; \
	grep -Fqx '${RELEASE_NAME}/dwm' "$$listing"; \
	grep -Fqx '${RELEASE_NAME}/LICENSE' "$$listing"; \
	grep -Fqx '${RELEASE_NAME}/dwm.desktop' "$$listing"; \
	grep -Fqx '${RELEASE_NAME}/.xinitrc' "$$listing"; \
	grep -Fqx '${RELEASE_NAME}/config/' "$$listing"; \
	grep -Fqx '${RELEASE_NAME}/scripts/' "$$listing"; \
	grep -Fqx '${RELEASE_NAME}/assets/' "$$listing"; \
	if grep -Eq '(^|/)config\.h$$|\.o$$' "$$listing"; then \
		echo "Release archive contains local configuration or object files." >&2; \
		exit 1; \
	fi; \
	tar -xOzf "${RELEASE_ARCHIVE}" '${RELEASE_NAME}/dwm.desktop' | \
		grep -Fqx 'Exec=${PREFIX}/bin/dwm'; \
	echo "==> Release archive validated."

check-core: all
	$(MAKE) check-ipc
	$(MAKE) check-shell
	$(MAKE) check-format
	$(MAKE) check-build-config
	$(MAKE) check-hotkeys
	$(MAKE) check-oomaya-config
	$(MAKE) check-docs-drift
	$(MAKE) check-fedora-platform
	$(MAKE) check-dev-sync-install
	$(MAKE) check-default-apps
	$(MAKE) check-xdg-autostart
	$(MAKE) check-diagnostics
	$(MAKE) check-status
	$(MAKE) check-ipc-tools
	$(MAKE) check-audio-consumers
	$(MAKE) check-ipc-watch
	$(MAKE) check-settings
	$(MAKE) check-appearance
	$(MAKE) check-display-profile
	$(MAKE) check-display-setup
	$(MAKE) check-monitor-tags
	$(MAKE) check-terminal
	$(MAKE) check-herdr-install
	$(MAKE) check-lock
	$(MAKE) check-session-guards
	$(MAKE) check-session-migration
	$(MAKE) check-webapp-launch
	$(MAKE) check-screenshot
	$(MAKE) check-release-helper
	$(MAKE) check-fedora-packages
	$(MAKE) check-packaging
	$(MAKE) check-install
	$(MAKE) check-install-preservation
	$(MAKE) check-test-runner
	$(MAKE) check-lightdm-config
	$(MAKE) check-xvfb-runtime
	$(MAKE) release-check

check-system: all
	$(MAKE) check-system-health
	$(MAKE) check-system-management

check-all: check-core

check:
	$(MAKE) clean
	$(MAKE) all
	$(MAKE) check-core

.PHONY: clean all tools check check-core check-ipc check-ipc-tools check-audio-consumers check-ipc-watch check-all check-appearance check-system check-accessibility check-build-config check-build-deps check-default-apps check-xdg-autostart check-dev-sync-install \
	check-test-runner \
	check-display-profile check-display-setup check-fedora-packages check-packaging check-fedora-platform check-format check-install \
	check-herdr-install check-install-manifest check-install-preservation check-lock \
	check-session-guards check-session-migration check-screenshot check-release-helper check-shell check-webapp-launch check-diagnostics check-status check-system-health check-system-management check-settings \
	check-lightdm-config check-terminal check-hotkeys check-oomaya-config check-docs-drift check-xvfb-runtime check-deps deps install-deps install install-system install-user install-scripts \
	install-cursors native release release-check uninstall
