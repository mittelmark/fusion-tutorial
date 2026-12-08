// build.rs - compile the C code that `make rust-run` generated next to
// Cargo.toml and link glib-2.0, all with plain std (no `cc`/`pkg-config`
// crates, so the build needs no network access).

use std::process::Command;
use std::path::PathBuf;

fn pkg_config(flags: &str) -> String {
    let output = Command::new("pkg-config")
        .arg(flags)
        .arg("glib-2.0")
        .output()
        .expect("pkg-config");
    assert!(output.status.success(), "pkg-config {flags} glib-2.0 failed");
    String::from_utf8(output.stdout)
        .expect("pkg-config output")
        .trim()
        .to_string()
}

fn main() {
    let out_dir = PathBuf::from(std::env::var("OUT_DIR").expect("OUT_DIR is set by cargo"));

    // compile the generated C file (it sits in the crate root directory,
    // not in src/, and is produced by the Makefile before cargo runs)
    let c_source = std::path::Path::new("xqueue.c");
    if !c_source.exists() {
        panic!(
            "xqueue.c not found in the crate root - run `make rust-run` first (it invokes `fut`)"
        );
    }
    let c_object = out_dir.join("xqueue.o");
    let c_lib = out_dir.join("libxqueue.a");

    let cflags = pkg_config("--cflags");
    let cflag_args: Vec<&str> = cflags.split_whitespace().collect();
    let c_result = Command::new("cc")
        .arg("-fPIC") // the final cargo binary is PIE; C code must be position-independent
        .arg("-c")
        .arg(c_source)
        .arg("-o")
        .arg(&c_object)
        .args(&cflag_args)
        .status()
        .expect("cc (compiling xqueue.c)");
    if !c_result.success() {
        panic!("cc failed to compile xqueue.c");
    }

    let ar_result = Command::new("ar")
        .args(["crs"])
        .arg(&c_lib)
        .arg(&c_object)
        .status()
        .expect("ar");
    if !ar_result.success() {
        panic!("ar failed to archive xqueue.o");
    }

    // hand the link directives off to the compiler: the static archive plus
    // the glib search dirs / libraries parsed out of `pkg-config --libs`
    println!("cargo:rustc-link-search=native={}", out_dir.display());
    println!("cargo:rustc-link-lib=static=xqueue");
    for flag in pkg_config("--libs").split_whitespace() {
        if let Some(dir) = flag.strip_prefix("-L") {
            println!("cargo:rustc-link-search=native={}", dir);
        } else if let Some(lib) = flag.strip_prefix("-l") {
            println!("cargo:rustc-link-lib={}", lib);
        }
    }

    println!("cargo:rerun-if-changed=xqueue.c");
    println!("cargo:rerun-if-changed=build.rs");
}
