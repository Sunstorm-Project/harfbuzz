PKG_CODE="SSThbz"
VERSION="14.1.0"
URL="https://github.com/harfbuzz/harfbuzz/releases/download/${VERSION}/harfbuzz-${VERSION}.tar.xz"
SHA256="ee0eb3a1da2c5a28147f12dff55f6c7d60aeeeb29ac7ef334eabe84c8476c105"

build_harfbuzz() {
    banner "Building: harfbuzz ${VERSION}"
    local staging_destination="${STAGING}/harfbuzz"
    local source_directory="${WORK}/harfbuzz-${VERSION}"
    rm -rf "$staging_destination" "${source_directory}"

    ensure_deps harfbuzz

    download "${URL}" "${SOURCES}/harfbuzz-${VERSION}.tar.xz"
    verify_sha256 "${SOURCES}/harfbuzz-${VERSION}.tar.xz" "${SHA256}"
    cd "$WORK" && tar xf "${SOURCES}/harfbuzz-${VERSION}.tar.xz"

    # harfbuzz 3.0+ is meson-only. harfbuzz 14.1.0 requires
    # glib >= 2.30, so the pinned glib 2.56.4 satisfies that.
    # Option translation:
    #   --with-glib      → -Dglib=enabled
    #   --with-freetype  → -Dfreetype=enabled
    #   --without-cairo  → -Dcairo=disabled (we could enable once
    #                      cairo meson migration lands)
    #   --without-icu    → -Dicu=disabled
    #   --without-graphite2 → -Dgraphite2=disabled (already default)
    #
    # Also disable tests, utilities, docs, introspection (cross-
    # compile can't run target binaries for tests, we don't need
    # the CLI utilities shipped, and gtk-doc/introspection
    # toolchains aren't set up here).
    #
    # -Dharfrust=disabled because Rust has no SPARC target and
    # -Dfontations=disabled because it's the Rust fontations crate.
    std_meson_build harfbuzz "${source_directory}" "$staging_destination" \
        -Dglib=enabled \
        -Dgobject=enabled \
        -Dfreetype=enabled \
        -Dcairo=disabled \
        -Dicu=disabled \
        -Dgraphite2=disabled \
        -Dharfrust=disabled \
        -Dfontations=disabled \
        -Dtests=disabled \
        -Dutilities=disabled \
        -Ddocs=disabled \
        -Dintrospection=disabled

    # Stage for downstream (pango needs harfbuzz)
    cp -rP "${staging_destination}${PREFIX}/lib"/libharfbuzz*.so* "${SYSROOT}${PREFIX}/lib/" 2>/dev/null || true
    cp -r  "${staging_destination}${PREFIX}/include"/* "${SYSROOT}${PREFIX}/include/" 2>/dev/null || true
    mkdir -p "${SYSROOT}${PREFIX}/lib/pkgconfig"
    cp "${staging_destination}${PREFIX}/lib/pkgconfig"/harfbuzz*.pc \
        "${SYSROOT}${PREFIX}/lib/pkgconfig/" 2>/dev/null || true

    pkg_staging "${PKG_CODE}" "${VERSION}" "${staging_destination}" "${PACKAGES_DIR}/harfbuzz"
}
