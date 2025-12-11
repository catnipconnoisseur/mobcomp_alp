//
//  TransactionListView.swift
//  ALP_MobComp
//
//  Created by student on 28/11/25.
//

import SwiftUI

struct TransactionListView: View {
    @Environment(\.dismiss) private var dismiss
    
    // 1. Panggil ViewModel
    @StateObject private var projectVM = ProjectViewModel()
    
    var body: some View {
        VStack {
            // HEADER
            HStack {
                Button(action: {
                    dismiss()
                }) {
                    Image(systemName: "chevron.left")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(Color(red: 0.15, green: 0.45, blue: 0.25))
                }
                Spacer()
            }
            .overlay(alignment: .center) {
                Text("Transaction List")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(Color(red: 0.15, green: 0.45, blue: 0.25))
            }
            .padding(.horizontal)
            .padding(.vertical, 10)

            // CONTENT
            if projectVM.isLoading {
                Spacer()
                ProgressView()
                Spacer()
                
            } else if projectVM.transactions.isEmpty {
                // EMPTY STATE
                Spacer()
                VStack(spacing: 12) {
                    Image(systemName: "list.bullet.clipboard")
                        .font(.system(size: 50))
                        .foregroundColor(.gray.opacity(0.5))
                    Text("No transactions yet")
                        .font(.headline)
                        .foregroundColor(.gray)
                }
                Spacer()
                
            } else {
                // LIST TRANSAKSI ASLI
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(projectVM.transactions) { transaction in
                            TransactionRowView(transaction: transaction)
                                .padding(.horizontal)
                        }
                    }
                    .padding(.top)
                }
            }
        }
        .navigationBarBackButtonHidden(true)
        .onAppear {
            projectVM.fetchTransactions()
        }
    }
}

#Preview {
    TransactionListView()
}
