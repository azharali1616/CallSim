import SwiftUI
import PhotosUI

struct ContentView: View {

    @State private var callerName = ""
    @State private var phoneNumber = ""

    @State private var selectedPhoto: PhotosPickerItem?
    @State private var profileImage: UIImage?

    @State private var callDelay = 5.0
    @State private var showIncomingCall = false

    @State private var callTask: DispatchWorkItem?

    var body: some View {

        NavigationStack {

            ZStack {

                Color(.systemGroupedBackground)
                    .ignoresSafeArea()

                ScrollView {

                    VStack(spacing: 25) {

                        // HEADER

                        VStack(alignment: .leading, spacing: 6) {

                            Text("CallSim")
                                .font(.largeTitle)
                                .bold()

                            Text("Create your simulated incoming call.")
                                .foregroundColor(.secondary)

                        }
                        .frame(maxWidth: .infinity, alignment: .leading)

                        // PROFILE PHOTO

                        VStack(spacing: 12) {

                            PhotosPicker(
                                selection: $selectedPhoto,
                                matching: .images
                            ) {

                                ZStack {

                                    Circle()
                                        .fill(Color.gray.opacity(0.15))
                                        .frame(width: 110, height: 110)

                                    if let profileImage {

                                        Image(uiImage: profileImage)
                                            .resizable()
                                            .scaledToFill()
                                            .frame(width: 110, height: 110)
                                            .clipShape(Circle())

                                    } else {

                                        Image(systemName: "person.crop.circle.fill")
                                            .font(.system(size: 75))
                                            .foregroundColor(.gray)

                                    }

                                    Image(systemName: "plus.circle.fill")
                                        .foregroundColor(.blue)
                                        .background(Color.white.clipShape(Circle()))
                                        .offset(x: 40, y: 40)

                                }

                            }

                            Text("Add Caller Photograph")
                                .font(.subheadline)
                                .foregroundColor(.secondary)

                        }

                        .onChange(of: selectedPhoto) { newItem in

                            Task {

                                if let data = try? await newItem?.loadTransferable(type: Data.self),
                                   let image = UIImage(data: data) {

                                    await MainActor.run {
                                        profileImage = image
                                    }

                                }

                            }

                        }

                        // CALLER DETAILS

                        VStack(alignment: .leading, spacing: 15) {

                            Text("Caller Information")
                                .font(.headline)

                            TextField("Caller Name", text: $callerName)
                                .padding()
                                .background(Color(.secondarySystemGroupedBackground))
                                .cornerRadius(12)

                            TextField("Phone Number", text: $phoneNumber)
                                .keyboardType(.phonePad)
                                .padding()
                                .background(Color(.secondarySystemGroupedBackground))
                                .cornerRadius(12)

                        }

                        // SCHEDULING

                        VStack(alignment: .leading, spacing: 15) {

                            Text("Call Scheduling")
                                .font(.headline)

                            HStack {

                                Text("Call Delay")

                                Spacer()

                                Text("\(Int(callDelay)) seconds")
                                    .foregroundColor(.blue)
                                    .bold()

                            }

                            Slider(
                                value: $callDelay,
                                in: 0...60,
                                step: 5
                            )

                            Text("Your simulated call will begin after the selected delay.")
                                .font(.caption)
                                .foregroundColor(.secondary)

                        }

                        // GENERATE BUTTON

                        Button {

                            generateCall()

                        } label: {

                            HStack {

                                Image(systemName: "phone.fill")

                                Text("Generate Call")

                                    .fontWeight(.bold)

                            }

                            .frame(maxWidth: .infinity)
                            .padding()
                            .foregroundColor(.white)
                            .background(Color.blue)
                            .cornerRadius(15)

                        }

                        .disabled(callerName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)

                        Spacer(minLength: 30)

                    }

                    .padding()

                }

            }

            .navigationBarTitleDisplayMode(.inline)

            .fullScreenCover(isPresented: $showIncomingCall) {

                IncomingCallView(
                    callerName: callerName,
                    phoneNumber: phoneNumber,
                    profileImage: profileImage,
                    isPresented: $showIncomingCall
                )

            }

        }

    }

    func generateCall() {

        callTask?.cancel()

        let task = DispatchWorkItem {

            showIncomingCall = true

        }

        callTask = task

        DispatchQueue.main.asyncAfter(
            deadline: .now() + callDelay,
            execute: task
        )

    }

}
