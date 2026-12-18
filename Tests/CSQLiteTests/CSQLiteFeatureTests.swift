/*
 ** 2021-06-08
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
 ** Basic tests of CSQLite features.
 */

import Foundation
import Testing
@testable import CSQLite

#if swift(<6.1) || !(THREADSAFE_MULTITHREAD || THREADSAFE_SERIALIZED)
@MainActor
#endif
@Suite struct CSQLiteFeatureTests {
#if swift(<6.1) || !INCLUDE_AUTOINIT
	init() throws {
		// It's necessary to call sqlite3_initialize() since SQLITE_OMIT_AUTOINIT is defined
		try #require(sqlite3_initialize() == SQLITE_OK)
	}
#endif

	/// Returns the result code of preparing `select 1+(1+(...))` nested `depth` levels deep
	func prepareNestedExpression(_ db: OpaquePointer?, depth: Int) -> Int32 {
		let sql = "select " + String(repeating: "1+(", count: depth) + "1" + String(repeating: ")", count: depth) + ";"
		var stmt: OpaquePointer?
		let rc = sqlite3_prepare_v2(db, sql, -1, &stmt, nil)
		sqlite3_finalize(stmt)
		return rc
	}

#if swift(>=6.1) && LIMIT_EXPR_DEPTH
	@Test func exprDepthLimit() {
		var db: OpaquePointer?
		#expect(sqlite3_open_v2(":memory:", &db, SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE, nil) == SQLITE_OK)

		_ = sqlite3_limit(db, SQLITE_LIMIT_EXPR_DEPTH, 10)
		#expect(sqlite3_limit(db, SQLITE_LIMIT_EXPR_DEPTH, -1) == 10)
		#expect(prepareNestedExpression(db, depth: 5) == SQLITE_OK)
		#expect(prepareNestedExpression(db, depth: 50) == SQLITE_ERROR)

		#expect(sqlite3_close(db) == SQLITE_OK)
	}
#else
	@Test func noExprDepthLimit() {
		var db: OpaquePointer?
		#expect(sqlite3_open_v2(":memory:", &db, SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE, nil) == SQLITE_OK)

		_ = sqlite3_limit(db, SQLITE_LIMIT_EXPR_DEPTH, 10)
		#expect(sqlite3_limit(db, SQLITE_LIMIT_EXPR_DEPTH, -1) == 0)
		#expect(prepareNestedExpression(db, depth: 50) == SQLITE_OK)

		#expect(sqlite3_close(db) == SQLITE_OK)
	}
#endif

#if swift(>=6.1) && INCLUDE_DECLTYPE
	@Test func declType() {
		var db: OpaquePointer?
		#expect(sqlite3_open_v2(":memory:", &db, SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE, nil) == SQLITE_OK)

		#expect(sqlite3_exec(db, "create table t1(a VARCHAR(10));", nil, nil, nil) == SQLITE_OK)

		var stmt: OpaquePointer?
		#expect(sqlite3_prepare_v2(db, "select a from t1;", -1, &stmt, nil) == SQLITE_OK)
		#expect(String(cString: sqlite3_column_decltype(stmt, 0)) == "VARCHAR(10)")

		#expect(sqlite3_finalize(stmt) == SQLITE_OK)
		#expect(sqlite3_close(db) == SQLITE_OK)
	}
#endif

#if swift(>=6.1) && INCLUDE_PROGRESS_CALLBACK
	@Test func progressCallback() {
		var db: OpaquePointer?
		#expect(sqlite3_open_v2(":memory:", &db, SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE, nil) == SQLITE_OK)

		// Interrupt a long-running query from the progress handler
		sqlite3_progress_handler(db, 100, { _ in 1 }, nil)
		#expect(sqlite3_exec(db, "with recursive c(x) as (select 1 union all select x+1 from c) select count(*) from c;", nil, nil, nil) == SQLITE_INTERRUPT)

		#expect(sqlite3_close(db) == SQLITE_OK)
	}
#endif

