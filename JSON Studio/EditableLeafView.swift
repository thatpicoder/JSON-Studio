//
//  EditableLeafView.swift
//  JSON Studio
//
//  Created by dylan on 5/25/26.
//

import SwiftUI

struct EditableLeafView: View {
    let title: String
    let color: Color

    @Binding var value: JSONValue

    @State private var editingText = ""
    @State private var showingEditor = false

    var body: some View {
        Button(action: {
            editingText = title
            showingEditor = true
        }) {
            Text(title)
                .foregroundColor(color)
        }
        .swipeActions {
            Button(role: .destructive) {
                value = .null
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
        .sheet(isPresented: $showingEditor) {
            VStack(spacing: 20) {
                Text("edit value")
                    .font(.headline)

                TextField(
                    "value",
                    text: $editingText
                )
                .textFieldStyle(RoundedBorderTextFieldStyle())

                Button("save") {
                    updateValue()
                    showingEditor = false
                }
            }
            .padding()
        }
    }

    func updateValue() {
        switch value {
        case .string:
            value = .string(editingText)

        case .number:
            value = .number(Double(editingText) ?? 0)

        case .bool:
            value = .bool(editingText.lowercased() == "true")

        case .null:
            value = .string(editingText)

        default:
            break
        }
    }
}
