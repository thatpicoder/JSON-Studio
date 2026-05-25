//
//  JSONTreeView.swift
//  JSON Studio
//
//  Created by dylan on 5/25/26.
//

import SwiftUI

struct JSONTreeView: View {
    @Binding var value: JSONValue
    let title: String

    @State private var showingAddSheet = false
    @State private var showingArraySheet = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(title)
                    .font(.headline)

                Spacer()

                if case .object = value {
                    Button("+") {
                        showingAddSheet = true
                    }
                }

                if case .array = value {
                    Button("+") {
                        showingArraySheet = true
                    }
                }
            }

            render(value)
                .padding(.leading, 12)
        }
        .sheet(isPresented: $showingAddSheet) {
            AddKeyView(value: $value)
        }
        .sheet(isPresented: $showingArraySheet) {
            AddArrayItemView(value: $value)
        }
    }

    @ViewBuilder
    func render(_ value: JSONValue) -> some View {
        switch value {

        case .string(let string):
            EditableLeafView(
                title: string,
                color: .green,
                value: $value
            )

        case .number(let number):
            EditableLeafView(
                title: "\(number)",
                color: .orange,
                value: $value
            )

        case .bool(let bool):
            EditableLeafView(
                title: bool ? "true" : "false",
                color: .blue,
                value: $value
            )

        case .null:
            EditableLeafView(
                title: "null",
                color: .gray,
                value: $value
            )

        case .array(let array):
            VStack(alignment: .leading, spacing: 8) {
                ForEach(Array(array.enumerated()), id: \.offset) { index, _ in
                    JSONTreeView(
                        value: bindingForArray(index),
                        title: "[\(index)]"
                    )
                }
            }

        case .object(let object):
            VStack(alignment: .leading, spacing: 8) {
                ForEach(object.keys.sorted(), id: \.self) { key in
                    JSONTreeView(
                        value: bindingForKey(key),
                        title: key
                    )
                    .swipeActions {
                        Button(role: .destructive) {
                            deleteKey(key)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
            }
        }
    }

    func bindingForKey(_ key: String) -> Binding<JSONValue> {
        Binding(
            get: {
                if case .object(let object) = value {
                    return object[key] ?? .null
                }
                return .null
            },
            set: { newValue in
                if case .object(var object) = value {
                    object[key] = newValue
                    value = .object(object)
                }
            }
        )
    }

    func bindingForArray(_ index: Int) -> Binding<JSONValue> {
        Binding(
            get: {
                if case .array(let array) = value {
                    return array[index]
                }
                return .null
            },
            set: { newValue in
                if case .array(var array) = value {
                    array[index] = newValue
                    value = .array(array)
                }
            }
        )
    }

    func deleteKey(_ key: String) {
        if case .object(var object) = value {
            object.removeValue(forKey: key)
            value = .object(object)
        }
    }
}
