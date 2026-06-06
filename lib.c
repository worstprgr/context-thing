
typedef int (*git_treewalk_cb_stub)(const char *root, const void *entry, void *payload);

void git_tree_walk_stub(git_treewalk_cb_stub callback, void *payload);

#ifdef IMPLEMENTATION
void git_tree_walk_stub(git_treewalk_cb_stub callback, void *payload) {
    const char *fake_roots[] = { "", "src/", "src/foo/" };
    for (int i = 0; i < 3; i++) {
        int ret = callback(fake_roots[i], 0, payload);
        if (ret != 0) break;
    }
}
#endif // IMPLEMENTATION

