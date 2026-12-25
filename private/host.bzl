"""Which Linux hosts the SDK and NDK toolchains run on."""

ALLOW_ANY_LINUX_CPU_ENV = "HERMETIC_ANDROID_ALLOW_ANY_LINUX_CPU"

def _hermetic_android_host_impl(rctx):
    # The Linux SDK and NDK are x86_64 only. Other CPUs can run them with
    # binfmt_misc and qemu-user set up, so they're opt-in.
    any_cpu = rctx.getenv(ALLOW_ANY_LINUX_CPU_ENV) in ["1", "true"]
    constraints = ["@platforms//os:linux"]
    if not any_cpu:
        constraints.append("@platforms//cpu:x86_64")
    rctx.file("BUILD.bazel", "")
    rctx.file("defs.bzl", "LINUX_HOST_CONSTRAINTS = {}\n".format(repr(constraints)))

_hermetic_android_host = repository_rule(
    implementation = _hermetic_android_host_impl,
    environ = [ALLOW_ANY_LINUX_CPU_ENV],
)

def _android_host_impl(module_ctx):
    _hermetic_android_host(name = "hermetic_android_host")
    return module_ctx.extension_metadata(reproducible = True)

android_host = module_extension(
    implementation = _android_host_impl,
    environ = [ALLOW_ANY_LINUX_CPU_ENV],
)
