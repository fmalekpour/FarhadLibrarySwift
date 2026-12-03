//
//  FMWaitUI.swift
//  FarhadLibrarySwift
//
//  Created by Farhad Malekpour on 11/25/25.
//

#if os(iOS) || os(tvOS)

import Foundation
import SwiftUI
import UIKit
import Combine

@available(iOS 17.0, *)
@available(tvOS 26.0, *)
final public class FMWaitView {
	static public let shared = FMWaitView()
	
	public enum WaitType{
		case basic
		case progress
		case dialog
	}
	
	public enum TitleMode: Int, CaseIterable{
		case center
		case topLeading
	}
	
	
	public struct Theme{
		public var background: AnyView = AnyView(Rectangle().fill(.regularMaterial))
		public var titleBackground: AnyView = AnyView(Rectangle().fill(.regularMaterial))
		public var titleTextColor: Color = .primary
		public var messageTextColor: Color = .secondary
		public var progressColor: Color = .accentColor
		public var progressTextColor: Color = .secondary
		public var buttonTextColor: Color = .primary
		public var separatorColor: Color = .secondary
		public var maximumWidth: CGFloat = 280
		
		public init(
			background: AnyView? = nil,
			titleBackground: AnyView? = nil,
			titleTextColor: Color? = nil,
			messageTextColor: Color? = nil,
			progressColor: Color? = nil,
			progressTextColor: Color? = nil,
			buttonTextColor: Color? = nil,
			separatorColor: Color? = nil,
			maximumWidth: CGFloat? = nil)
		{
			if let background = background { self.background = background }
			if let titleBackground = titleBackground { self.titleBackground = titleBackground }
			if let titleTextColor = titleTextColor { self.titleTextColor = titleTextColor }
			if let messageTextColor = messageTextColor { self.messageTextColor = messageTextColor }
			if let progressColor = progressColor { self.progressColor = progressColor }
			if let progressTextColor = progressTextColor { self.progressTextColor = progressTextColor }
			if let buttonTextColor = buttonTextColor { self.buttonTextColor = buttonTextColor }
			if let separatorColor = separatorColor { self.separatorColor = separatorColor }
			if let maximumWidth = maximumWidth { self.maximumWidth = maximumWidth }
		}
	}
	
	@Observable
	fileprivate class Info {
		var mWaitType: WaitType = .basic
		var mTitle: String = "Please wait…"
		var mMessage: String? = nil
		var mProgress: Progress = Progress()
		var mButtons: [ButtonInfo] = []
		var mTitleMode: TitleMode = .center
		var mTheme: Theme = Theme()
	}
	
	
	public struct ButtonInfo: Identifiable
	{
		public var id: String = UUID().uuidString
		public var mRole: ButtonRole? = nil
		public var mTitle: String
		public var mIsEnabled: Bool = true
		public var mAction: () -> Void
		public init(id: String? = nil, mRole: ButtonRole? = nil, mTitle: String, mIsEnabled: Bool? = nil, mAction: @escaping () -> Void) {
			if let id = id {	self.id = id	}
			if let mIsEnabled = mIsEnabled { self.mIsEnabled = mIsEnabled }
			self.mRole = mRole
			self.mTitle = mTitle
			self.mAction = mAction
		}
	}
	
	private var mInfo: Info = Info()
	
	private var window: UIWindow?
	private var hostingController: UIHostingController<GlobalWaitViewHUD>?
	
	public init() {}
	
