//
//  FMSwitcher.swift
//  FarhadLibrarySwift
//
//  Created by Farhad Malekpour on 10/15/26.
//

import SwiftUI

@available(iOS 17.0, *)
public struct FMSwitcher<Selection: Hashable>: View {
	
	public init(selectedItem: Binding<Selection>, items: [FMSwitcherItem<Selection>]) {
		self._selectedItem = selectedItem
		self.items = items
	}
	
	public func setLeftImage(_ image: Image) -> Self {
		var copy = self
		copy.mImageLeft = image
		return copy
	}
	
	public func setRightImage(_ image: Image) -> Self {
		var copy = self
		copy.mImageRight = image
		return copy
	}
	
	
	/// Controls automatic replacement of an unavailable selection with the first item.
	/// Defaults to true. Explicit user actions remain available when false.
	public func setAutomaticSelectionEnabled(_ enabled: Bool) -> Self {
		var copy = self
		copy.mAutomaticSelectionEnabled = enabled
		return copy
	}
	
	public func withConfig(_ conf: (_ config: Configuration) -> Configuration) -> Self
	{
		var copy = self
		copy.mConfig = conf(mConfig)
		return copy
	}

	
	public final class Configuration{
		public var buttonOpacityWhenDisabled: CGFloat = 0.4
		public var buttonPaddingFromEdge: CGFloat = 5.0
		public var buttonImageScale: Image.Scale = .small
		public var buttonScaleEffect: CGFloat = 0.85
		public var textPaddingHorizontal: CGFloat = 20
		public var textPaddingVertical: CGFloat = 4
		public var textMinimumScaleFactor: CGFloat = 0.8
		public var textLineLimit: Int = 1
		public var minimumSizeCharacters: Int = 4
	}
	
	
	private var mAutomaticSelectionEnabled = true
	@Environment(\.isEnabled) private var isEnabled
	
	@Binding private var selectedItem: Selection
	private var items: [FMSwitcherItem<Selection>]
	
	private var mImageLeft: Image = Image(systemName: "chevron.left")
	private var mImageRight: Image = Image(systemName: "chevron.right")
	private var mConfig: Configuration = Configuration()
	@State private var mSize: CGSize = CGSize(width: 1, height: 1)
	@State private var mOffset: CGFloat = 0
	
