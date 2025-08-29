//
//  Extensions.swift
//  triza
//
//  Created by Дмитрий Алиев on 26.08.2025.
//

import Foundation
import SwiftUI
import UniformTypeIdentifiers

// MARK: - Color Extensions
extension Color {
    static let customYellow = Color(red: 1.0, green: 0.8, blue: 0.0)
    static let customDarkYellow = Color(red: 0.8, green: 0.6, blue: 0.0)
    static let customBlack = Color(red: 0.1, green: 0.1, blue: 0.1)
    static let customDarkGray = Color(red: 0.2, green: 0.2, blue: 0.2)
    static let customLightGray = Color(red: 0.3, green: 0.3, blue: 0.3)
}

// MARK: - UTType Extensions
extension UTType {
    static let fit = UTType(filenameExtension: "fit", conformingTo: .data) ?? UTType.json
    
    // Альтернативный способ определения типа файла
    static func isFitFile(_ url: URL) -> Bool {
        return url.pathExtension.lowercased() == "fit"
    }
}

// MARK: - Date Extensions
extension Date {
    func formattedTime() -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: self)
    }
    
    func formattedDate() -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: self)
    }
}

// MARK: - View Extensions
extension View {
    func cardStyle() -> some View {
        self
            .padding()
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
    }
    
    func primaryButtonStyle() -> some View {
        self
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
    }
    
    func secondaryButtonStyle() -> some View {
        self
            .buttonStyle(.bordered)
            .controlSize(.regular)
    }
}

// MARK: - String Extensions
extension String {
    var isNotEmpty: Bool {
        !self.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}