	public func show(title: String = "Please wait…", message: String? = nil, type: WaitType = .basic, buttons: [ButtonInfo] = [])
	{

		guard let scene = UIApplication.shared.connectedScenes
			.compactMap({ $0 as? UIWindowScene })
			.first(where: { $0.activationState == .foregroundActive }) else {
			return
		}
		
		mInfo.mWaitType = type
		mInfo.mTitle = title
		mInfo.mMessage = message
		mInfo.mButtons = buttons
		
		if window == nil {
			let hudView = GlobalWaitViewHUD(mInfo: mInfo)
			
			let hosting = UIHostingController(rootView: hudView)
			hosting.view.backgroundColor = .clear
			
			let window = UIWindow(windowScene: scene)
			window.rootViewController = hosting
			window.windowLevel = .alert + 1
			window.backgroundColor = .clear
			
			self.window = window
			self.hostingController = hosting
		} else if let hosting = hostingController {
			hosting.rootView = GlobalWaitViewHUD(mInfo: mInfo)
		}
		
		window?.isHidden = false
	}
	
	public func hide() {
		window?.isHidden = true
	}
	
	public func setType(_ WaitType: WaitType) {
		mInfo.mWaitType = WaitType
	}
	
	public func setTitle(_ title: String) {
		mInfo.mTitle = title
	}
	
	public func setMessage(_ message: String?) {
		mInfo.mMessage = message
	}
	
	public func setProgress(_ progress: Progress) {
		mInfo.mProgress = progress
	}
	
	public func setButtons(_ buttons: [ButtonInfo]) {
		mInfo.mButtons = buttons
	}
	
	public func addButton(_ button: ButtonInfo) {
		mInfo.mButtons.append(button)
	}
	
	public func setTitleMode(_ mode: TitleMode) {
		mInfo.mTitleMode = mode
	}
	
	public func setTheme(_ theme: Theme) {
		mInfo.mTheme = theme
	}
	
	public func setTheme(_ theme: (Theme) -> Theme) {
		mInfo.mTheme = theme(mInfo.mTheme)
	}
	
}

@available(iOS 17.0, *)
@available(tvOS 26.0, *)
private struct GlobalWaitViewHUD: View {
	var mInfo: FMWaitView.Info
	
