/* Typemaps: Lua table <-> GQueue of char*
   (the queue is a Queue<string>; see the comment in gqueue.i) */

/* Lua table -> GQueue of char* (elements are g_strdup'd, owned) */
%typemap(in) GQueue *q {
    if (!lua_istable(L, $input)) {
        return luaL_error(L, "Expected a table of strings");
    }
    $1 = g_queue_new();
    lua_pushnil(L);
    while (lua_next(L, $input) != 0) {
        const char *s = lua_tostring(L, -1);
        $1 = g_queue_push_tail($1, g_strdup(s));
        lua_pop(L, 1);
    }
}

/* the GQueue created above owns its char* elements */
%typemap(freearg) GQueue *q {
    if ($1) g_queue_free_full($1, g_free);
}

/* const char * -> Lua string. The pointer points into the input queue
   (Front borrows it), so copy it with lua_pushstring - do NOT free it. */
%typemap(out) const char * {
    lua_pushstring(L, $1);
    SWIG_arg++;
}
