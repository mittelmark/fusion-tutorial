/* Typemaps: Lua table <-> GArray of int */

%{
/* lua_objlen was renamed to lua_rawlen in Lua 5.2 */
#if LUA_VERSION_NUM >= 502
#define xlist_objlen(L,i) lua_rawlen(L, i)
#else
#define xlist_objlen(L,i) lua_objlen(L, i)
#endif
%}

/* Lua table -> GArray of int */
%typemap(in) GArray * {
    if (!lua_istable(L, $input)) {
        return luaL_error(L, "Expected a table of integers");
    }
    $1 = g_array_new(FALSE, FALSE, sizeof(int));
    lua_Integer n = (lua_Integer) xlist_objlen(L, $input);
    for (lua_Integer i = 1; i <= n; i++) {
        lua_rawgeti(L, $input, i);
        if (!lua_isnumber(L, -1)) {
            g_array_free($1, TRUE);
            lua_pop(L, 1);
            return luaL_error(L, "List element at index %d is not a number", (int) i);
        }
        int value = (int) lua_tointeger(L, -1);
        lua_pop(L, 1);
        g_array_append_val($1, value);
    }
}

/* the GArray created above is only borrowed for the call */
%typemap(freearg) GArray * {
    if ($1) g_array_free($1, TRUE);
}

/* GArray of int -> Lua table */
%typemap(out) GArray * {
    lua_Integer n = (lua_Integer) $1->len;
    lua_createtable(L, (int) n, 0);
    for (lua_Integer i = 0; i < n; i++) {
        lua_pushinteger(L, (lua_Integer) g_array_index($1, int, i));
        lua_rawseti(L, -2, i + 1); /* the table is below the value just pushed */
    }
    if ($1) g_array_free($1, TRUE);
    SWIG_arg++;
}
