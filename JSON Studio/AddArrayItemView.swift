//
//  AddArrayItemView.swift
//  JSON Studio
//
//  Created by dylan on 5/25/26.
//

import SwiftUI

struct AddArrayItemView: View {
    @Binding var value: JSONValue

    @Environment(\.dismiss) var dismiss

    @State private var valueText = ""
    @State private var selectedType = "string"

    let types = [
        "string",
        "number",
        "bool",
        "null",
        "object",
        "array"
    ]

    var body: some View {
        VStack(spacing: 20) {
            Text("add item")
                .font(.headline)

            Picker("type", selection: $selectedType) {
                ForEach(types, id: \.self) {
                    Text($0)
                }
            }
            .pickerStyle(MenuPickerStyle())

            if selectedType != "null" &&
               selectedType != "object" &&
               selectedType != "array" {
                TextField(
                    "value",
                    text: $valueText
                )
                .textFieldStyle(RoundedBorderTextFieldStyle())
            }

            Button("add") {
                addItem()
            }
        }
        .padding()
    }

    func addItem() {
        let newValue: JSONValue

        switch selectedType {
        case "string":
            newValue = .string(valueText)

        case "number":
            newValue = .number(Double(valueText) ?? 0)

        case "bool":
            newValue = .bool(valueText.lowercased() == "true")

        case "null":
            newValue = .null

        case "object":
            newValue = .object([:])

        case "array":
            newValue = .array([])

        default:
            newValue = .string("")
        }

        if case .array(var array) = value {
            array.append(newValue)
            value = .array(array)
        }

        dismiss()
    }
}
