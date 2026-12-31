
def _w_toolchain_impl(ctx):
    return [
        platform_common.ToolchainInfo(
            interpreter = ctx.executable.interpreter,
            interpreter_runfiles = ctx.attr.interpreter[DefaultInfo].default_runfiles,
            supporting_files = ctx.attr.supporting_files[DefaultInfo].files,
        ),
    ]

w_toolchain = rule(
    implementation = _w_toolchain_impl,
    attrs = {
        "interpreter": attr.label(
            executable = True,
            cfg = "target",
            mandatory = True,
        ),
        "supporting_files": attr.label(
            allow_files = True,
            mandatory = True,
        ),
    },
)
