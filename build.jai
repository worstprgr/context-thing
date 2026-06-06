


build :: () {
    args := get_build_options().compile_time_command_line;

    args_program_run     := array_find(args, "run");
    args_build_release   := array_find(args, "release");

    w := compiler_create_workspace();
    if !w {
        log("Workspace creation failed.");
        return;
    }

    set_build_options_dc(.{ do_output = false });

    print("The workspace w is %\n", w);
    make_directory_if_it_does_not_exist("bin");
    make_directory_if_it_does_not_exist("bin/debug");
    make_directory_if_it_does_not_exist("bin/release");

    target_options := get_build_options(w);
    target_options.output_executable_name = "program";


    if args_build_release {
        build_release(w, *target_options);
    } else {
        build_debug(w, *target_options);
    }

    /** Building test lib */
    #if OS == .WINDOWS {
        EXTRA :: string.["/DIMPLEMENTATION"];
    } else {
        EXTRA :: string.["-DIMPLEMENTATION"];
    }

    if !build_cpp_static_lib("liblib", "lib.c", debug=true, extra=EXTRA) {
        log_error("Building lib.c failed");
        compiler_set_workspace_status(.FAILED);
        return;
    }

    {
        using opts: Generate_Bindings_Options;
        array_add(*library_search_paths,"./");
        array_add(*libraries, { filename = "liblib" });
        array_add(*source_files, "lib.c");

        if !generate_bindings(opts, "lib.jai") {
            log_error("Failed to generated bindings from lib.c");
            compiler_set_workspace_status(.FAILED);
            return;
        }
    }

    compiler_begin_intercept(w);
    add_build_file(tprint("%main.jai", #filepath), w);

    compiler_response := message_loop(w);
    compiler_end_intercept(w);

    if !compiler_response {
        log("Compiler response failed.");
        return;
    }

    if args_program_run then run_build_result_of_workspace(w);
}

build_debug :: (w: Workspace, target_options: *Build_Options) {
    log("Choosing debug options...");
    target_options.backend =.X64;
    target_options.output_path = "bin/debug";
    set_optimization(target_options, Optimization_Type.DEBUG, true);
    set_build_options(target_options.*, w);
}

build_release :: (w: Workspace, target_options: *Build_Options) {
    log("Choosing release options...");
    target_options.backend = .LLVM;
    target_options.output_path = "bin/release";
    set_optimization(target_options, Optimization_Type.VERY_OPTIMIZED);
    set_build_options(target_options.*, w);
}

message_loop :: (w: Workspace) -> success: bool {
    while true {
        message := compiler_wait_for_message();
        if !message continue;

        if message.kind == {
        case .COMPLETE;
            message_complete := cast(*Message_Complete) message;
            return message_complete.error_code == 0;
        }
    }
    return false;
}

main :: () {}

#run build();


#import "Basic";
#import "Compiler";
#import "File";
#import "Autorun";
#import "BuildCpp";
#import "Bindings_Generator";

