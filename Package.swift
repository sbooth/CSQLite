// swift-tools-version:6.1

/*
 ** 2022-02-25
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
 ** Swift Package Manager manifest for the CSQLite package.
 */

import PackageDescription

/// Compile-time options
/// - seealso: [Recommended Compile-time Options](https://sqlite.org/compile.html#recommended_compile_time_options)
let compileTimeOptions: [CSetting] = [
	.define("SQLITE_CUSTOM_INCLUDE", to: "csqlite_config.h"),
	// https://sqlite.org/compile.html#dqs
	.define("CSQLITE_TRAIT_ALLOW_DQS_IN_DML", .when(traits: ["ALLOW_DQS_IN_DML"])),
	.define("CSQLITE_TRAIT_ALLOW_DQS_IN_DDL", .when(traits: ["ALLOW_DQS_IN_DDL"])),
	// https://sqlite.org/compile.html#threadsafe
	.define("CSQLITE_TRAIT_THREADSAFE_MULTITHREAD", .when(traits: ["THREADSAFE_MULTITHREAD"])),
	.define("CSQLITE_TRAIT_THREADSAFE_SERIALIZED", .when(traits: ["THREADSAFE_SERIALIZED"])),
	// https://sqlite.org/compile.html#default_memstatus
	.define("CSQLITE_TRAIT_DEFAULT_MEMSTATUS_0", .when(traits: ["DEFAULT_MEMSTATUS_0"])),
	// https://sqlite.org/compile.html#default_wal_synchronous
	.define("CSQLITE_TRAIT_DEFAULT_WAL_SYNCHRONOUS_1", .when(traits: ["DEFAULT_WAL_SYNCHRONOUS_1"])),
	// https://sqlite.org/compile.html#default_foreign_keys
	.define("CSQLITE_TRAIT_DEFAULT_FOREIGN_KEYS_1", .when(traits: ["DEFAULT_FOREIGN_KEYS_1"])),
	// https://sqlite.org/compile.html#like_doesnt_match_blobs
	.define("CSQLITE_TRAIT_LIKE_MATCHES_BLOBS", .when(traits: ["LIKE_MATCHES_BLOBS"])),
	// https://sqlite.org/limits.html#max_expr_depth
	.define("CSQLITE_TRAIT_LIMIT_EXPR_DEPTH", .when(traits: ["LIMIT_EXPR_DEPTH"])),
	// https://sqlite.org/compile.html#omit_decltype
	.define("CSQLITE_TRAIT_INCLUDE_DECLTYPE", .when(traits: ["INCLUDE_DECLTYPE"])),
	// https://sqlite.org/compile.html#omit_deprecated
	.define("CSQLITE_TRAIT_INCLUDE_DEPRECATED", .when(traits: ["INCLUDE_DEPRECATED"])),
	// https://sqlite.org/compile.html#omit_progress_callback
	.define("CSQLITE_TRAIT_INCLUDE_PROGRESS_CALLBACK", .when(traits: ["INCLUDE_PROGRESS_CALLBACK"])),
	// https://sqlite.org/compile.html#omit_shared_cache
	.define("CSQLITE_TRAIT_INCLUDE_SHARED_CACHE", .when(traits: ["INCLUDE_SHARED_CACHE"])),
	// https://sqlite.org/compile.html#use_alloca
	.define("CSQLITE_TRAIT_USE_ALLOCA", .when(traits: ["USE_ALLOCA"])),
	// https://sqlite.org/compile.html#omit_autoinit
	.define("CSQLITE_TRAIT_INCLUDE_AUTOINIT", .when(traits: ["INCLUDE_AUTOINIT"])),
	// https://sqlite.org/compile.html#strict_subtype
	.define("CSQLITE_TRAIT_ALLOW_NON_STRICT_SUBTYPE", .when(traits: ["ALLOW_NON_STRICT_SUBTYPE"])),
]

