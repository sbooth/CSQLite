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
# if defined(CSQLITE_TRAIT_DQS_DML) && defined(CSQLITE_TRAIT_DQS_DDL)
#  define SQLITE_DQS 3
# elif defined(CSQLITE_TRAIT_DQS_DDL)
#  define SQLITE_DQS 2
# elif defined(CSQLITE_TRAIT_DQS_DML)
#  define SQLITE_DQS 1
# else
#  define SQLITE_DQS 0
# endif
#endif
