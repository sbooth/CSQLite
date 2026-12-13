/*
 ** 2026-12-05
 **
 ** The author disclaims copyright to this source code.  In place of
 ** a legal notice, here is a blessing:
 **
 **    May you do good and not evil.
 **    May you find forgiveness for yourself and forgive others.
 **    May you share freely, never taking more than you give.
 **
 ******************************************************************************
 **
 ** Included at the top of sqlite3.c via SQLITE_CUSTOM_INCLUDE.
 **
 ** Package traits are unified (OR'd) across the dependency graph and
 ** `.when(traits:)` cannot express negation or precedence, so options
 ** that take a value are resolved here from additive trait markers.
 */

/*
 ** Threading mode: the most thread-safe mode requested by any package in
 ** the graph wins (serialized > multi-thread > single-thread).
 ** An explicit -DSQLITE_THREADSAFE (e.g. via `swift build -Xcc`) takes precedence.
 ** See https://sqlite.org/threadsafe.html
 */
#if !defined(SQLITE_THREADSAFE)
# if defined(CSQLITE_TRAIT_THREADSAFE_SERIALIZED)
#  define SQLITE_THREADSAFE 1
# elif defined(CSQLITE_TRAIT_THREADSAFE_MULTITHREAD)
#  define SQLITE_THREADSAFE 2
# else
#  define SQLITE_THREADSAFE 0
# endif
#endif

/*
 ** Double-quoted string literals: SQLITE_DQS is a bitmask (0x1 = allowed in
 ** DML, 0x2 = allowed in DDL), so each trait sets its own bit. With neither
 ** trait double-quoted string literals are disallowed (SQLITE_DQS=0).
 ** An explicit -DSQLITE_DQS (e.g. via `swift build -Xcc`) takes precedence.
 ** See https://sqlite.org/quirks.html#dblquote
 */
#if !defined(SQLITE_DQS)
# if defined(CSQLITE_TRAIT_ALLOW_DQS_IN_DML) && defined(CSQLITE_TRAIT_ALLOW_DQS_IN_DDL)
#  define SQLITE_DQS 3
# elif defined(CSQLITE_TRAIT_ALLOW_DQS_IN_DDL)
#  define SQLITE_DQS 2
# elif defined(CSQLITE_TRAIT_ALLOW_DQS_IN_DML)
#  define SQLITE_DQS 1
# else
#  define SQLITE_DQS 0
# endif
#endif

/*
 ** Expression tree depth: SQLITE_MAX_EXPR_DEPTH=0 compiles out depth
 ** tracking, so sqlite3_limit(SQLITE_LIMIT_EXPR_DEPTH) has no effect and
 ** cannot be restored at runtime. Enabling the trait leaves SQLite's
 ** default limit in place; if any package in the graph needs it, it wins.
 ** An explicit -DSQLITE_MAX_EXPR_DEPTH (e.g. via `swift build -Xcc`) takes precedence.
 ** See https://sqlite.org/limits.html#max_expr_depth
 */
#if !defined(CSQLITE_TRAIT_LIMIT_EXPR_DEPTH) && !defined(SQLITE_MAX_EXPR_DEPTH)
# define SQLITE_MAX_EXPR_DEPTH 0
#endif

/*
 ** Omitted features: each SQLITE_OMIT_ option is defined unless a package
 ** in the graph enables the corresponding trait to include the feature.
 ** An explicit -DSQLITE_OMIT_ (e.g. via `swift build -Xcc`) is left as is.
 ** See https://sqlite.org/compile.html#_options_to_omit_features
 */
#if !defined(CSQLITE_TRAIT_INCLUDE_DECLTYPE) && !defined(SQLITE_OMIT_DECLTYPE)
# define SQLITE_OMIT_DECLTYPE 1
#endif
#if !defined(CSQLITE_TRAIT_INCLUDE_DEPRECATED) && !defined(SQLITE_OMIT_DEPRECATED)
# define SQLITE_OMIT_DEPRECATED 1
#endif
#if !defined(CSQLITE_TRAIT_INCLUDE_PROGRESS_CALLBACK) && !defined(SQLITE_OMIT_PROGRESS_CALLBACK)
# define SQLITE_OMIT_PROGRESS_CALLBACK 1
#endif
#if !defined(CSQLITE_TRAIT_INCLUDE_SHARED_CACHE) && !defined(SQLITE_OMIT_SHARED_CACHE)
# define SQLITE_OMIT_SHARED_CACHE 1
#endif
#if !defined(CSQLITE_TRAIT_INCLUDE_AUTOINIT) && !defined(SQLITE_OMIT_AUTOINIT)
# define SQLITE_OMIT_AUTOINIT 1
#endif

/*
 ** LIKE and GLOB on BLOBs: SQLITE_LIKE_DOESNT_MATCH_BLOBS is defined unless
 ** a package in the graph enables the trait to allow BLOB operands.
 ** An explicit -DSQLITE_LIKE_DOESNT_MATCH_BLOBS (e.g. via `swift build -Xcc`) is left as is.
 ** See https://sqlite.org/compile.html#like_doesnt_match_blobs
 */
#if !defined(CSQLITE_TRAIT_LIKE_MATCHES_BLOBS) && !defined(SQLITE_LIKE_DOESNT_MATCH_BLOBS)
# define SQLITE_LIKE_DOESNT_MATCH_BLOBS 1
#endif

/*
 ** Result subtypes: SQLITE_STRICT_SUBTYPE=1 makes sqlite3_result_subtype()
 ** an error in functions not registered with SQLITE_RESULT_SUBTYPE. It is
 ** defined unless a package in the graph enables the trait to relax it.
 ** An explicit -DSQLITE_STRICT_SUBTYPE (e.g. via `swift build -Xcc`) takes precedence.
 ** See https://sqlite.org/compile.html#strict_subtype
 */
#if !defined(CSQLITE_TRAIT_ALLOW_NON_STRICT_SUBTYPE) && !defined(SQLITE_STRICT_SUBTYPE)
# define SQLITE_STRICT_SUBTYPE 1
#endif

/*
 ** Defaults that can be changed at runtime: the trait sets SQLite's default,
 ** which sqlite3_config(SQLITE_CONFIG_MEMSTATUS), PRAGMA synchronous, or
 ** PRAGMA foreign_keys can still override.
 ** An explicit -D (e.g. via `swift build -Xcc`) takes precedence.
 ** See https://sqlite.org/compile.html#default_memstatus,
 ** https://sqlite.org/compile.html#default_wal_synchronous,
 ** and https://sqlite.org/compile.html#default_foreign_keys
 */
#if defined(CSQLITE_TRAIT_DEFAULT_MEMSTATUS_0) && !defined(SQLITE_DEFAULT_MEMSTATUS)
# define SQLITE_DEFAULT_MEMSTATUS 0
#endif
#if defined(CSQLITE_TRAIT_DEFAULT_WAL_SYNCHRONOUS_1) && !defined(SQLITE_DEFAULT_WAL_SYNCHRONOUS)
# define SQLITE_DEFAULT_WAL_SYNCHRONOUS 1
#endif
#if defined(CSQLITE_TRAIT_DEFAULT_FOREIGN_KEYS_1) && !defined(SQLITE_DEFAULT_FOREIGN_KEYS)
# define SQLITE_DEFAULT_FOREIGN_KEYS 1
#endif

/*
 ** Temporary stack allocation with alloca().
 ** See https://sqlite.org/compile.html#use_alloca
 */
#if defined(CSQLITE_TRAIT_USE_ALLOCA) && !defined(SQLITE_USE_ALLOCA)
# define SQLITE_USE_ALLOCA 1
#endif
