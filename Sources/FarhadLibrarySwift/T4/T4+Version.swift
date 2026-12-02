//
//  File.swift
//  FarhadLibrarySwift
//
//  Created by Farhad Malekpour on 12/2/26.
//

import Foundation

extension T4
{
	public static func systemVersionEqualTo(_ version: String?) -> Bool {
		compare(to: version) == .orderedSame
	}
	
	public static func systemVersionGreaterThan(_ version: String?) -> Bool {
		compare(to: version) == .orderedDescending
	}
	
	public static func systemVersionGreaterThanOrEqualTo(_ version: String?) -> Bool {
		guard let result = compare(to: version) else { return false }
		return result != .orderedAscending
	}
	
	public static func systemVersionLessThan(_ version: String?) -> Bool {
		compare(to: version) == .orderedAscending
	}
	
	public static func systemVersionLessThanOrEqualTo(_ version: String?) -> Bool {
		guard let result = compare(to: version) else { return false }
		return result != .orderedDescending
	}
	
	private static func compare(to version: String?) -> ComparisonResult? {
		guard let target = components(of: version) else { return nil }
		
		let os = ProcessInfo.processInfo.operatingSystemVersion
		let current = [os.majorVersion, os.minorVersion, os.patchVersion]
		
		for index in 0..<max(current.count, target.count) {
			let lhs = index < current.count ? current[index] : 0
			let rhs = index < target.count ? target[index] : 0
			
			if lhs < rhs { return .orderedAscending }
			if lhs > rhs { return .orderedDescending }
		}
		
		return .orderedSame
	}
	
	private static func components(of version: String?) -> [Int]? {
		let value = version?
			.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
		
		if value.isEmpty { return [0, 0, 0] }
		
		var result: [Int] = []
		
		for part in value.split(
			separator: ".",
			omittingEmptySubsequences: false
		) {
			guard !part.isEmpty,
				  part.utf8.allSatisfy({ $0 >= 48 && $0 <= 57 }),
				  let number = Int(part) else {
				return nil
			}
			
			result.append(number)
		}
		
		return result
	}
}
