/* Typemaps: Lua table <-> XQueue of char*
   (the queue is a Queue<string>; see the comment in xqueue.i) */

/* Lua table -> XQueue of char* (elements are g_strdup'd, owned) */
%typemap(in) GQueue *q {
    if (!lua_istable(L, $input)) {
        return luaL_error(L, "Expected a table of strings");
    }
    $1 = g_queue_new();
    lua_pushnil(L);
    while (lua_next(L, $input) != 0) {
        const char *s = lua_tostring(L, -1);
        if (s == NULL) {
            lua_pop(L, 1); /* on error the freearg typemap below frees $1 */
            SWIG_Lua_pusherrstring(L, "List element is not a string");
            SWIG_fail;
        }
        g_queue_push_tail($1, g_strdup(s));
        lua_pop(L, 1);
    }
}

/* the GQueue created above owns its char* elements */
%typemap(freearg) GQueue *q {
    if ($1) g_queue_free_full($1, g_free);
}

/* SWIG's Lua backend returns every scalar through lua_pushnumber, so an
   int result prints as "4.0" in Lua 5.4 while integer literals print as
   "4" - push ints as integers to keep the output identical across targets */
%typemap(out) int {
    lua_pushinteger(L, (lua_Integer) result);
    SWIG_arg++;
}

/* const char * -> Lua string. The pointer points into the input queue
   (Front borrows it), so copy it with lua_pushstring - do NOT free it. */
%typemap(out) const char * {
    lua_pushstring(L, $1);
    SWIG_arg++;
}
