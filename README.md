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

The following traits are used to specify the build configuration and the defaults reflect the SQLite [recommended compile-time options](https://sqlite.org/compile.html#recommended_compile_time_options):

| Package Trait | Default | SQLite Option | Setting |
| --- | :---: | --- | --- |
| DQS_DML | | [SQLITE_DQS](https://sqlite.org/compile.html#dqs) | With: bit 0x1 set<br>Without: bit 0x1 clear |
| DQS_DDL | | [SQLITE_DQS](https://sqlite.org/compile.html#dqs) | With: bit 0x2 set<br>Without: bit 0x2 clear |
| THREADSAFE_MULTITHREAD | | [SQLITE_THREADSAFE](https://sqlite.org/compile.html#threadsafe) | With: `2`<br>Without: `0` |
| THREADSAFE_SERIALIZED | | [SQLITE_THREADSAFE](https://sqlite.org/compile.html#threadsafe) | With: `1`<br>Without: `0` (`2` with THREADSAFE_MULTITHREAD) |
| DEFAULT_MEMSTATUS_0 | Y | [SQLITE_DEFAULT_MEMSTATUS](https://sqlite.org/compile.html#default_memstatus) | With: `0`<br>Without: not defined |
| DEFAULT_WAL_SYNCHRONOUS_1 | Y | [SQLITE_DEFAULT_WAL_SYNCHRONOUS](https://sqlite.org/compile.html#default_wal_synchronous) | With: `1`<br>Without: not defined |
| LIKE_MATCHES_BLOBS | | [SQLITE_LIKE_DOESNT_MATCH_BLOBS](https://sqlite.org/compile.html#like_doesnt_match_blobs) | With: not defined<br>Without: defined |
| LIMIT_EXPR_DEPTH | | [SQLITE_MAX_EXPR_DEPTH](https://sqlite.org/limits.html#max_expr_depth) | With: not defined (default `1000`)<br>Without: `0` |
| DECLTYPE | | [SQLITE_OMIT_DECLTYPE](https://sqlite.org/compile.html#omit_decltype) | With: not defined<br>Without: defined |
| DEPRECATED | | [SQLITE_OMIT_DEPRECATED](https://sqlite.org/compile.html#omit_deprecated) | With: not defined<br>Without: defined |
| PROGRESS_CALLBACK | | [SQLITE_OMIT_PROGRESS_CALLBACK](https://sqlite.org/compile.html#omit_progress_callback) | With: not defined<br>Without: defined |
| SHARED_CACHE | | [SQLITE_OMIT_SHARED_CACHE](https://sqlite.org/compile.html#omit_shared_cache) | With: not defined<br>Without: defined |
| USE_ALLOCA | | [SQLITE_USE_ALLOCA](https://sqlite.org/compile.html#use_alloca) | With: defined<br>Without: not defined |
| AUTOINIT | | [SQLITE_OMIT_AUTOINIT](https://sqlite.org/compile.html#omit_autoinit) | With: not defined<br>Without: defined |
| NON_STRICT_SUBTYPE | | [SQLITE_STRICT_SUBTYPE](https://sqlite.org/compile.html#strict_subtype) | With: not defined<br>Without: `1` |

#### [Double-Quoted Strings](https://sqlite.org/quirks.html#dblquote)

The `DQS_` traits allow double-quoted string literals in DML and DDL statements, respectively. With neither trait enabled double-quoted string literals are disallowed (`SQLITE_DQS=0`). The traits are additive; enabling both gives `SQLITE_DQS=3`.

The SQLite default is `SQLITE_DQS=3` but the SQLite recommended value is `SQLITE_DQS=0`.

#### [Threading Mode](https://sqlite.org/threadsafe.html)

The `THREADSAFE_` traits select the [threading mode](https://sqlite.org/threadsafe.html). With neither trait enabled SQLite is built in single-thread mode (`SQLITE_THREADSAFE=0`).

The SQLite default is `SQLITE_THREADSAFE=1` but the SQLite recommended value is `SQLITE_THREADSAFE=0`.

#### [Expression Depth Limit](https://sqlite.org/limits.html#max_expr_depth)

Without the `LIMIT_EXPR_DEPTH` trait SQLite is built with `SQLITE_MAX_EXPR_DEPTH=0`, which compiles out expression depth checking and makes `sqlite3_limit(db, SQLITE_LIMIT_EXPR_DEPTH, n)` a no-op. Enable the trait if you execute untrusted SQL and want to limit expression depth to guard against stack overflow.

The SQLite default is `SQLITE_MAX_EXPR_DEPTH=1000` but the SQLite recommended value is `SQLITE_MAX_EXPR_DEPTH=0`.

#### [LIKE and GLOB on BLOBs](https://sqlite.org/compile.html#like_doesnt_match_blobs)

Without the `LIKE_MATCHES_BLOBS` trait SQLite is built with `SQLITE_LIKE_DOESNT_MATCH_BLOBS`, so `LIKE` and `GLOB` are always false when either operand is a BLOB. This lets the LIKE optimization scan an index once instead of twice. Enable the trait if you need `LIKE` or `GLOB` to match BLOB values.

#### [Result Subtypes](https://sqlite.org/compile.html#strict_subtype)

Without the `NON_STRICT_SUBTYPE` trait SQLite is built with `SQLITE_STRICT_SUBTYPE=1`, so an application-defined SQL function that calls `sqlite3_result_subtype()` raises an error unless it was registered with `SQLITE_RESULT_SUBTYPE`. Enable the trait if you use functions that set subtypes without that flag.

#### [Omitted Features](https://sqlite.org/compile.html#_options_to_omit_features)

Without the `DECLTYPE`, `DEPRECATED`, `PROGRESS_CALLBACK`, `SHARED_CACHE`, and `AUTOINIT` traits the corresponding `SQLITE_OMIT_` option is defined and the feature is omitted. Enable a trait to include the feature; if any package in the dependency graph enables it, it is included. `ENABLE_COLUMN_METADATA` enables `DECLTYPE` since SQLite does not allow `SQLITE_OMIT_DECLTYPE` with `SQLITE_ENABLE_COLUMN_METADATA`.

Without `AUTOINIT`, `sqlite3_initialize()` must be called before using SQLite.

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
| ENABLE_NORMALIZE | | [SQLITE_ENABLE_NORMALIZE](https://sqlite.org/c3ref/expanded_sql.html) |
| ENABLE_PERCENTILE | Y | [SQLITE_ENABLE_PERCENTILE](https://sqlite.org/percentile.html) |
| ENABLE_PREUPDATE_HOOK | | [SQLITE_ENABLE_PREUPDATE_HOOK](https://sqlite.org/c3ref/preupdate_blobwrite.html) |
| ENABLE_RTREE | Y | [SQLITE_ENABLE_RTREE](https://sqlite.org/rtree.html) |
| ENABLE_SESSION | | [SQLITE_ENABLE_SESSION](https://sqlite.org/sessionintro.html) |
| ENABLE_SNAPSHOT | Y | [SQLITE_ENABLE_SNAPSHOT](https://sqlite.org/c3ref/snapshot.html) |
| ENABLE_STMTVTAB | Y | [SQLITE_ENABLE_STMTVTAB](https://sqlite.org/stmt.html) |
| ENABLE_STAT4 | Y | [SQLITE_ENABLE_STAT4](https://sqlite.org/fileformat2.html#stat4tab) |

> [!NOTE]
> The `ENABLE_SESSION` trait also sets the `ENABLE_PREUPDATE_HOOK` trait.

## License

SQLite is in the [public domain](https://sqlite.org/copyright.html).