	var body: some View {
		ZStack {
			// Dim background
			Color.black.opacity(0.35)
				.ignoresSafeArea()
			
			VStack(spacing: 0) {
				
				VStack(spacing: 0){
					switch mInfo.mTitleMode {
						case .center:
							Text(mInfo.mTitle)
								.font(.headline)
								.multilineTextAlignment(.center)
								.padding(.bottom, 16)
						case .topLeading:
							VStack(spacing: 0){
								HStack{
									Text(mInfo.mTitle)
										.font(.headline)
										.foregroundStyle(mInfo.mTheme.titleTextColor)
										.multilineTextAlignment(.leading)
									Spacer()
									if mInfo.mWaitType == .progress || mInfo.mWaitType == .basic
									{
										ProgressView()
											.progressViewStyle(.circular)
											.tint(mInfo.mTheme.titleTextColor)
									}
								}
								.padding(.vertical, 8)
								.padding(.horizontal, 10)
								.background(content: {
									mInfo.mTheme.titleBackground
								})
								
								Rectangle()
									.frame(height: 0.5)
									.foregroundStyle(mInfo.mTheme.separatorColor)
							}
					}
				}

				VStack(spacing: 16){
					if mInfo.mTitleMode == .center
					{
						if mInfo.mWaitType == .progress || mInfo.mWaitType == .basic
						{
							ProgressView()
								.progressViewStyle(.circular)
						}
					}
					
					
					if let message = mInfo.mMessage, !message.isEmpty {
						Text(message)
							.font(.subheadline)
							.multilineTextAlignment(.center)
							.foregroundStyle(mInfo.mTheme.messageTextColor)
							.padding(.bottom, 5)
					}
					
					if mInfo.mWaitType == .progress
					{
						VStack{
							if mInfo.mProgress.isFractionOnly
							{
								Text("\(Int((mInfo.mProgress.fractionCompleted * 100).rounded()))%")
									.font(.title)
									.fontWeight(.light)
									.foregroundStyle(mInfo.mTheme.messageTextColor)
							}
							
							
							ProgressView(value: T4.CAP(mInfo.mProgress.fractionCompleted, minimum: 0.0, maximum: 1.0))
								.progressViewStyle(.linear)
								.tint(mInfo.mTheme.progressColor)
								
							HStack{
								if !mInfo.mProgress.isFractionOnly
								{
									Text("\(mInfo.mProgress.completedUnitCount.sizeString(mode: .MB)) / \(mInfo.mProgress.totalUnitCount.sizeString(mode: .MB))")
										.font(.caption)
										.foregroundStyle(mInfo.mTheme.progressTextColor)
									
									Spacer()
									Text("\(Int((mInfo.mProgress.fractionCompleted * 100).rounded()))%")
										.font(.caption)
										.foregroundStyle(mInfo.mTheme.progressTextColor)
								}
							}
						}
						.monospacedDigit()
					}
					
					if mInfo.mButtons.count > 0 {
						if #available(iOS 26.0, *) {
							GlassEffectContainer(spacing: 5) {
								HStack(spacing: 5) {
									ForEach(mInfo.mButtons){ button in
										Button(role: button.mRole, action: button.mAction) {
											Text(button.mTitle)
												.foregroundStyle(mInfo.mTheme.buttonTextColor)
												.frame(maxWidth: .infinity)
										}
										.buttonStyle(.glass)
										.disabled(!button.mIsEnabled)
									}
								}
								.frame(maxWidth: .infinity)
								.padding(.top, 10)
							}
						} else {
							HStack(spacing: 5) {
								ForEach(mInfo.mButtons){ button in
									Button(role: button.mRole, action: button.mAction) {
										Text(button.mTitle)
											.foregroundStyle(mInfo.mTheme.buttonTextColor)
											.frame(maxWidth: .infinity)
									}
									.buttonStyle(.bordered)
									.disabled(!button.mIsEnabled)
								}
							}
							.frame(maxWidth: .infinity)
							.padding(.top, 10)
						}
					}
				}
				.padding(inPadding)
			}
			.padding(outPadding)
			.frame(maxWidth: mInfo.mTheme.maximumWidth)
			//.background(.regularMaterial)
			.background(content: {
				mInfo.mTheme.background
				/*
				ZStack{
					Rectangle()
						.fill(mInfo.mTheme.backgroundColor)
					Rectangle()
						.foregroundStyle(mInfo.mTheme.backgroundMaterial)
						//.fill(mInfo.mTheme.backgroundMaterial)
				}
				*/
			})
			.cornerRadius(radius)
			.shadow(radius: radius)
		}
	}
	var outPadding: CGFloat {
		switch mInfo.mTitleMode {
			case .center:		return 24
			case .topLeading:	return 0
		}
	}
	var inPadding: CGFloat {
		switch mInfo.mTitleMode {
			case .center:		return 0
			case .topLeading:	return 24
		}
	}
	var radius: CGFloat {
		switch mInfo.mTitleMode {
			case .center:		return 20
			case .topLeading:	return 14
		}
	}
}




@available(iOS 17.0, *)
@available(tvOS 26.0, *)
private struct FMWaitViewPreview: View {
	
	@AppStorage("FMWaitViewPreviewTitleMode") var mTitleMode: FMWaitView.TitleMode = .center
	@State var mTheme: FMWaitView.Theme = FMWaitView.Theme()
	
