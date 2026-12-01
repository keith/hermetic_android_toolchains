"""Checks that a generated SDK platform filegroup contains framework inputs."""

def _platform_files_test_impl(ctx):
    files = ctx.attr.platform_files[DefaultInfo].files.to_list()
    paths = [file.path for file in files]
    source_properties = ctx.file.source_properties.path

    if source_properties not in paths:
        fail("{} does not contain {}".format(ctx.attr.platform_files.label, source_properties))
    has_framework_resources = False
    for path in paths:
        if "/data/res/" in path:
            has_framework_resources = True
            break
    if not has_framework_resources:
        fail("{} does not contain framework data/res resources".format(ctx.attr.platform_files.label))

    ctx.actions.write(ctx.outputs.executable, "#!/bin/sh\nexit 0\n", is_executable = True)
    return [DefaultInfo(executable = ctx.outputs.executable)]

platform_files_test = rule(
    implementation = _platform_files_test_impl,
    attrs = {
        "platform_files": attr.label(mandatory = True),
        "source_properties": attr.label(allow_single_file = True, mandatory = True),
    },
    test = True,
)
