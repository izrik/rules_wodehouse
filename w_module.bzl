
WModuleInfo = provider(
    fields = ['srcs'],
)

exe_template = """\
#!/bin/bash
{interpreter_path} {file_to_run} "$@"
"""

def _w_module_impl(ctx):
    winfo = ctx.toolchains["//:toolchain_type"].winfo
    print('using toolchain\'s interpreter at {}'.format(winfo.interpreter_path))
    exe = ctx.actions.declare_file('{}-exe'.format(ctx.label.name))
    exe_src = exe_template.format(
        interpreter_path = winfo.interpreter_path,
        file_to_run = ctx.files.srcs[0].path,
    )
    ctx.actions.write(exe, exe_src, is_executable = True)
    runfiles = ctx.runfiles(files = ctx.files.srcs)
    return [
        DefaultInfo(
            executable = exe,
            runfiles = runfiles,
        ),
        WModuleInfo(
            srcs = ctx.attr.srcs
        ),
    ]

w_module = rule(
    implementation = _w_module_impl,
    executable = True,
    attrs = {
        'srcs': attr.label_list(
            allow_files = True,
        ),
    },
    toolchains = ["//:toolchain_type"],
    provides = [DefaultInfo, WModuleInfo],
)
