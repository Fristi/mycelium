fn main() {
    // Pre-render glyphs into the binary: the hub needs no font files or fontconfig.
    let config = slint_build::CompilerConfiguration::new()
        .embed_resources(slint_build::EmbedResourcesKind::EmbedForSoftwareRenderer);
    slint_build::compile_with_config("ui/status.slint", config).expect("failed to compile ui/status.slint");
}
