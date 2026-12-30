
load("//:winfo.bzl", "WInfo")

def _w_toolchain_impl(ctx):
    toolchain_info = platform_common.ToolchainInfo(
        winfo = WInfo(
            interpreter_path = ctx.attr.interpreter_path,
        ),
    )
    return [toolchain_info]

w_toolchain = rule(
    implementation = _w_toolchain_impl,
    attrs = {
        "interpreter_path": attr.string(),
    },
)