	public var body: some View {
		ZStack{
			ForEach(items, id: \.id) { item in
				Text(item.title)
					.lineLimit(mConfig.textLineLimit)
					.opacity(0.0)
			}
			Text("\(String(repeating: "W", count: mConfig.minimumSizeCharacters))")
				.lineLimit(mConfig.textLineLimit)
				.opacity(0.0)
		}
		.frame(maxWidth: .infinity)
		.padding(.vertical, mConfig.textPaddingVertical)
		.padding(.horizontal, mConfig.textPaddingHorizontal)
		.overlay(alignment: .leading, content: {
			HStack(spacing: 0, content: {
				ForEach(items, id: \.id) { item in
					Text(item.title)
						.lineLimit(mConfig.textLineLimit)
						.minimumScaleFactor(mConfig.textMinimumScaleFactor)
						.padding(.horizontal, mConfig.textPaddingHorizontal)
						.frame(width: mSize.width, alignment: .center)
						.clipped()
				}
			})
			.offset(x: mOffset)
			// Do not display a different item as selected when automatic correction is off.
			.opacity(items.contains(where: { $0.id == selectedItem }) ? 1 : 0)
		})
		.fmReportSize(initial: true, { size in
			mSize = size
		})
		.overlay(content: {
			HStack {
				Button {
					leftClicked()
				} label: {
					HStack{
						mImageLeft
							.imageScale(mConfig.buttonImageScale)
							.scaleEffect(mConfig.buttonScaleEffect)
							.foregroundStyle(.tint)
						Spacer()
					}
					.padding(.leading, mConfig.buttonPaddingFromEdge)
					.frame(maxHeight: .infinity)
					.opacity((items.isEmpty || selectedItem == items.first?.id) ? mConfig.buttonOpacityWhenDisabled : 1.0)
					.grayscale((items.isEmpty || selectedItem == items.first?.id) ? 1.0 : 0.0)
				}
				.disabled((items.isEmpty || selectedItem == items.first?.id))
				
				
				
				
				Button {
					rightClicked()
				} label: {
					HStack{
						Spacer()
						mImageRight
							.imageScale(mConfig.buttonImageScale)
							.scaleEffect(mConfig.buttonScaleEffect)
							.foregroundStyle(.tint)
					}
					.padding(.trailing, mConfig.buttonPaddingFromEdge)
					.frame(maxHeight: .infinity)
					.opacity((items.isEmpty || selectedItem == items.last?.id) ? mConfig.buttonOpacityWhenDisabled : 1.0)
					.grayscale((items.isEmpty || selectedItem == items.last?.id) ? 1.0 : 0.0)
				}
				.disabled((items.isEmpty || selectedItem == items.last?.id))
				
			}
			.buttonStyle(.borderless)
			.buttonRepeatBehavior(.enabled)
			
			
		})
		.onChange(of: selectedItem, initial: true, { oldValue, newValue in
			self.updateSelection(newValue: newValue, animated: oldValue != newValue)
		})
		.onChange(of: items, initial: true, { oldValue, newValue in
			self.updateSelection(newValue: selectedItem, animated: false)
		})
		.onChange(of: mSize, initial: true, { oldValue, newValue in
			self.updateSelection(newValue: selectedItem, animated: false)
		})
		.onChange(of: mAutomaticSelectionEnabled) { _, _ in
			updateSelection(newValue: selectedItem, animated: false)
		}
		.clipped()
		.accessibilityElement(children: .ignore)
		.accessibilityLabel(Text("Selection"))
		.accessibilityValue(Text(items.first(where: { $0.id == selectedItem })?.title ?? ""))
		.accessibilityAdjustableAction { direction in
			guard isEnabled, !items.isEmpty else { return }
			switch direction {
				case .increment:
					rightClicked()
				case .decrement:
					leftClicked()
				@unknown default:
					break
			}
		}
	}
	
	private func updateSelection(newValue: Selection, animated: Bool)
	{
		if let newItem = items.first(where: { $0.id == newValue })
		{
			moveToItem(newItem, animated: animated)
		}
		else if mAutomaticSelectionEnabled, let item = items.first
		{
			selectedItem = item.id
			moveToItem(item, animated: animated)
		}
	}
	
	private func leftClicked()
	{
		guard isEnabled else { return }
		// An explicit action may select the first item even when automatic correction is off.
		if !items.contains(where: { $0.id == selectedItem }) {
			if let firstItem = items.first {
				selectedItem = firstItem.id
			}
			return
		}
		items.first(where: { $0.id == selectedItem }).map { currentItem in
			if let currentIndex = items.firstIndex(of: currentItem), currentIndex > 0
			{
				let newItem = items[currentIndex - 1]
				selectedItem = newItem.id
			}
		}
	}
	
	private func rightClicked()
	{
		guard isEnabled else { return }
		// An explicit action may select the first item even when automatic correction is off.
		if !items.contains(where: { $0.id == selectedItem }) {
			if let firstItem = items.first {
				selectedItem = firstItem.id
			}
			return
		}
		items.first(where: { $0.id == selectedItem }).map { currentItem in
			if let currentIndex = items.firstIndex(of: currentItem), currentIndex < items.count - 1
			{
				let newItem = items[currentIndex + 1]
				selectedItem = newItem.id
			}
		}
	}
	
	private func moveToItem(_ item: FMSwitcherItem<Selection>, animated: Bool = true)
	{
		let index = items.firstIndex(of: item) ?? 0
		if animated
		{
			withAnimation(.bouncy(duration: 0.2)) {
				mOffset = CGFloat(-index) * mSize.width
			}
		}
		else
		{
			mOffset = CGFloat(-index) * mSize.width
		}
	}
}

public struct FMSwitcherItem<ID: Hashable>: Hashable
{
	public var id: ID
	public var title: String
	
	public init(id: ID, title: String) {
		self.id = id
		self.title = title
	}
	
	public static func Item(id: ID, title: String) -> Self
	{
		FMSwitcherItem(id: id, title: title)
	}
}

