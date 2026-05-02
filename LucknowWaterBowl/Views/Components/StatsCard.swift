import SwiftUI

struct StatsCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(color)
                Spacer()
            }

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(value)
                        .font(.title.bold())
                        .foregroundColor(Color.theme.textPrimary)

                    Text(title)
                        .font(.caption)
                        .foregroundColor(Color.theme.textSecondary)
                }
                Spacer()
            }
        }
        .padding()
        .background(Color.theme.cardBackground)
        .cornerRadius(14)
        .shadow(color: .black.opacity(0.04), radius: 6, y: 3)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(color.opacity(0.15), lineWidth: 1)
        )
    }
}
