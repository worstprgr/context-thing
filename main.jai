

// jai build.jai - run


main :: () {
    git_tree_walk_stub(visit_entries, null);
}


#scope_file


visit_entries :: (root: *u8, entry: *void, user_data: *void) -> s32 #c_call {
    /** If enabled, it prints multiple times (and crashes) */
    //! coconut_png := 420691337;

    push_context { log("Yoooo"); }
    return 0;
}


#import "Basic";
#load "lib.jai";

