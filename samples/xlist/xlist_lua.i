/* Typemaps: Lua table <-> GArray of int / bool / double
   (the conversion is chosen by parameter name, see the comment in xlist.i) */

%{
/* lua_objlen was renamed to lua_rawlen in Lua 5.2 */
#if LUA_VERSION_NUM >= 502
#define xlist_objlen(L,i) lua_rawlen(L, i)
#else
#define xlist_objlen(L,i) lua_objlen(L, i)
#endif
%}

/* Lua table -> GArray of int */
%typemap(in) GArray *x {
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

/* Lua table of booleans -> GArray of bool (1 byte, not glib's gboolean) */
%typemap(in) GArray *flags {
    if (!lua_istable(L, $input)) {
        return luaL_error(L, "Expected a table of booleans");
    }
    $1 = g_array_new(FALSE, FALSE, sizeof(bool));
    lua_Integer n = (lua_Integer) xlist_objlen(L, $input);
    for (lua_Integer i = 1; i <= n; i++) {
        lua_rawgeti(L, $input, i);
        if (!lua_isboolean(L, -1)) {
            g_array_free($1, TRUE);
            lua_pop(L, 1);
            return luaL_error(L, "List element at index %d is not a boolean", (int) i);
        }
        bool value = lua_toboolean(L, -1);
        lua_pop(L, 1);
        g_array_append_val($1, value);
    }
}

/* Lua table of numbers -> GArray of double */
%typemap(in) GArray *xs {
    if (!lua_istable(L, $input)) {
        return luaL_error(L, "Expected a table of numbers");
    }
    $1 = g_array_new(FALSE, FALSE, sizeof(double));
    lua_Integer n = (lua_Integer) xlist_objlen(L, $input);
    for (lua_Integer i = 1; i <= n; i++) {
        lua_rawgeti(L, $input, i);
        if (!lua_isnumber(L, -1)) {
            g_array_free($1, TRUE);
            lua_pop(L, 1);
            return luaL_error(L, "List element at index %d is not a number", (int) i);
        }
        double value = lua_tonumber(L, -1);
        lua_pop(L, 1);
        g_array_append_val($1, value);
    }
}

/* the GArray created above is only borrowed for the call */
%typemap(freearg) GArray *x, GArray *flags, GArray *xs {
    if ($1) g_array_free($1, TRUE);
}

/* SWIG's Lua backend returns every scalar through lua_pushnumber, so an
   int result prints as "1.0" in Lua 5.4 while integer literals print as
   "1" - push ints as integers to keep the output identical across targets */
%typemap(out) int {
    lua_pushinteger(L, (lua_Integer) result);
    SWIG_arg++;
}

/* GArray of int -> Lua table (out typemaps cannot be scoped, see xlist.i) */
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