	@Test func likeBlobs() {
		var db: OpaquePointer?
		#expect(sqlite3_open_v2(":memory:", &db, SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE, nil) == SQLITE_OK)

		// x'616263' is the BLOB 'abc'
		var stmt: OpaquePointer?
		#expect(sqlite3_prepare_v2(db, "select x'616263' like 'abc', x'616263' glob 'abc';", -1, &stmt, nil) == SQLITE_OK)
		#expect(sqlite3_step(stmt) == SQLITE_ROW)
#if swift(>=6.1) && LIKE_MATCHES_BLOBS
		let expected: Int32 = 1
#else
		let expected: Int32 = 0
#endif
		#expect(sqlite3_column_int(stmt, 0) == expected)
		#expect(sqlite3_column_int(stmt, 1) == expected)

		#expect(sqlite3_finalize(stmt) == SQLITE_OK)
		#expect(sqlite3_close(db) == SQLITE_OK)
	}

	@Test func resultSubtype() {
		var db: OpaquePointer?
		#expect(sqlite3_open_v2(":memory:", &db, SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE, nil) == SQLITE_OK)

		// Functions that call sqlite3_result_subtype(), registered with and without SQLITE_RESULT_SUBTYPE
		let setSubtype: @convention(c) (OpaquePointer?, Int32, UnsafeMutablePointer<OpaquePointer?>?) -> Void = { context, _, _ in
			sqlite3_result_int(context, 1)
			sqlite3_result_subtype(context, 74)
		}
		#expect(sqlite3_create_function(db, "flagged", 0, SQLITE_UTF8 | SQLITE_RESULT_SUBTYPE, nil, setSubtype, nil, nil) == SQLITE_OK)
		#expect(sqlite3_create_function(db, "unflagged", 0, SQLITE_UTF8, nil, setSubtype, nil, nil) == SQLITE_OK)

		#expect(sqlite3_exec(db, "select flagged();", nil, nil, nil) == SQLITE_OK)
#if swift(>=6.1) && ALLOW_NON_STRICT_SUBTYPE
		#expect(sqlite3_exec(db, "select unflagged();", nil, nil, nil) == SQLITE_OK)
#else
		#expect(sqlite3_exec(db, "select unflagged();", nil, nil, nil) == SQLITE_ERROR)
#endif

		#expect(sqlite3_close(db) == SQLITE_OK)
	}

#if swift(<6.1) || ENABLE_CARRAY
	@Test func carray() {
		var db: OpaquePointer?
		#expect(sqlite3_open_v2(":memory:", &db, SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE, nil) == SQLITE_OK)

		#expect(sqlite3_exec(db, "create table t1(a);", nil, nil, nil) == SQLITE_OK)
		#expect(sqlite3_exec(db, "insert into t1(a) values (2),(3),(4),(5);", nil, nil, nil) == SQLITE_OK)

		var stmt: OpaquePointer?
		#expect(sqlite3_prepare_v2(db, "select a from t1 where a in carray(?);", -1, &stmt, nil) == SQLITE_OK)
		let array: [Int32] = [3,5];
		let mem = UnsafeMutableBufferPointer<Int32>.allocate(capacity: array.count)
		_ = mem.initialize(from: array)
		#expect(sqlite3_carray_bind(stmt, 1, mem.baseAddress, Int32(array.count), CARRAY_INT32, {
			$0?.deallocate()
		}) == SQLITE_OK)
		#expect(sqlite3_step(stmt) == SQLITE_ROW)
		#expect(sqlite3_column_int(stmt, 0) == 3)
		#expect(sqlite3_step(stmt) == SQLITE_ROW)
		#expect(sqlite3_column_int(stmt, 0) == 5)

		#expect(sqlite3_finalize(stmt) == SQLITE_OK)
		#expect(sqlite3_close(db) == SQLITE_OK)
	}
#endif

#if swift(<6.1) || ENABLE_FTS5
	@Test func fts5() {
		var db: OpaquePointer?
		#expect(sqlite3_open_v2(":memory:", &db, SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE, nil) == SQLITE_OK)

		#expect(sqlite3_exec(db, "CREATE VIRTUAL TABLE email USING fts5(sender, title, body);", nil, nil, nil) == SQLITE_OK)
		#expect(sqlite3_exec(db, "INSERT INTO email VALUES ('tina', 'fts', ''), ('bill', 'fts5', '');", nil, nil, nil) == SQLITE_OK)

		var stmt: OpaquePointer?
		#expect(sqlite3_prepare_v2(db, "SELECT * FROM email WHERE email MATCH 'fts5' ORDER BY rank;", -1, &stmt, nil) == SQLITE_OK)

		#expect(sqlite3_step(stmt) == SQLITE_ROW)
		let u = String(cString: sqlite3_column_text(stmt, 0))
		#expect(u == "bill")

		#expect(sqlite3_finalize(stmt) == SQLITE_OK)
		#expect(sqlite3_close(db) == SQLITE_OK)
	}
