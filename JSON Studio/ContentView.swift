//
//  ContentView.swift
//  JSON Studio
//
//  Created by dylan on 5/25/26.
//

import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @State private var rootValue: JSONValue = .object([:])
    @State private var importedRawJSON = ""
    @State private var showingImporter = false
    @State private var showingExporter = false
    @State private var showingShareSheet = false
    @State private var showTreeView = true
    @State private var errorMessage: String?

    var prettyJSON: String {
        rootValue.prettyPrinted()
    }

    var body: some View {
        NavigationView {
            VStack {
                if importedRawJSON.isEmpty && prettyJSON == "{}" {
                    homeView
                } else {
                    viewerView
                }
            }
            .navigationBarHidden(true)
            .fileImporter(
                isPresented: $showingImporter,
                allowedContentTypes: [.json],
                allowsMultipleSelection: false
            ) { result in
                handleImport(result)
            }
            .fileExporter(
                isPresented: $showingExporter,
                document: JSONDocument(text: prettyJSON),
                contentType: .json,
                defaultFilename: "data"
            ) { _ in
            }
            .sheet(isPresented: $showingShareSheet) {
                ShareSheet(activityItems: [prettyJSON])
            }
        }
    }

    var homeView: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: "curlybraces")
                .font(.system(size: 72))
                .foregroundColor(.blue)

            Text("JSON Studio")
                .font(.largeTitle)
                .bold()

            Text("read, create, and inspect json")
                .foregroundColor(.secondary)

            Button(action: {
                showingImporter = true
            }) {
                Text("Read JSON")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(14)
            }

            Button(action: {
                rootValue = .object([:])
                importedRawJSON = "{}"
            }) {
                Text("Create JSON")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(14)
            }

            if let error = errorMessage {
                Text(error)
                    .foregroundColor(.red)
            }

            Spacer()
        }
        .padding()
    }

    var viewerView: some View {
        VStack(spacing: 16) {
            HStack {
                Button("Reset") {
                    resetApp()
                }

                Spacer()

                Button("Share") {
                    showingShareSheet = true
                }

                Button("Save") {
                    showingExporter = true
                }
            }
            .padding(.horizontal)

            Picker("View", selection: $showTreeView) {
                Text("Tree").tag(true)
                Text("Raw").tag(false)
            }
            .pickerStyle(SegmentedPickerStyle())
            .padding(.horizontal)

            if showTreeView {
                ScrollView {
                    JSONTreeView(value: $rootValue, title: "root")
                        .padding()
                }
            } else {
                ScrollView {
                    Text(prettyJSON)
                        .font(.system(.body, design: .monospaced))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                }
            }
        }
    }

    func handleImport(
        _ result: Result<[URL], Error>
    ) {
        do {
            guard let fileURL = try result.get().first else {
                return
            }

            let data = try Data(contentsOf: fileURL)

            rootValue = try JSONParser.parse(data: data)
            importedRawJSON = String(
                data: data,
                encoding: .utf8
            ) ?? ""

            errorMessage = nil

        } catch {
            errorMessage = "invalid json file"
        }
    }

    func resetApp() {
        rootValue = .object([:])
        importedRawJSON = ""
        errorMessage = nil
    }
}
