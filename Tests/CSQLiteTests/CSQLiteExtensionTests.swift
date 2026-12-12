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
 ** Basic tests of CSQLite statically-linked extension functionality.
 */

import Testing
import Foundation
@testable import CSQLite

#if swift(<6.1) || !(THREADSAFE_MULTITHREAD || THREADSAFE_SERIALIZED)
@MainActor
#endif
@Suite struct CSQLiteExtensionTests {
#if swift(<6.1) || !INCLUDE_AUTOINIT
	init() throws {
		// It's necessary to call sqlite3_initialize() since SQLITE_OMIT_AUTOINIT is defined
		try #require(sqlite3_initialize() == SQLITE_OK)
	}
#endif

	@Test func decimal() throws {
		try #require(csqlite_sqlite3_auto_extension_decimal() == SQLITE_OK)

		var db: OpaquePointer?
		#expect(sqlite3_open_v2(":memory:", &db, SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE, nil) == SQLITE_OK)

		var stmt: OpaquePointer?
		#expect(sqlite3_prepare_v2(db, "select decimal_add('1.67','2.33');", -1, &stmt, nil) == SQLITE_OK)
		#expect(sqlite3_step(stmt) == SQLITE_ROW)
		let r = String(cString: sqlite3_column_text(stmt, 0))
		#expect(r == "4.00")

		#expect(sqlite3_finalize(stmt) == SQLITE_OK)
		#expect(sqlite3_close(db) == SQLITE_OK)
	}

	@Test func ieee() throws {
		try #require(csqlite_sqlite3_auto_extension_ieee754() == SQLITE_OK)

		var db: OpaquePointer?
		#expect(sqlite3_open_v2(":memory:", &db, SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE, nil) == SQLITE_OK)

		var stmt: OpaquePointer?
		#expect(sqlite3_prepare_v2(db, "select ieee754(45.25);", -1, &stmt, nil) == SQLITE_OK)
		#expect(sqlite3_step(stmt) == SQLITE_ROW)
		let f = String(cString: sqlite3_column_text(stmt, 0))
		#expect(f == "ieee754(181,-2)")

		#expect(sqlite3_finalize(stmt) == SQLITE_OK)
		#expect(sqlite3_close(db) == SQLITE_OK)
	}

	@Test func series() throws {
		try #require(csqlite_sqlite3_auto_extension_series() == SQLITE_OK)

		var db: OpaquePointer?
		#expect(sqlite3_open_v2(":memory:", &db, SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE, nil) == SQLITE_OK)

		var stmt: OpaquePointer?
		#expect(sqlite3_prepare_v2(db, "select * from generate_series(10,20,5);", -1, &stmt, nil) == SQLITE_OK)
		#expect(sqlite3_step(stmt) == SQLITE_ROW)
		#expect(sqlite3_column_int(stmt, 0) == 10)
		#expect(sqlite3_step(stmt) == SQLITE_ROW)
		#expect(sqlite3_column_int(stmt, 0) == 15)
		#expect(sqlite3_step(stmt) == SQLITE_ROW)
		#expect(sqlite3_column_int(stmt, 0) == 20)

		#expect(sqlite3_finalize(stmt) == SQLITE_OK)
		#expect(sqlite3_close(db) == SQLITE_OK)
	}

	@Test func sha3() throws {
		try #require(csqlite_sqlite3_auto_extension_sha3() == SQLITE_OK)

		var db: OpaquePointer?
		#expect(sqlite3_open_v2(":memory:", &db, SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE, nil) == SQLITE_OK)

		var stmt: OpaquePointer?
		#expect(sqlite3_prepare_v2(db, "select lower(hex(sha3('sqlite')));", -1, &stmt, nil) == SQLITE_OK)
		#expect(sqlite3_step(stmt) == SQLITE_ROW)
		let h = String(cString: sqlite3_column_text(stmt, 0))
		#expect(h == "963a88636d4c9cc3f011dfc9dc0058e96669d80a89893c68c0bb08a6a8208db3")

		#expect(sqlite3_finalize(stmt) == SQLITE_OK)
		#expect(sqlite3_close(db) == SQLITE_OK)
	}

	@Test func uuid() throws {
		try #require(csqlite_sqlite3_auto_extension_uuid() == SQLITE_OK)

		var db: OpaquePointer?
		#expect(sqlite3_open_v2(":memory:", &db, SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE, nil) == SQLITE_OK)

		var stmt: OpaquePointer?
		#expect(sqlite3_prepare_v2(db, "select uuid();", -1, &stmt, nil) == SQLITE_OK)
		#expect(sqlite3_step(stmt) == SQLITE_ROW)
		let u = String(cString: sqlite3_column_text(stmt, 0))
		let comps = u.components(separatedBy: "-")
		#expect(comps.count == 5)
		#expect(comps[0].count == 8)
		#expect(comps[1].count == 4)
		#expect(comps[2].count == 4)
		#expect(comps[3].count == 4)
		#expect(comps[4].count == 12)
		let uu = UUID(uuidString: u)
		#expect(uu != nil)

		#expect(sqlite3_finalize(stmt) == SQLITE_OK)
		#expect(sqlite3_close(db) == SQLITE_OK)
	}

	/// Returns the first column of the first row of `sql` as text
	func text(_ db: OpaquePointer?, _ sql: String) -> String? {
		var stmt: OpaquePointer?
		defer { sqlite3_finalize(stmt) }
		guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK, sqlite3_step(stmt) == SQLITE_ROW, let text = sqlite3_column_text(stmt, 0) else {
			return nil
		}
		return String(cString: text)
	}

	@Test func extensionInit() {
		var db: OpaquePointer?
		#expect(sqlite3_open_v2(":memory:", &db, SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE, nil) == SQLITE_OK)

		// Register each extension with this connection only
		#expect(csqlite_sqlite3_extension_decimal_init(db) == SQLITE_OK)
		#expect(csqlite_sqlite3_extension_ieee754_init(db) == SQLITE_OK)
		#expect(csqlite_sqlite3_extension_series_init(db) == SQLITE_OK)
		#expect(csqlite_sqlite3_extension_sha3_init(db) == SQLITE_OK)
		#expect(csqlite_sqlite3_extension_uuid_init(db) == SQLITE_OK)

		#expect(text(db, "select decimal_add('1.67','2.33');") == "4.00")
		#expect(text(db, "select ieee754(45.25);") == "ieee754(181,-2)")
		#expect(text(db, "select group_concat(value) from generate_series(10,20,5);") == "10,15,20")
		#expect(text(db, "select lower(hex(sha3('sqlite')));") == "963a88636d4c9cc3f011dfc9dc0058e96669d80a89893c68c0bb08a6a8208db3")
		#expect(text(db, "select uuid();").flatMap(UUID.init(uuidString:)) != nil)

		// Registering again replaces the functions and succeeds
		#expect(csqlite_sqlite3_extension_decimal_init(db) == SQLITE_OK)

		#expect(sqlite3_close(db) == SQLITE_OK)
	}
}