#endif

	@Test func defaultForeignKeys() {
		var db: OpaquePointer?
		#expect(sqlite3_open_v2(":memory:", &db, SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE, nil) == SQLITE_OK)

		#expect(sqlite3_exec(db, "create table parent(id integer primary key); create table child(parent_id references parent(id));", nil, nil, nil) == SQLITE_OK)

		// Inserting a child without a parent violates the foreign key constraint
#if swift(>=6.1) && DEFAULT_FOREIGN_KEYS_1
		#expect(sqlite3_exec(db, "insert into child(parent_id) values (42);", nil, nil, nil) == SQLITE_CONSTRAINT)
#else
		#expect(sqlite3_exec(db, "insert into child(parent_id) values (42);", nil, nil, nil) == SQLITE_OK)
#endif

		// The default can be changed per connection
		#expect(sqlite3_exec(db, "pragma foreign_keys = off;", nil, nil, nil) == SQLITE_OK)
		#expect(sqlite3_exec(db, "insert into child(parent_id) values (43);", nil, nil, nil) == SQLITE_OK)

		#expect(sqlite3_close(db) == SQLITE_OK)
	}

#if swift(<6.1) || ENABLE_MATH_FUNCTIONS
	@Test func mathFunctions() {
		var db: OpaquePointer?
		#expect(sqlite3_open_v2(":memory:", &db, SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE, nil) == SQLITE_OK)

		var stmt: OpaquePointer?
		#expect(sqlite3_prepare_v2(db, "select pi();", -1, &stmt, nil) == SQLITE_OK)

		#expect(sqlite3_step(stmt) == SQLITE_ROW)
		#expect(sqlite3_column_double(stmt, 0) < 3.2)

		#expect(sqlite3_finalize(stmt) == SQLITE_OK)
		#expect(sqlite3_close(db) == SQLITE_OK)
	}
#endif

#if swift(>=6.1) && ENABLE_NORMALIZE
	@Test func normalizedSQL() {
		var db: OpaquePointer?
		#expect(sqlite3_open_v2(":memory:", &db, SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE, nil) == SQLITE_OK)

		#expect(sqlite3_exec(db, "create table t1(a);", nil, nil, nil) == SQLITE_OK)

		var stmt: OpaquePointer?
		#expect(sqlite3_prepare_v2(db, "select a from t1 where a = 42;", -1, &stmt, nil) == SQLITE_OK)
		#expect(String(cString: sqlite3_normalized_sql(stmt)) == "SELECT a FROM t1 WHERE a=?;")

		#expect(sqlite3_finalize(stmt) == SQLITE_OK)
		#expect(sqlite3_close(db) == SQLITE_OK)
	}
#endif

#if swift(>=6.1) && ENABLE_PREUPDATE_HOOK
	@Test func preupdateHook() {
		var db: OpaquePointer?
		#expect(sqlite3_open_v2(":memory:", &db, SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE, nil) == SQLITE_OK)

		#expect(sqlite3_exec(db, "create table t1(a,b);", nil, nil, nil) == SQLITE_OK)

		var inserts: Int32 = 0
		withUnsafeMutablePointer(to: &inserts) { inserts in
			_ = sqlite3_preupdate_hook(db, { context, db, op, _, _, _, _ in
				if op == SQLITE_INSERT && sqlite3_preupdate_count(db) == 2 {
					context?.assumingMemoryBound(to: Int32.self).pointee += 1
				}
			}, inserts)
			#expect(sqlite3_exec(db, "insert into t1(a,b) values (1,2),(3,4);", nil, nil, nil) == SQLITE_OK)
			_ = sqlite3_preupdate_hook(db, nil, nil)
		}
		#expect(inserts == 2)

		#expect(sqlite3_close(db) == SQLITE_OK)
	}
