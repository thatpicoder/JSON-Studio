//
//  JSONNode.swift
//  JSON Studio
//
//  Created by dylan on 5/25/26.
//

import Foundation

indirect enum JSONValue {
    case string(String)
    case number(Double)
    case bool(Bool)
    case null
    case object([String: JSONValue])
    case array([JSONValue])
}

extension JSONValue {
    func prettyPrinted(indentation: Int = 0) -> String {
        let indent = String(repeating: "  ", count: indentation)

        switch self {
        case .string(let value):
            return "\"\(value)\""

        case .number(let value):
            return "\(value)"

        case .bool(let value):
            return value ? "true" : "false"

        case .null:
            return "null"

        case .object(let dict):
            if dict.isEmpty {
                return "{}"
            }

            let body = dict.map { key, value in
                "\(indent)  \"\(key)\": \(value.prettyPrinted(indentation: indentation + 1))"
            }
            .joined(separator: ",\n")

            return "{\n\(body)\n\(indent)}"

        case .array(let array):
            if array.isEmpty {
                return "[]"
            }

            let body = array.map {
                "\(indent)  \($0.prettyPrinted(indentation: indentation + 1))"
            }
            .joined(separator: ",\n")

            return "[\n\(body)\n\(indent)]"
        }
    }
}
