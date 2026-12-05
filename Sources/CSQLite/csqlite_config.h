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
 ** `.when(traits:)` cannot express negation or precedence, so the
 ** threading mode is resolved here. The most thread-safe mode requested
 ** by any package in the graph wins (serialized > multi-thread > single-thread).
 ** See https://sqlite.org/threadsafe.html
 */

#if defined(CSQLITE_TRAIT_THREADSAFE_SERIALIZED)
# define SQLITE_THREADSAFE 1
#elif defined(CSQLITE_TRAIT_THREADSAFE_MULTITHREAD)
# define SQLITE_THREADSAFE 2
#else
# define SQLITE_THREADSAFE 0
#endif