/// Platform configuration
/// - seealso: [Platform Configuration](https://sqlite.org/compile.html#_platform_configuration)
let platformConfiguration: [CSetting] = [
	.define("HAVE_ISNAN", to: "1"),
	// 'strchrnul' is available on linux since glibc 2.1.1 (1999-05-24)
	.define("HAVE_STRCHRNUL", to: "1", .when(platforms: [.linux])),
	// 'strchrnul' is only available on macOS 15.4, iOS 18.4, tvOS 18.4, watchOS 11.4
	// and there is no way to specify a version in the build settings condition platform
	.define("HAVE_UTIME", to: "1"),
]

/// Features
/// - seealso: [Options To Enable Features Normally Turned Off](https://sqlite.org/compile.html#_options_to_enable_features_normally_turned_off)
let features: [CSetting] = [
	// These are passed with -D rather than resolved in csqlite_config.h because
	// sqlite3.h and the bundled extensions also test some of them (for example
	// SQLITE_ENABLE_SESSION and SQLITE_ENABLE_MATH_FUNCTIONS), and the header is
	// only included by sqlite3.c.

	// https://sqlite.org/bytecodevtab.html
	.define("SQLITE_ENABLE_BYTECODE_VTAB", .when(traits: ["ENABLE_BYTECODE_VTAB"])),
	// https://sqlite.org/carray.html
	.define("SQLITE_ENABLE_CARRAY", .when(traits: ["ENABLE_CARRAY"])),
	// https://sqlite.org/c3ref/column_database_name.html
	.define("SQLITE_ENABLE_COLUMN_METADATA", .when(traits: ["ENABLE_COLUMN_METADATA"])),
	// https://sqlite.org/dbpage.html
	.define("SQLITE_ENABLE_DBPAGE_VTAB", .when(traits: ["ENABLE_DBPAGE_VTAB"])),
	// https://sqlite.org/dbstat.html
	.define("SQLITE_ENABLE_DBSTAT_VTAB", .when(traits: ["ENABLE_DBSTAT_VTAB"])),
	// https://sqlite.org/fts3.html
	.define("SQLITE_ENABLE_FTS4", .when(traits: ["ENABLE_FTS4"])),
	// https://sqlite.org/fts5.html
	.define("SQLITE_ENABLE_FTS5", .when(traits: ["ENABLE_FTS5"])),
	// https://sqlite.org/geopoly.html
	.define("SQLITE_ENABLE_GEOPOLY", .when(traits: ["ENABLE_GEOPOLY"])),
//	.define("SQLITE_ENABLE_ICU", .when(traits: ["ENABLE_ICU"])),
	// https://sqlite.org/lang_mathfunc.html
	.define("SQLITE_ENABLE_MATH_FUNCTIONS", .when(traits: ["ENABLE_MATH_FUNCTIONS"])),
	// https://sqlite.org/c3ref/release_memory.html
	.define("SQLITE_ENABLE_MEMORY_MANAGEMENT", .when(traits: ["ENABLE_MEMORY_MANAGEMENT"])),
	// https://sqlite.org/c3ref/expanded_sql.html
	.define("SQLITE_ENABLE_NORMALIZE", .when(traits: ["ENABLE_NORMALIZE"])),
	// https://sqlite.org/percentile.html
	.define("SQLITE_ENABLE_PERCENTILE", .when(traits: ["ENABLE_PERCENTILE"])),
	// https://sqlite.org/c3ref/preupdate_blobwrite.html
	.define("SQLITE_ENABLE_PREUPDATE_HOOK", .when(traits: ["ENABLE_PREUPDATE_HOOK"])),
	// https://sqlite.org/rtree.html
	.define("SQLITE_ENABLE_RTREE", .when(traits: ["ENABLE_RTREE"])),
	// https://sqlite.org/sessionintro.html
	.define("SQLITE_ENABLE_SESSION", .when(traits: ["ENABLE_SESSION"])),
	// https://sqlite.org/c3ref/snapshot.html
	.define("SQLITE_ENABLE_SNAPSHOT", .when(traits: ["ENABLE_SNAPSHOT"])),
	// https://sqlite.org/c3ref/stmt_scanstatus.html
	.define("SQLITE_ENABLE_STMT_SCANSTATUS", .when(traits: ["ENABLE_STMT_SCANSTATUS"])),
	// https://sqlite.org/stmt.html
	.define("SQLITE_ENABLE_STMTVTAB", .when(traits: ["ENABLE_STMTVTAB"])),
	// https://sqlite.org/fileformat2.html#stat4tab
	.define("SQLITE_ENABLE_STAT4", .when(traits: ["ENABLE_STAT4"])),
]

