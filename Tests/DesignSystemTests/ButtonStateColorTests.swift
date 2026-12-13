@testable import dsUIkit
import Foundation
import SwiftUI
import Testing

struct ButtonStateColorTests {
  @Test func `every appearance paints the same roles in every state`() throws {
    let report = ButtonStateColorReport.lines.joined(separator: "\n") + "\n"
    let url = URL(filePath: #filePath)
      .deletingLastPathComponent()
      .appending(path: "References/StateColors/state-colors.txt")
    let reference = try String(contentsOf: url, encoding: .utf8)
    if reference != report {
      Attachment.record(report, named: "state-colors.txt")
    }
    #expect(
      reference == report,
      "state colors differ from References/StateColors/state-colors.txt; the new report is attached"
    )
  }

  @Test(arguments: [
    (
      DSButtonAppearance.filled(.dsTertiaryAccent.background, foreground: .dsTertiaryAccent.label),
      DSButtonAppearance.testTertiaryContainer
    ),
    (
      DSButtonAppearance.container(.dsAccent.background, foreground: .dsAccent.label),
      DSButtonAppearance.testPrimaryContainer
    ),
    (DSButtonAppearance.outlined(.dsError, border: .dsError), DSButtonAppearance.testErrorOutline),
    (DSButtonAppearance.plain(.dsError), DSButtonAppearance.testErrorText)
  ])
  func `appearance factories reproduce the literal appearances`(
    factory: DSButtonAppearance,
    literal: DSButtonAppearance
  ) {
    #expect(ButtonStateColorReport.lines(for: factory) == ButtonStateColorReport.lines(for: literal))
  }

  @Test(arguments: ButtonStateColorReport.appearances, ButtonStateSample.all)
  func `show borders outlines only the appearances without a visible edge`(
    entry: NamedAppearance,
    sample: ButtonStateSample
  ) {
    let hidden = ButtonStateColorReport.line(for: entry.appearance, sample: sample)
    let shown = ButtonStateColorReport.line(for: entry.appearance, sample: sample, showsBorders: true)
    if !entry.outlinedByShowBorders {
      #expect(shown == hidden, "\(entry.name) changed with Show Borders")
    } else {
      #expect(shown.contains("border=dsSeparator.opaque "), "\(entry.name) has no outline: \(shown)")
      #expect(shown.hasSuffix("width=1.0"), "\(entry.name) has no 1 pt edge: \(shown)")
      #expect(hidden.hasSuffix("width=0.0"), "\(entry.name) already had an edge: \(hidden)")
    }
  }
}

struct NamedAppearance: CustomTestStringConvertible {
  let name: String
  let appearance: DSButtonAppearance
  let outlinedByShowBorders: Bool

  var testDescription: String {
    name
  }
}

struct ButtonStateSample: CustomTestStringConvertible {
  let name: String
  let isEnabled: Bool
  let isPressed: Bool

  static let all = [
    Self(name: "enabled", isEnabled: true, isPressed: false),
    Self(name: "pressed", isEnabled: true, isPressed: true),
    Self(name: "disabled", isEnabled: false, isPressed: false),
    Self(name: "disabledPressed", isEnabled: false, isPressed: true)
  ]

  var testDescription: String {
    name
  }
}