@available(iOS 17.0, *)
public extension FMSwitcher where Selection == Bool {
	static func BinarySwitcher(
		isOn: Binding<Bool>,
		leftTitle: String = "Off",
		rightTitle: String = "On"
	) -> Self {
		FMSwitcher(selectedItem: isOn, items: [
			FMSwitcherItem(id: false, title: leftTitle),
			FMSwitcherItem(id: true, title: rightTitle)
		])
	}
}


@available(iOS 17.0, *)
private struct FMSwitcherPreview: View {
	@State var selectedItem: Int = 2
	@State var selectedItemAlt: Int = 1
	@State var isOn: Bool = true
	@State var widthTest: CGFloat = 200
	
	init() {
		print("Preview Init")
	}
	
	var body: some View {
		NavigationStack
		{
			VStack{
				
				FMSwitcher(selectedItem: $selectedItem, items: [
					FMSwitcherItem(id: 1, title: "Item 1"),
					FMSwitcherItem(id: 2, title: "Another Item 2"),
					FMSwitcherItem(id: 3, title: "Item 385")
				])
				
				FMSwitcher(selectedItem: $selectedItemAlt, items: [
					FMSwitcherItem(id: 1, title: "Item 1"),
					FMSwitcherItem(id: 2, title: "Another Item 2"),
					FMSwitcherItem(id: 3, title: "Item 385")
				])
				.font(.footnote)
				
				FMSwitcher(selectedItem: $selectedItem, items: [
					FMSwitcherItem(id: 1, title: "Item 1"),
					FMSwitcherItem(id: 2, title: "Another Item 2"),
					FMSwitcherItem(id: 3, title: "Item 385")
				])
				.tint(.green)
				.frame(width: 100)
				
				Divider()
				FMSwitcher(selectedItem: $selectedItem, items: [
					FMSwitcherItem(id: 1, title: "Item 1"),
					FMSwitcherItem(id: 2, title: "Another Item 2"),
					FMSwitcherItem(id: 3, title: "Item 385")
				])
				.frame(maxWidth: widthTest)
				.foregroundStyle(.white)
				.tint(.yellow)
				.background {
					RoundedRectangle(cornerRadius: 12)
						.fill(Color.brown)
				}
				HStack{
					Button("Small", action: {widthTest = 100})
					Button("Medium", action: {widthTest = 200})
					Button("Large", action: {widthTest = 300})
				}
				Divider()
				
				FMSwitcher(selectedItem: $selectedItem, items: [
					FMSwitcherItem(id: 1, title: "Item 1"),
					FMSwitcherItem(id: 2, title: "Another Item 2"),
					FMSwitcherItem(id: 3, title: "Item 385")
				])
				.foregroundStyle(.white)
				.tint(.yellow)
				.background {
					RoundedRectangle(cornerRadius: 6)
						.fill(Color.brown)
				}
				.padding(.horizontal)
				
				HStack{
					FMSwitcher.BinarySwitcher(isOn: $isOn)
						.background {
							RoundedRectangle(cornerRadius: 6)
								.fill(Color.brown)
						}
						.fixedSize(horizontal: true, vertical: false)
					Text("Value: \(isOn ? "On" : "Off")")
				}

				Divider()
				
				FMSwitcherPreview2()
				
				
				
			}
		}
	}
}

@available(iOS 17.0, *)
private struct FMSwitcherPreview2: View {
	@State var selectedItem: Int = 8
	@State var items: [FMSwitcherItem<Int>] = [
		FMSwitcherItem(id: 1, title: "Option 1"),
		FMSwitcherItem(id: 2, title: "Option 2"),
		FMSwitcherItem(id: 3, title: "Option 3 a bit bigger")
	]
	var body: some View {
		Button {
			items = [
				FMSwitcherItem(id: 10, title: "Option 10"),
				FMSwitcherItem(id: 11, title: "Option 11"),
				FMSwitcherItem(id: 12, title: "Option 12"),
				FMSwitcherItem(id: 13, title: "Option 13")
			]
		} label: {
			Text("Change")
		}
		
		FMSwitcher(selectedItem: $selectedItem, items: items)
	}
}

#Preview {
	if #available(iOS 17.0, *) {
		FMSwitcherPreview()
	} else {
		// Fallback on earlier versions
	}
}