#endif

#if swift(>=6.1) && ENABLE_SESSION
	@Test func session() {
		var db: OpaquePointer?
		#expect(sqlite3_open_v2(":memory:", &db, SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE, nil) == SQLITE_OK)

		#expect(sqlite3_exec(db, "create table t1(a primary key, b);", nil, nil, nil) == SQLITE_OK)

		var session: OpaquePointer?
		#expect(sqlite3session_create(db, "main", &session) == SQLITE_OK)
		#expect(sqlite3session_attach(session, "t1") == SQLITE_OK)
		#expect(sqlite3_exec(db, "insert into t1(a,b) values (1,2);", nil, nil, nil) == SQLITE_OK)

		var size: Int32 = 0
		var changeset: UnsafeMutableRawPointer?
		#expect(sqlite3session_changeset(session, &size, &changeset) == SQLITE_OK)
		#expect(size > 0)
		sqlite3_free(changeset)
		sqlite3session_delete(session)

		#expect(sqlite3_close(db) == SQLITE_OK)
	}
#endif

#if swift(<6.1) || ENABLE_PERCENTILE
	@Test func percentile() {
		var db: OpaquePointer?
		#expect(sqlite3_open_v2(":memory:", &db, SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE, nil) == SQLITE_OK)

		var stmt: OpaquePointer?
		#expect(sqlite3_prepare_v2(db, "select median(33);", -1, &stmt, nil) == SQLITE_OK)
		#expect(sqlite3_step(stmt) == SQLITE_ROW)
		#expect(sqlite3_column_int(stmt, 0) == 33)

		#expect(sqlite3_finalize(stmt) == SQLITE_OK)
		#expect(sqlite3_close(db) == SQLITE_OK)
	}
#endif

#if swift(<6.1) || ENABLE_RTREE
	@Test func rTree() {
		var db: OpaquePointer?
		#expect(sqlite3_open_v2(":memory:", &db, SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE, nil) == SQLITE_OK)

		#expect(sqlite3_exec(db, "CREATE VIRTUAL TABLE demo_index USING rtree(id,minX, maxX,minY, maxY);", nil, nil, nil) == SQLITE_OK)
		#expect(sqlite3_exec(db, "INSERT INTO demo_index VALUES (28215, -80.781227, -80.604706, 35.208813, 35.297367), (28216, -80.957283, -80.840599, 35.235920, 35.367825), (28217, -80.960869, -80.869431, 35.133682, 35.208233), (28226, -80.878983, -80.778275, 35.060287, 35.154446), (28227, -80.745544, -80.555382, 35.130215, 35.236916), (28244, -80.844208, -80.841988, 35.223728, 35.225471), (28262, -80.809074, -80.682938, 35.276207, 35.377747), (28269, -80.851471, -80.735718, 35.272560, 35.407925), (28270, -80.794983, -80.728966, 35.059872, 35.161823), (28273, -80.994766, -80.875259, 35.074734, 35.172836), (28277, -80.876793, -80.767586, 35.001709, 35.101063), (28278, -81.058029, -80.956375, 35.044701, 35.223812), (28280, -80.844208, -80.841972, 35.225468, 35.227203), (28282, -80.846382, -80.844193, 35.223972, 35.225655);", nil, nil, nil) == SQLITE_OK)

		var stmt: OpaquePointer?
		#expect(sqlite3_prepare_v2(db, "SELECT id FROM demo_index WHERE minX<=-80.77470 AND maxX>=-80.77470 AND minY<=35.37785 AND maxY>=35.37785;", -1, &stmt, nil) == SQLITE_OK)

		#expect(sqlite3_step(stmt) == SQLITE_ROW)
		#expect(sqlite3_column_int64(stmt, 0) == 28269)

		#expect(sqlite3_finalize(stmt) == SQLITE_OK)
		#expect(sqlite3_close(db) == SQLITE_OK)
	}
#endif