enum ButtonStateColorReport {
  static let appearances: [NamedAppearance] = [
    NamedAppearance(
      name: "primary",
      appearance: DSButtonHierarchy.primary.appearance(isDestructive: false),
      outlinedByShowBorders: false
    ),
    NamedAppearance(
      name: "secondary",
      appearance: DSButtonHierarchy.secondary.appearance(isDestructive: false),
      outlinedByShowBorders: false
    ),
    NamedAppearance(
      name: "bordered",
      appearance: DSButtonHierarchy.bordered.appearance(isDestructive: false),
      outlinedByShowBorders: false
    ),
    NamedAppearance(
      name: "tertiary",
      appearance: DSButtonHierarchy.tertiary.appearance(isDestructive: false),
      outlinedByShowBorders: true
    ),
    NamedAppearance(
      name: "destructivePrimary",
      appearance: DSButtonHierarchy.primary.appearance(isDestructive: true),
      outlinedByShowBorders: false
    ),
    NamedAppearance(
      name: "destructiveSecondary",
      appearance: DSButtonHierarchy.secondary.appearance(isDestructive: true),
      outlinedByShowBorders: false
    ),
    NamedAppearance(
      name: "destructiveBordered",
      appearance: DSButtonHierarchy.bordered.appearance(isDestructive: true),
      outlinedByShowBorders: false
    ),
    NamedAppearance(
      name: "destructiveTertiary",
      appearance: DSButtonHierarchy.tertiary.appearance(isDestructive: true),
      outlinedByShowBorders: true
    ),
    NamedAppearance(
      name: "iconPlain",
      appearance: DSIconButtonProminence.plain.appearance(isDestructive: false),
      outlinedByShowBorders: true
    ),
    NamedAppearance(
      name: "iconBordered",
      appearance: DSIconButtonProminence.bordered.appearance(isDestructive: false),
      outlinedByShowBorders: false
    ),
    NamedAppearance(
      name: "iconBorderedProminent",
      appearance: DSIconButtonProminence.primary.appearance(isDestructive: false),
      outlinedByShowBorders: false
    ),
    NamedAppearance(
      name: "iconDestructivePlain",
      appearance: DSIconButtonProminence.plain.appearance(isDestructive: true),
      outlinedByShowBorders: true
    ),
    NamedAppearance(
      name: "iconDestructiveBordered",
      appearance: DSIconButtonProminence.bordered.appearance(isDestructive: true),
      outlinedByShowBorders: false
    ),
    NamedAppearance(
      name: "iconDestructiveBorderedProminent",
      appearance: DSIconButtonProminence.primary.appearance(isDestructive: true),
      outlinedByShowBorders: false
    ),
    NamedAppearance(
      name: "fabPrimary",
      appearance: DSFABButtonVariant.primaryContainer.appearance,
      outlinedByShowBorders: false
    ),
    NamedAppearance(
      name: "fabSecondary",
      appearance: DSFABButtonVariant.secondaryContainer.appearance,
      outlinedByShowBorders: false
    ),
    NamedAppearance(
      name: "fabTertiary",
      appearance: DSFABButtonVariant.tertiaryContainer.appearance,
      outlinedByShowBorders: false
    ),
    NamedAppearance(
      name: "glassIconPlain",
      appearance: DSIconButtonProminence.plain.glassAppearance(isDestructive: false),
      outlinedByShowBorders: true
    ),
    NamedAppearance(
      name: "glassIconBordered",
      appearance: DSIconButtonProminence.bordered.glassAppearance(isDestructive: false),
      outlinedByShowBorders: true
    ),
    NamedAppearance(
      name: "glassIconPrimary",
      appearance: DSIconButtonProminence.primary.glassAppearance(isDestructive: false),
      outlinedByShowBorders: false
    ),
    NamedAppearance(
      name: "glassIconDestructivePlain",
      appearance: DSIconButtonProminence.plain.glassAppearance(isDestructive: true),
      outlinedByShowBorders: true
    ),
    NamedAppearance(
      name: "glassIconDestructiveBordered",
      appearance: DSIconButtonProminence.bordered.glassAppearance(isDestructive: true),
      outlinedByShowBorders: true
    ),
    NamedAppearance(
      name: "glassIconDestructivePrimary",
      appearance: DSIconButtonProminence.primary.glassAppearance(isDestructive: true),
      outlinedByShowBorders: false
    ),
    NamedAppearance(
      name: "glassFABPrimary",
      appearance: DSFABButtonVariant.primaryContainer.glassAppearance,
      outlinedByShowBorders: false
    ),
    NamedAppearance(
      name: "glassFABSecondary",
      appearance: DSFABButtonVariant.secondaryContainer.glassAppearance,
      outlinedByShowBorders: false
    ),
    NamedAppearance(
      name: "glassFABTertiary",
      appearance: DSFABButtonVariant.tertiaryContainer.glassAppearance,
      outlinedByShowBorders: false
    ),
    NamedAppearance(name: "customTertiaryContainer", appearance: .testTertiaryContainer, outlinedByShowBorders: false),
    NamedAppearance(name: "customPrimaryContainer", appearance: .testPrimaryContainer, outlinedByShowBorders: false),
    NamedAppearance(name: "customErrorOutline", appearance: .testErrorOutline, outlinedByShowBorders: false),
    NamedAppearance(name: "customErrorText", appearance: .testErrorText, outlinedByShowBorders: true),
    NamedAppearance(name: "customColor", appearance: .testCustomColor, outlinedByShowBorders: false)
  ]

  static var lines: [String] {
    appearances.flatMap { entry in
      lines(for: entry.appearance).map { "\(entry.name) \($0)" }
    }
  }

  static func lines(for appearance: DSButtonAppearance, showsBorders: Bool = false) -> [String] {
    ButtonStateSample.all.map { line(for: appearance, sample: $0, showsBorders: showsBorders) }
  }

  static func line(
    for appearance: DSButtonAppearance,
    sample: ButtonStateSample,
    showsBorders: Bool = false
  ) -> String {
    let visualState = appearance.visualState(
      isEnabled: sample.isEnabled,
      isPressed: sample.isPressed,
      showsBorders: showsBorders
    )
    return "\(sample.name) \(describe(visualState))"
  }

  private static func describe(_ visualState: DSButtonVisualState) -> String {
    let foreground = described(visualState.foreground)
    let background = described(visualState.background)
    let border = described(visualState.border)
    let overlay = described(visualState.overlay)
    return "fg=\(foreground) bg=\(background) border=\(border) overlay=\(overlay) width=\(visualState.borderWidth)"
  }
}
