import SwiftUI

struct AdminView: View {
    @StateObject private var viewModel = AdminViewModel()
    @State private var selectedTab = 0
    @State private var showCreateUser = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Section", selection: $selectedTab) {
                    Text("Users").tag(0)
                    Text("Drives").tag(1)
                    Text("Distributions").tag(2)
                }
                .pickerStyle(.segmented)
                .padding()

                if let error = viewModel.errorMessage {
                    ErrorBanner(message: error)
                        .padding(.horizontal)
                }

                if let success = viewModel.successMessage {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(Color.theme.success)
                        Text(success).font(.caption)
                    }
                    .padding(8)
                    .background(Color.theme.success.opacity(0.1))
                    .cornerRadius(8)
                    .padding(.horizontal)
                }

                switch selectedTab {
                case 0: usersTab
                case 1: drivesTab
                case 2: distributionsTab
                default: EmptyView()
                }
            }
            .background(
                LinearGradient(
                    colors: [Color.theme.backgroundTop, Color.theme.backgroundBottom],
                    startPoint: .top, endPoint: .bottom
                ).ignoresSafeArea()
            )
            .navigationTitle("Admin Panel")
            .toolbar {
                if selectedTab == 0 {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button { showCreateUser = true } label: {
                            Image(systemName: "person.badge.plus")
                        }
                    }
                }
            }
            .sheet(isPresented: $showCreateUser) {
                CreateUserSheet(viewModel: viewModel, isPresented: $showCreateUser)
            }
            .task { await viewModel.loadAll() }
            .refreshable { await viewModel.loadAll() }
        }
    }

    private var usersTab: some View {
        List {
            ForEach(viewModel.users) { user in
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        VStack(alignment: .leading) {
                            Text(user.fullName).font(.headline)
                            Text(user.email).font(.caption).foregroundColor(Color.theme.textSecondary)
                        }
                        Spacer()
                        Text(user.role)
                            .font(.caption2.weight(.semibold))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(user.isAdmin ? Color.purple.opacity(0.15) : Color.theme.primary.opacity(0.1))
                            .foregroundColor(user.isAdmin ? .purple : Color.theme.primary)
                            .cornerRadius(6)
                    }
                    HStack(spacing: 12) {
                        Button(user.isAdmin ? "Demote" : "Promote") {
                            Task { await viewModel.toggleRole(user) }
                        }.font(.caption).foregroundColor(.purple)

                        Button(user.isActive ? "Deactivate" : "Activate") {
                            Task { await viewModel.toggleActive(user) }
                        }.font(.caption).foregroundColor(.orange)

                        Button("Delete") {
                            Task { await viewModel.deleteUser(user.id) }
                        }.font(.caption).foregroundColor(Color.theme.destructive)
                    }
                }
                .padding(.vertical, 4)
            }
        }
        .listStyle(.plain)
    }

    private var drivesTab: some View {
        List {
            ForEach(viewModel.drives) { drive in
                HStack {
                    VStack(alignment: .leading) {
                        Text(drive.name).font(.headline)
                        Text(drive.displayDate).font(.caption).foregroundColor(Color.theme.textSecondary)
                    }
                    Spacer()
                    Button { Task { await viewModel.deleteDrive(drive.id) } } label: {
                        Image(systemName: "trash").foregroundColor(Color.theme.destructive)
                    }
                }
            }
        }
        .listStyle(.plain)
    }

    private var distributionsTab: some View {
        List {
            ForEach(viewModel.distributions) { dist in
                HStack {
                    VStack(alignment: .leading) {
                        Text(dist.name ?? "Unknown").font(.headline)
                        Text(dist.address ?? "No address").font(.caption).foregroundColor(Color.theme.textSecondary)
                    }
                    Spacer()
                    Button { Task { await viewModel.deleteDistribution(dist.id) } } label: {
                        Image(systemName: "trash").foregroundColor(Color.theme.destructive)
                    }
                }
            }
        }
        .listStyle(.plain)
    }
}

struct CreateUserSheet: View {
    @ObservedObject var viewModel: AdminViewModel
    @Binding var isPresented: Bool
    @State private var name = ""
    @State private var email = ""
    @State private var password = ""

    var body: some View {
        NavigationStack {
            Form {
                TextField("Full Name", text: $name)
                TextField("Email", text: $email)
                SecureField("Password (6+ chars)", text: $password)
            }
            .navigationTitle("Create User")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { isPresented = false }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Create") {
                        Task {
                            await viewModel.createUser(fullName: name, email: email, password: password)
                            isPresented = false
                        }
                    }
                    .disabled(name.isEmpty || email.isEmpty || password.count < 6)
                }
            }
        }
    }
}