	var body: some View {
		VStack(spacing: 10){
			Button("Show Basic") {
				FMWaitView.shared.show(title: "Loading", message: "Please wait while we process your request.")
				
				DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
					FMWaitView.shared.hide()
				}
			}
			
			Button("Show Change Text") {
				FMWaitView.shared.show(title: "Loading", message: "Please wait while we process your request.")
				
				DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
					FMWaitView.shared.show(title: "Phase 2", message: "Now we are doing phase 2")
					
					DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
						FMWaitView.shared.hide()
					}
				}
				
			}
			
			Button("Show Change Type") {
				FMWaitView.shared.show(title: "Loading", message: "Please wait while we process your request.")
				
				DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
					FMWaitView.shared.setType(.progress)
					
					DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
						FMWaitView.shared.hide()
					}
				}
				
			}
			
			Button("Show Progress") {
				FMWaitView.shared.show(title: "Loading", message: "Downloading file...", type: .progress)
				FMWaitView.shared.setProgress(Progress(totalUnitCount: 100000, completedUnitCount: 5000)  )
				
				DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
					FMWaitView.shared.setProgress(Progress(totalUnitCount: 100000, completedUnitCount: 25000)  )
					DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
						FMWaitView.shared.setProgress(Progress(totalUnitCount: 100000, completedUnitCount: 35000)  )
						DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
							FMWaitView.shared.setProgress(Progress(totalUnitCount: 100000, completedUnitCount: 60000)  )
							DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
								FMWaitView.shared.setProgress(Progress(totalUnitCount: 100000, completedUnitCount: 95000)  )
								DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
									FMWaitView.shared.hide()
								}
							}
						}
					}
				}
			}
			
			Button("Show Progress Fraction Only") {
				FMWaitView.shared.show(title: "Loading", message: "Downloading file...", type: .progress)
				FMWaitView.shared.setProgress(Progress(fractionCompleted: 0.0)  )
				
				DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
					FMWaitView.shared.setProgress(Progress(fractionCompleted: 0.20)  )
					DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
						FMWaitView.shared.setProgress(Progress(fractionCompleted: 0.60)  )
						DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
							FMWaitView.shared.setProgress(Progress(fractionCompleted: 0.75)  )
							DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
								FMWaitView.shared.setProgress(Progress(fractionCompleted: 1.0)  )
								DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
									FMWaitView.shared.hide()
								}
							}
						}
					}
				}
			}
			
			Button("Dialog with buttons") {
				FMWaitView.shared.show(title: "Warning", message: "Something bad happened", type: .dialog, buttons: [
					.init(mRole: .cancel, mTitle: "Cancel", mAction: { print("Cancel tapped"); FMWaitView.shared.hide() }),
					.init(mTitle: "OK", mAction: { print("OK tapped") })
				])
			}
			
			Divider()
			HStack{
				Text("Title Mode:")
				
				Picker(selection: $mTitleMode) {
					ForEach(FMWaitView.TitleMode.allCases, id: \.self) { mode in
						Text("\(mode)".capitalized).tag(mode)
					}
				} label: {
					
				}
				.pickerStyle(.segmented)
				.fixedSize(horizontal: true, vertical: false)
			}

			HStack{
				Button {
					FMWaitView.shared.setTheme(.init())
				} label: {
					Text("Theme Default")
				}

				Button {
					FMWaitView.shared.setTheme(.init(
						background: AnyView(Rectangle().fill(.red)),
						titleBackground: AnyView(Rectangle().fill(.blue)),
						titleTextColor: .white,
						messageTextColor: .yellow,
						progressColor: .green,
						progressTextColor: .cyan,
						buttonTextColor: .white,
						separatorColor: .white
					))
				} label: {
					Text("Theme1")
				}

			}
			
		}
		.buttonStyle(.bordered)
		.onChange(of: mTitleMode, initial: true) { oldValue, newValue in
			FMWaitView.shared.setTitleMode(newValue)
		}
	}
}

@available(iOS 17.0, *)
@available(tvOS 26.0, *)
#Preview("FMWaitView") {
	FMWaitViewPreview()
}

public
extension Progress {
	convenience init(totalUnitCount: Int64, completedUnitCount: Int64) {
		self.init()
		self.totalUnitCount = totalUnitCount
		self.completedUnitCount = completedUnitCount
	}
	convenience init(fractionCompleted: Double) {
		self.init()
		self.totalUnitCount = 100_000_000_000_000
		self.completedUnitCount = Int64(fractionCompleted * 100_000_000_000_000)
	}
	
	var isFractionOnly: Bool {
		get {
			return totalUnitCount == 100_000_000_000_000
		}
	}
	
	
	
}

#endif