#if swift(>=6.1) && ENABLE_STMT_SCANSTATUS
	@Test func stmtScanStatus() {
		var db: OpaquePointer?
		#expect(sqlite3_open_v2(":memory:", &db, SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE, nil) == SQLITE_OK)

		#expect(sqlite3_exec(db, "create table t1(a); insert into t1(a) values (1),(2),(3);", nil, nil, nil) == SQLITE_OK)

		var stmt: OpaquePointer?
		#expect(sqlite3_prepare_v2(db, "select a from t1;", -1, &stmt, nil) == SQLITE_OK)
		while sqlite3_step(stmt) == SQLITE_ROW {}

		// One full scan of t1 visiting each row
		var loops: sqlite3_int64 = 0
		var visits: sqlite3_int64 = 0
		#expect(sqlite3_stmt_scanstatus_v2(stmt, 0, SQLITE_SCANSTAT_NLOOP, 0, &loops) == 0)
		#expect(sqlite3_stmt_scanstatus_v2(stmt, 0, SQLITE_SCANSTAT_NVISIT, 0, &visits) == 0)
		#expect(loops == 1)
		#expect(visits == 3)

		// There is no second loop
		#expect(sqlite3_stmt_scanstatus_v2(stmt, 1, SQLITE_SCANSTAT_NLOOP, 0, &loops) == 1)

		sqlite3_stmt_scanstatus_reset(stmt)
		#expect(sqlite3_stmt_scanstatus_v2(stmt, 0, SQLITE_SCANSTAT_NVISIT, 0, &visits) == 0)
		#expect(visits == 0)

		#expect(sqlite3_finalize(stmt) == SQLITE_OK)

		// Statistics are not collected when disabled for the connection
		#expect(csqlite_sqlite3_db_config_stmt_scanstatus(db, 0, nil) == SQLITE_OK)
		#expect(sqlite3_prepare_v2(db, "select a from t1;", -1, &stmt, nil) == SQLITE_OK)
		while sqlite3_step(stmt) == SQLITE_ROW {}
		#expect(sqlite3_stmt_scanstatus_v2(stmt, 0, SQLITE_SCANSTAT_NLOOP, 0, &loops) == 1)
		#expect(sqlite3_finalize(stmt) == SQLITE_OK)

		#expect(sqlite3_close(db) == SQLITE_OK)
	}
#endif

#if swift(<6.1) || ENABLE_STMTVTAB
	@Test func stmtVtab() {
		var db: OpaquePointer?
		#expect(sqlite3_open_v2(":memory:", &db, SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE, nil) == SQLITE_OK)

		var stmt: OpaquePointer?
		#expect(sqlite3_prepare_v2(db, "select * from sqlite_stmt;", -1, &stmt, nil) == SQLITE_OK)
		#expect(sqlite3_step(stmt) == SQLITE_ROW)

		#expect(sqlite3_finalize(stmt) == SQLITE_OK)
		#expect(sqlite3_close(db) == SQLITE_OK)
	}
#endif

	@Test func memoryManagement() {
#if os(WASI)
		// The WASI runtime exposes only some host directories, which may not include the temporary directory
		let directory = URL(fileURLWithPath: FileManager.default.currentDirectoryPath)
#else
		let directory = FileManager.default.temporaryDirectory
#endif
		let url = directory.appendingPathComponent("csqlite-\(UUID().uuidString).sqlite")
		defer { try? FileManager.default.removeItem(at: url) }

		var db: OpaquePointer?
		#expect(sqlite3_open_v2(url.path, &db, SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE, nil) == SQLITE_OK)

		// Fill the page cache with clean, unpinned pages
		#expect(sqlite3_exec(db, "create table t1(a); with recursive r(i) as (select 1 union all select i+1 from r where i < 10000) insert into t1(a) select randomblob(200) from r;", nil, nil, nil) == SQLITE_OK)
		#expect(sqlite3_exec(db, "select sum(length(a)) from t1;", nil, nil, nil) == SQLITE_OK)

		// sqlite3_release_memory() is a no-op unless SQLITE_ENABLE_MEMORY_MANAGEMENT is defined
#if swift(>=6.1) && ENABLE_MEMORY_MANAGEMENT
		#expect(sqlite3_release_memory(Int32.max) > 0)
#else
		#expect(sqlite3_release_memory(Int32.max) == 0)
#endif

		#expect(sqlite3_close(db) == SQLITE_OK)
	}
}
