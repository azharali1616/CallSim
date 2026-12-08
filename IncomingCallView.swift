import SwiftUI
import UIKit

struct IncomingCallView: View {

    let callerName: String
    let phoneNumber: String
    let profileImage: UIImage?

    @Binding var isPresented: Bool

    @State private var isCallActive = false
    @State private var callStartedAt: Date?

    @State private var animateButtons = false

    var body: some View {

        GeometryReader { geometry in

            ZStack {

                // MARK: FULL SCREEN BACKGROUND

                if let profileImage {

                    Image(uiImage: profileImage)
                        .resizable()
                        .scaledToFill()
                        .frame(
                            width: geometry.size.width,
                            height: geometry.size.height
                        )
                        .clipped()
                        .blur(radius: 35)
                        .overlay(Color.black.opacity(0.35))

                } else {

                    LinearGradient(
                        colors: [
                            Color(white: 0.22),
                            Color.black,
                            Color.black
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )

                }

                // MARK: DARK OVERLAY

                LinearGradient(
                    stops: [
                        .init(color: .black.opacity(0.15), location: 0),
                        .init(color: .clear, location: 0.35),
                        .init(color: .black.opacity(0.45), location: 0.65),
                        .init(color: .black.opacity(0.9), location: 1)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )

                // MARK: MAIN INTERFACE

                VStack(spacing: 0) {

                    // TOP CALL STATUS

                    Text(isCallActive ? "mobile" : "Incoming call")
                        .font(.system(size: 17, weight: .medium))
                        .foregroundColor(.white.opacity(0.85))
                        .padding(.top, 75)

                    Spacer()

                    // CALLER PHOTO

                    Group {

                        if let profileImage {

                            Image(uiImage: profileImage)
                                .resizable()
                                .scaledToFill()

                        } else {

                            Image(systemName: "person.fill")
                                .resizable()
                                .scaledToFit()
                                .padding(45)
                                .foregroundColor(.white)

                        }

                    }
                    .frame(width: 210, height: 210)
                    .background(Color.gray.opacity(0.4))
                    .clipShape(Circle())
                    .overlay {

                        Circle()
                            .stroke(
                                Color.white.opacity(0.25),
                                lineWidth: 1
                            )

                    }
                    .shadow(color: .black.opacity(0.3), radius: 25)

                    // CALLER DETAILS

                    VStack(spacing: 12) {

                        Text(callerName)
                            .font(.system(size: 38, weight: .semibold))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)

                        Text(
                            phoneNumber.isEmpty
                            ? "Unknown Number"
                            : phoneNumber
                        )
                        .font(.system(size: 18))
                        .foregroundColor(.white.opacity(0.8))

                    }
                    .padding(.top, 30)

                    Spacer()

                    // ACTIVE CALL TIMER

                    if isCallActive {

                        TimelineView(
                            .periodic(from: .now, by: 1)
                        ) { context in

                            let elapsed = Int(
                                context.date.timeIntervalSince(
                                    callStartedAt ?? context.date
                                )
                            )

                            Text(formatDuration(elapsed))
                                .font(.system(size: 18))
                                .foregroundColor(.white)

                        }

                        .padding(.bottom, 25)

                    }

                    // MARK: CALL CONTROLS

                    if isCallActive {

                        Button {

                            isPresented = false

                        } label: {

                            callButton(
                                icon: "phone.down.fill",
                                color: Color.red
                            )

                        }

                    } else {

                        HStack(spacing: 0) {

                            Spacer()

                            VStack(spacing: 14) {

                                Button {

                                    isPresented = false

                                } label: {

                                    callButton(
                                        icon: "phone.down.fill",
                                        color: Color(
                                            red: 1,
                                            green: 0.23,
                                            blue: 0.19
                                        )
                                    )

                                }

                                Text("Decline")
                                    .font(.system(size: 15))
                                    .foregroundColor(.white)

                            }

                            Spacer()

                            VStack(spacing: 14) {

                                Button {

                                    callStartedAt = Date()

                                    withAnimation {

                                        isCallActive = true

                                    }

                                } label: {

                                    callButton(
                                        icon: "phone.fill",
                                        color: Color(
                                            red: 0.20,
                                            green: 0.78,
                                            blue: 0.35
                                        )
                                    )

                                }

                                Text("Accept")
                                    .font(.system(size: 15))
                                    .foregroundColor(.white)

                            }

                            Spacer()

                        }

                    }

                    Spacer()
                        .frame(height: 65)

                }

                .padding(.horizontal, 30)
                .frame(
                    width: geometry.size.width,
                    height: geometry.size.height
                )

            }

            .frame(
                width: geometry.size.width,
                height: geometry.size.height
            )

            .background(Color.black)

        }

        .ignoresSafeArea(.all)

        .statusBarHidden(true)

        .preferredColorScheme(.dark)

    }


    // MARK: BUTTON DESIGN

    func callButton(
        icon: String,
        color: Color
    ) -> some View {

        Image(systemName: icon)
            .font(.system(size: 28, weight: .semibold))
            .foregroundColor(.white)
            .frame(width: 78, height: 78)
            .background(color)
            .clipShape(Circle())
            .shadow(
                color: .black.opacity(0.25),
                radius: 12
            )

    }


    // MARK: CALL TIMER

    func formatDuration(_ seconds: Int) -> String {

        let minutes = seconds / 60
        let remainingSeconds = seconds % 60

        return String(
            format: "%02d:%02d",
            minutes,
            remainingSeconds
        )

    }

}
