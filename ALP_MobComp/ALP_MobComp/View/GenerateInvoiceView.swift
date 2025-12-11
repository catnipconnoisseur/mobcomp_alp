//
//  GenerateInvoiceView.swift
//  ALP_MobComp
//
//  Created by student on 08/12/25.
//

import SwiftUI

enum InvoiceTemplateOption: String, CaseIterable, Identifiable {
    case potrait1 = "TemplateInvoice1PotraitView"
    case potrait2 = "TemplateInvoice2PotraitView"
    case potrait3 = "TemplateInvoice3PotraitView"

    case landscape1 = "TemplateInvoice1LandscapeView"
    case landscape2 = "TemplateInvoice2LandscapeView"
    case landscape3 = "TemplateInvoice3LandscapeView"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .potrait1: return "Portrait Template 1"
        case .potrait2: return "Portrait Template 2"
        case .potrait3: return "Portrait Template 3"
        case .landscape1: return "Landscape Template 1"
        case .landscape2: return "Landscape Template 2"
        case .landscape3: return "Landscape Template 3"
        }
    }

    /// View yang akan ditampilkan ketika template dipilih
    @ViewBuilder
    func destinationView() -> some View {
        switch self {
        case .potrait1: TemplateInvoice1PotraitView()
        case .potrait2: TemplateInvoice2PortraitView()
        case .potrait3: TemplateInvoice3PotraitView()
        case .landscape1: TemplateInvoice1LandscapeView()
        case .landscape2: TemplateInvoice2LandscapeView()
        case .landscape3: TemplateInvoice3LandscapeView()
        }
    }
}

import SwiftUI

struct GenerateInvoiceView: View {
    @Environment(\.dismiss) private var dismiss  // Untuk tombol Back
    @State private var selectedTemplate: InvoiceTemplateOption? = nil
    
    // PREVIEW STATE
    @State private var showPreview = false
    @State private var previewTemplate: InvoiceTemplateOption? = nil

    var body: some View {
        NavigationView {
            VStack(alignment: .leading) {

                Text("Choose Invoice Template")
                    .font(.title2.bold())
                    .padding(.horizontal)
                    .padding(.top)

                ScrollView {
                    VStack(spacing: 18) {

                        ForEach(InvoiceTemplateOption.allCases) { item in
                            HStack(spacing: 15) {

                                // PREVIEW KECIL TEMPLATE
                                ZStack {
                                    Rectangle()
                                        .fill(Color.gray.opacity(0.2))
                                        .frame(width: 80, height: 80)
                                        .cornerRadius(10)

                                    Text("Preview")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                                // --> TAP UNTUK PREVIEW
                                .onTapGesture {
                                    previewTemplate = item
                                    showPreview = true
                                }

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(item.displayName)
                                        .font(.body.bold())

                                    Text("Tap to preview invoice template")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }

                                Spacer()

                                Image(systemName: selectedTemplate == item ? "checkmark.circle.fill" : "circle")
                                    .foregroundColor(.green)
                                    .font(.system(size: 26))
                            }
                            .padding(.horizontal)
                            .padding(.vertical, 8)
                            .background(Color.white)
                            .cornerRadius(12)
                            .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
                            .onTapGesture {
                                selectedTemplate = item
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top)
                }

                Spacer()

                // BUTTON Generate
                if let selected = selectedTemplate {
                    NavigationLink(destination: selected.destinationView()) {
                        Text("Generate")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.green)
                            .foregroundColor(.white)
                            .cornerRadius(12)
                    }
                    .padding()
                } else {
                    Text("Generate")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.gray)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                        .padding()
                }
            }
            .navigationBarTitle("Generate Invoice", displayMode: .inline)
        }

        // ❗ FULL SCREEN PREVIEW SHEET
        .sheet(isPresented: $showPreview) {
            if let template = previewTemplate {
                ScrollView {
                    template.destinationView()
                        .padding()
                }
                .presentationDetents([.large])
            }
        }
    }
}

#Preview {
    GenerateInvoiceView()
}
