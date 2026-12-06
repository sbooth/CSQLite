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
 ** The public interface of the CSQLite module.
 **
 ** sqlite3.h only declares some interfaces when the matching SQLITE_ENABLE_
 ** option is defined. SwiftPM passes the options set by package traits when
 ** compiling this package's own sources but not to clients importing the
 ** module, so define the options here while including sqlite3.h. The
 ** interfaces are then always declared but only defined when the
 ** corresponding trait is enabled; using one without its trait fails to link.
 **
 ** The options are undefined again afterwards so they don't leak to clients.
 */

#ifndef CSQLITE_H
#define CSQLITE_H

#if !defined(SQLITE_ENABLE_NORMALIZE)
# define SQLITE_ENABLE_NORMALIZE 1
# define CSQLITE_UNDEF_SQLITE_ENABLE_NORMALIZE
#endif
#if !defined(SQLITE_ENABLE_PREUPDATE_HOOK)
# define SQLITE_ENABLE_PREUPDATE_HOOK 1
# define CSQLITE_UNDEF_SQLITE_ENABLE_PREUPDATE_HOOK
#endif
#if !defined(SQLITE_ENABLE_SESSION)
# define SQLITE_ENABLE_SESSION 1
# define CSQLITE_UNDEF_SQLITE_ENABLE_SESSION
#endif

#include "sqlite3.h"

#if defined(CSQLITE_UNDEF_SQLITE_ENABLE_NORMALIZE)
# undef SQLITE_ENABLE_NORMALIZE
# undef CSQLITE_UNDEF_SQLITE_ENABLE_NORMALIZE
#endif
#if defined(CSQLITE_UNDEF_SQLITE_ENABLE_PREUPDATE_HOOK)
# undef SQLITE_ENABLE_PREUPDATE_HOOK
# undef CSQLITE_UNDEF_SQLITE_ENABLE_PREUPDATE_HOOK
#endif
#if defined(CSQLITE_UNDEF_SQLITE_ENABLE_SESSION)
# undef SQLITE_ENABLE_SESSION
# undef CSQLITE_UNDEF_SQLITE_ENABLE_SESSION
#endif

#endif /* !CSQLITE_H */