let package = Package(
	name: "CSQLite",
	products: [
		// Products define the executables and libraries a package produces, making them visible to other packages.
		.library(
			name: "CSQLite",
			targets: [
				"CSQLite",
			]),
	],
	traits: [
		// Compile-time options
		.trait(
			name: "ALLOW_DQS_IN_DML",
			description: "Allow double-quoted string literals in DML statements by default (SQLITE_DBCONFIG_DQS_DML)"
		),
		.trait(
			name: "ALLOW_DQS_IN_DDL",
			description: "Allow double-quoted string literals in DDL statements by default (SQLITE_DBCONFIG_DQS_DDL)"
		),
		.trait(
			name: "THREADSAFE_MULTITHREAD",
			description: "The library may be safely used from multiple threads but individual database connections can only be used by a single thread at a time (SQLITE_THREADSAFE=2)"
		),
		.trait(
			name: "THREADSAFE_SERIALIZED",
			description: "The library may be safely used from multiple threads (SQLITE_THREADSAFE=1)"
		),
		.trait(
			name: "DEFAULT_MEMSTATUS_0",
			description: "Disable memory allocation statistics by default"
		),
		.trait(
			name: "DEFAULT_WAL_SYNCHRONOUS_1",
			description: "Use synchronous=NORMAL in WAL mode by default"
		),
		.trait(
			name: "DEFAULT_FOREIGN_KEYS_1",
			description: "Enforce foreign key constraints by default"
		),
		.trait(
			name: "LIKE_MATCHES_BLOBS",
			description: "Allow BLOB operands to LIKE and GLOB operators. Without this trait SQLITE_LIKE_DOESNT_MATCH_BLOBS is defined"
		),
		.trait(
			name: "LIMIT_EXPR_DEPTH",
			description: "Enable checking of the expression tree depth (default SQLITE_MAX_EXPR_DEPTH). Without this trait SQLITE_MAX_EXPR_DEPTH=0"
		),
		.trait(
			name: "INCLUDE_DECLTYPE",
			description: "Include the ability to return the declared type of columns (sqlite3_column_decltype). Without this trait SQLITE_OMIT_DECLTYPE is defined"
		),
		.trait(
			name: "INCLUDE_DEPRECATED",
			description: "Include deprecated interfaces and features. Without this trait SQLITE_OMIT_DEPRECATED is defined"
		),
		.trait(
			name: "INCLUDE_PROGRESS_CALLBACK",
			description: "Include the progress callback (sqlite3_progress_handler). Without this trait SQLITE_OMIT_PROGRESS_CALLBACK is defined"
		),
		.trait(
			name: "INCLUDE_SHARED_CACHE",
			description: "Include shared cache support. Without this trait SQLITE_OMIT_SHARED_CACHE is defined"
		),
		.trait(
			name: "USE_ALLOCA",
			description: "Use alloca to dynamically allocate temporary stack space"
		),
		.trait(
			name: "INCLUDE_AUTOINIT",
			description: "Include automatic library initialization. Without this trait SQLITE_OMIT_AUTOINIT is defined"
		),
		.trait(
			name: "ALLOW_NON_STRICT_SUBTYPE",
			description: "Allow application-defined SQL functions not registered with the SQLITE_RESULT_SUBTYPE property to invoke sqlite3_result_subtype. Without this trait SQLITE_STRICT_SUBTYPE=1"
		),
		// Features
		.trait(
			name: "ENABLE_BYTECODE_VTAB",
			description: "Enables bytecode and tables_used table-valued functions"
		),
		.trait(
			name: "ENABLE_CARRAY",
			description: "Enables the carray extension"
		),
		.trait(
			name: "ENABLE_COLUMN_METADATA",
			description: "Enables column and table metadata functions",
			enabledTraits: [
				"INCLUDE_DECLTYPE",
			]
		),
		.trait(
			name: "ENABLE_DBPAGE_VTAB",
			description: "Enables the sqlite_dbpage virtual table"
		),
		.trait(
			name: "ENABLE_DBSTAT_VTAB",
			description: "Enables the dbstat virtual table"
		),
		.trait(
			name: "ENABLE_FTS4",
			description: "Enables versions 3 and 4 of the full-text search engine (fts3 and fts4)"
		),
		.trait(
			name: "ENABLE_FTS5",
			description: "Enables version 5 of the full-text search engine (fts5)"
		),
		.trait(
			name: "ENABLE_GEOPOLY",
			description: "Enables the Geopoly extension"
		),
		.trait(
			name: "ENABLE_MATH_FUNCTIONS",
			description: "Enables the built-in SQL math functions"
		),
		.trait(
			name: "ENABLE_MEMORY_MANAGEMENT",
			description: "Enables sqlite3_release_memory() to free memory held by the page cache"
		),
		.trait(
			name: "ENABLE_NORMALIZE",
			description: "Enables the sqlite3_normalized_sql function"
		),
		.trait(
			name: "ENABLE_PERCENTILE",
			description: "Enables the percentile extension"
		),
		.trait(
			name: "ENABLE_PREUPDATE_HOOK",
			description: "Enables the pre-update hook"
		),
		.trait(
			name: "ENABLE_RTREE",
			description: "Enables the R*Tree index extension"
		),
		.trait(
			name: "ENABLE_SESSION",
			description: "Enables the pre-update hook and session extension",
			enabledTraits: [
				"ENABLE_PREUPDATE_HOOK",
			]
		),
		.trait(
			name: "ENABLE_SNAPSHOT",
			description: "Enables support for database snapshots"
		),
		.trait(
			name: "ENABLE_STMT_SCANSTATUS",
			description: "Enables the sqlite3_stmt_scanstatus() interfaces for query performance statistics. Not recommended for production builds because of the run-time cost"
		),
		.trait(
			name: "ENABLE_STMTVTAB",
			description: "Enables the sqlite_stmt virtual table"
		),
		.trait(
			name: "ENABLE_STAT4",
			description: "Enables the sqlite_stat4 table"
		),
		// Default traits
		.default(enabledTraits: [
			"DEFAULT_MEMSTATUS_0",
			"DEFAULT_WAL_SYNCHRONOUS_1",
			"ENABLE_CARRAY",
			"ENABLE_FTS5",
			"ENABLE_MATH_FUNCTIONS",
			"ENABLE_PERCENTILE",
			"ENABLE_RTREE",
			"ENABLE_SNAPSHOT",
			"ENABLE_STMTVTAB",
			"ENABLE_STAT4",
		]),
	],
	targets: [
		// Targets are the basic building blocks of a package, defining a module or a test suite.
		// Targets can depend on other targets in this package and products from dependencies.
		.target(
			name: "CSQLite",
			cSettings: compileTimeOptions + platformConfiguration + features + [
				// For statically linking extensions
				// https://sqlite.org/loadext.html#statically_linking_a_run_time_loadable_extension
				.define("SQLITE_CORE", to: "1"),
			],
			linkerSettings: [
				.linkedLibrary("m"),
			]),
		.testTarget(
			name: "CSQLiteTests",
			dependencies: [
				"CSQLite",
			])
	],
	cLanguageStandard: .gnu11
)
