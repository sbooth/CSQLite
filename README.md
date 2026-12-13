# CSQLite

[![](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Fsbooth%2FCSQLite%2Fbadge%3Ftype%3Dswift-versions)](https://swiftpackageindex.com/sbooth/CSQLite)
[![](https://img.shields.io/endpoint?url=https%3A%2F%2Fswiftpackageindex.com%2Fapi%2Fpackages%2Fsbooth%2FCSQLite%2Fbadge%3Ftype%3Dplatforms)](https://swiftpackageindex.com/sbooth/CSQLite)

[SQLite](https://sqlite.org/index.html) packaged for the [Swift Package Manager](https://swift.org/package-manager/).

The package contains the [SQLite amalgamation](https://sqlite.org/amalgamation.html) built using the [recommended compile-time options](https://sqlite.org/compile.html#recommended_compile_time_options).

The default build configuration includes the [carray extension](https://sqlite.org/carray.html), [FTS5 extension](https://sqlite.org/fts5.html), built-in [SQL math functions](https://sqlite.org/lang_mathfunc.html), [percentile extension](https://www.sqlite.org/src/file/ext/misc/percentile.c), [R\*Tree index extension](https://sqlite.org/rtree.html), [database snapshots](https://sqlite.org/c3ref/snapshot.html), [sqlite_stmt table](https://www.sqlite.org/stmt.html), and [sqlite_stat4 table](https://sqlite.org/fileformat2.html#stat4tab).

Additionally, the [decimal](https://sqlite.org/floatingpoint.html#the_decimal_c_extension), [ieee754](https://sqlite.org/floatingpoint.html#the_ieee754_c_extension), [series](https://www.sqlite.org/src/file/ext/misc/series.c), [sha3](https://www.sqlite.org/src/file/ext/misc/shathree.c), and [uuid](https://www.sqlite.org/src/file/ext/misc/uuid.c) extensions are statically linked.

The package also includes [shims](Sources/CSQLite/include/csqlite_shims.h) for various C functions not easily accessible from Swift.

## Customization

For Swift 6.1 and later the build configuration and features may be customized using package traits.

### Compile-Time Options

The defaults reflect the SQLite [recommended compile-time options](https://sqlite.org/compile.html#recommended_compile_time_options).

#### [Threading Mode](https://sqlite.org/threadsafe.html)

The `THREADSAFE_` traits select the [threading mode](https://sqlite.org/threadsafe.html). If both are enabled `SQLITE_THREADSAFE=1`.

| Package Trait | Sets |
| --- | --- |
| *(neither)* | `SQLITE_THREADSAFE=0` (single-thread) |
| THREADSAFE_MULTITHREAD | `SQLITE_THREADSAFE=2` (multi-thread) |
| THREADSAFE_SERIALIZED | `SQLITE_THREADSAFE=1` (serialized) |

The SQLite default is `SQLITE_THREADSAFE=1` but the SQLite recommended value is `SQLITE_THREADSAFE=0`.

##### Single-Thread Mode

SQLite is unsafe to use in more than a single thread at once.

##### Multi-Thread Mode

SQLite can be safely used by multiple threads provided that no single database connection nor any object derived from database connection, such as a prepared statement, is used in two or more threads at the same time.

##### Serialized Mode

SQLite can be safely used by multiple threads.

#### [Double-Quoted Strings](https://sqlite.org/quirks.html#dblquote)

The `ALLOW_DQS_IN_DML` and `ALLOW_DQS_IN_DDL` traits allow double-quoted string literals in DML and DDL statements, respectively. Each sets one bit of [SQLITE_DQS](https://sqlite.org/compile.html#dqs).

| Package Trait | Sets |
| --- | --- |
| *(neither)* | `SQLITE_DQS=0` |
| ALLOW_DQS_IN_DML | `SQLITE_DQS=1` |
| ALLOW_DQS_IN_DDL | `SQLITE_DQS=2` |
| ALLOW_DQS_IN_DML and ALLOW_DQS_IN_DDL | `SQLITE_DQS=3` |

The SQLite default is `SQLITE_DQS=3` but the SQLite recommended value is `SQLITE_DQS=0`.

#### Other Settings

These traits set an SQLite option. Without them SQLite's default applies. The `DEFAULT_` options only set defaults, which can still be changed at runtime.

| Package Trait | Default | Sets |
| --- | :---: | --- |
| DEFAULT_FOREIGN_KEYS_1 | | [SQLITE_DEFAULT_FOREIGN_KEYS=1](https://sqlite.org/compile.html#default_foreign_keys) |
| DEFAULT_MEMSTATUS_0 | Y | [SQLITE_DEFAULT_MEMSTATUS=0](https://sqlite.org/compile.html#default_memstatus) |
| DEFAULT_WAL_SYNCHRONOUS_1 | Y | [SQLITE_DEFAULT_WAL_SYNCHRONOUS=1](https://sqlite.org/compile.html#default_wal_synchronous) |
| USE_ALLOCA | | [SQLITE_USE_ALLOCA](https://sqlite.org/compile.html#use_alloca) |

#### Restrictions and Omitted Features

By default CSQLite defines the following options, which restrict SQLite's behavior or omit features. Enabling a trait leaves its option undefined, so SQLite's default applies.

| Package Trait | Without the trait, CSQLite defines |
| --- | --- |
| ALLOW_NON_STRICT_SUBTYPE | [SQLITE_STRICT_SUBTYPE=1](https://sqlite.org/compile.html#strict_subtype) |
| INCLUDE_AUTOINIT | [SQLITE_OMIT_AUTOINIT](https://sqlite.org/compile.html#omit_autoinit) |
| INCLUDE_DECLTYPE | [SQLITE_OMIT_DECLTYPE](https://sqlite.org/compile.html#omit_decltype) |
| INCLUDE_DEPRECATED | [SQLITE_OMIT_DEPRECATED](https://sqlite.org/compile.html#omit_deprecated) |
| INCLUDE_PROGRESS_CALLBACK | [SQLITE_OMIT_PROGRESS_CALLBACK](https://sqlite.org/compile.html#omit_progress_callback) |
| INCLUDE_SHARED_CACHE | [SQLITE_OMIT_SHARED_CACHE](https://sqlite.org/compile.html#omit_shared_cache) |
| LIKE_MATCHES_BLOBS | [SQLITE_LIKE_DOESNT_MATCH_BLOBS](https://sqlite.org/compile.html#like_doesnt_match_blobs) |
| LIMIT_EXPR_DEPTH | [SQLITE_MAX_EXPR_DEPTH=0](https://sqlite.org/limits.html#max_expr_depth) |

##### Result Subtypes

With `SQLITE_STRICT_SUBTYPE=1`, an application-defined SQL function that calls `sqlite3_result_subtype()` raises an error unless it was registered with `SQLITE_RESULT_SUBTYPE`. Enable `ALLOW_NON_STRICT_SUBTYPE` if you use functions that set subtypes without that flag.

##### Omitted Features

`ENABLE_COLUMN_METADATA` enables `INCLUDE_DECLTYPE` since SQLite does not allow `SQLITE_OMIT_DECLTYPE` with `SQLITE_ENABLE_COLUMN_METADATA`. Without `INCLUDE_AUTOINIT`, `sqlite3_initialize()` must be called before using SQLite.

##### LIKE and GLOB on BLOBs

With `SQLITE_LIKE_DOESNT_MATCH_BLOBS`, `LIKE` and `GLOB` are always false when either operand is a BLOB. This lets the LIKE optimization scan an index once instead of twice. Enable `LIKE_MATCHES_BLOBS` if you need `LIKE` or `GLOB` to match BLOB values.

##### Expression Depth

`SQLITE_MAX_EXPR_DEPTH=0` compiles out expression depth checking and makes `sqlite3_limit(db, SQLITE_LIMIT_EXPR_DEPTH, n)` a no-op. Enable `LIMIT_EXPR_DEPTH` if you execute untrusted SQL and want to limit expression depth to guard against stack overflow.

### Features

The following traits enable commonly-used SQLite features by defining the corresponding SQLite option:

| Package Trait | Default | SQLite Option |
| --- | :---: | --- |
| ENABLE_BYTECODE_VTAB | | [SQLITE_ENABLE_BYTECODE_VTAB](https://sqlite.org/bytecodevtab.html) |
| ENABLE_CARRAY | Y | [SQLITE_ENABLE_CARRAY](https://sqlite.org/carray.html) |
| ENABLE_COLUMN_METADATA | | [SQLITE_ENABLE_COLUMN_METADATA](https://sqlite.org/c3ref/column_database_name.html) |
| ENABLE_DBPAGE_VTAB | | [SQLITE_ENABLE_DBPAGE_VTAB](https://sqlite.org/dbpage.html) |
| ENABLE_DBSTAT_VTAB | | [SQLITE_ENABLE_DBSTAT_VTAB](https://sqlite.org/dbstat.html) |
| ENABLE_FTS4 | | [SQLITE_ENABLE_FTS4](https://sqlite.org/fts3.html) |
| ENABLE_FTS5 | Y | [SQLITE_ENABLE_FTS5](https://sqlite.org/fts5.html) |
| ENABLE_GEOPOLY | | [SQLITE_ENABLE_GEOPOLY](https://sqlite.org/geopoly.html) |
| ENABLE_MATH_FUNCTIONS | Y | [SQLITE_ENABLE_MATH_FUNCTIONS](https://sqlite.org/lang_mathfunc.html) |
| ENABLE_MEMORY_MANAGEMENT | | [SQLITE_ENABLE_MEMORY_MANAGEMENT](https://sqlite.org/c3ref/release_memory.html) |
| ENABLE_NORMALIZE | | [SQLITE_ENABLE_NORMALIZE](https://sqlite.org/c3ref/expanded_sql.html) |
| ENABLE_PERCENTILE | Y | [SQLITE_ENABLE_PERCENTILE](https://sqlite.org/percentile.html) |
| ENABLE_PREUPDATE_HOOK | | [SQLITE_ENABLE_PREUPDATE_HOOK](https://sqlite.org/c3ref/preupdate_blobwrite.html) |
| ENABLE_RTREE | Y | [SQLITE_ENABLE_RTREE](https://sqlite.org/rtree.html) |
| ENABLE_SESSION | | [SQLITE_ENABLE_SESSION](https://sqlite.org/sessionintro.html) |
| ENABLE_SNAPSHOT | Y | [SQLITE_ENABLE_SNAPSHOT](https://sqlite.org/c3ref/snapshot.html) |
| ENABLE_STAT4 | Y | [SQLITE_ENABLE_STAT4](https://sqlite.org/fileformat2.html#stat4tab) |
| ENABLE_STMT_SCANSTATUS | | [SQLITE_ENABLE_STMT_SCANSTATUS](https://sqlite.org/c3ref/stmt_scanstatus.html) |
| ENABLE_STMTVTAB | Y | [SQLITE_ENABLE_STMTVTAB](https://sqlite.org/stmt.html) |

> [!NOTE]
> The `ENABLE_SESSION` trait also enables the `ENABLE_PREUPDATE_HOOK` trait.

`ENABLE_STMT_SCANSTATUS` adds a run-time cost to every statement, even when the statistics are not used, so SQLite recommends it only for diagnostic and debugging builds.

## License

SQLite is in the [public domain](https://sqlite.org/copyright.html).
