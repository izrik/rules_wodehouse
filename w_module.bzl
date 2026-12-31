
WModuleInfo = provider(
    fields = ['srcs'],
)

launcher_template = """\
#!/bin/bash
set -euo pipefail
RUNFILES="${{RUNFILES_DIR:-$0.runfiles}}"
INTERPRETER="$RUNFILES/{interpreter}"
export WODEHOUSEPATH="$(dirname "$INTERPRETER")"
exec "$INTERPRETER" "$RUNFILES/{file_to_run}" "$@"
"""

def _rlocationpath(ctx, file):
    if file.short_path.startswith("../"):
        return file.short_path[3:]
    return ctx.workspace_name + "/" + file.short_path

def _w_module_impl(ctx):
    tc = ctx.toolchains["//:toolchain_type"]
    print('using toolchain\'s interpreter at {}'.format(tc.interpreter.path))
    launcher = ctx.actions.declare_file('{}-launcher'.format(ctx.label.name))
    launcher_src = launcher_template.format(
        interpreter = _rlocationpath(ctx, tc.interpreter),
        file_to_run = _rlocationpath(ctx, ctx.files.srcs[0]),
    )
    ctx.actions.write(
        output = launcher,
        content = launcher_src,
        is_executable = True,
    )
    runfiles = ctx.runfiles(
        files = ctx.files.srcs + [tc.interpreter],
        transitive_files = tc.supporting_files,
    )
    runfiles = runfiles.merge(tc.interpreter_runfiles)
    return [
        DefaultInfo(
            executable = launcher,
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
