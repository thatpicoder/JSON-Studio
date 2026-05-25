//
//  JSONParser.swift
//  JSON Studio
//
//  Created by dylan on 5/25/26.
//

import Foundation

class JSONParser {
    static func parse(data: Data) throws -> JSONValue {
        let object = try JSONSerialization.jsonObject(with: data)
        return convert(object)
    }

    static func convert(_ object: Any) -> JSONValue {
        switch object {
        case let string as String:
            return .string(string)

        case let number as NSNumber:
            if CFGetTypeID(number) == CFBooleanGetTypeID() {
                return .bool(number.boolValue)
            }
            return .number(number.doubleValue)

        case _ as NSNull:
            return .null

        case let dict as [String: Any]:
            var result: [String: JSONValue] = [:]

            for (key, value) in dict {
                result[key] = convert(value)
            }

            return .object(result)

        case let array as [Any]:
            return .array(array.map { convert($0) })

        default:
            return .null
        }
    }
}
