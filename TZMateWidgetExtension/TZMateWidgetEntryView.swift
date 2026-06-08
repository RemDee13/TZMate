//
//  TZ Mate
//  Copyright (c) 2026 Anton Pavlov
//  GitHub: https://github.com/RemDee13
//  Licensed under the MIT License.
//

import AppKit
import SwiftUI
import WidgetKit

struct TZMateWidgetEntryView: View {
    @Environment(\.widgetFamily) private var widgetFamily

    let entry: TZMateWidgetEntry

    private let timeZoneService = TimeZoneService()

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            header

            if entry.contacts.isEmpty && entry.fileReadErrorDescription != nil {
                debugFileReadError
            } else if entry.contacts.isEmpty && entry.decodeErrorDescription != nil {
                debugDecodeError
            } else if entry.contacts.isEmpty && entry.allContactsCount > 0 {
                debugDataExistsButEntryEmpty
            } else if entry.contacts.isEmpty {
                emptyState
            } else {
                contactList
            }

            debugContactCount
        }
        .padding(10)
        .widgetContainerBackground()
        .widgetURL(URL(string: "tzmate://open"))
    }

    private var header: some View {
        HStack {
            Text("TZ Mate")
                .font(.headline)

            Spacer()

            Text(timeZoneService.formatTime(entry.date, in: entry.settings.defaultTimeZoneIdentifier, format: entry.settings.timeFormat))
                .font(.caption)
                .foregroundStyle(.secondary)
                .monospacedDigit()
        }
    }

    private var emptyState: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text("No contacts yet")
                .font(.subheadline.weight(.semibold))

            Text("Add contacts in TZ Mate")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
    }

    private var contactList: some View {
        VStack(alignment: .leading, spacing: rowSpacing) {
            ForEach(entry.contacts) { contact in
                contactRow(contact)
            }
        }
    }

    @ViewBuilder
    private var debugContactCount: some View {
        #if DEBUG
        Text("DEBUG \(providerTimeText) · probe \(probeStatusText) · src \(entry.sourceDescription) · grp \(entry.appGroupContainerPath == nil ? "no" : "yes") · file \(entry.sharedFileExists ? "yes" : "no") · read \(entry.allContactsCount > 0 ? "yes" : "no") · dec \(entry.allContactsCount) · ent \(entry.entryContactsCount)")
            .font(.system(size: 8, weight: .regular, design: .monospaced))
            .foregroundStyle(.secondary)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
        #else
        EmptyView()
        #endif
    }

    @ViewBuilder
    private var debugFileReadError: some View {
        #if DEBUG
        VStack(alignment: .leading, spacing: 3) {
            Text("DEBUG: file read failed")
                .font(.caption2.weight(.semibold))

            Text(entry.fileReadErrorDescription ?? "")
                .font(.system(size: 8, weight: .regular, design: .monospaced))
                .foregroundStyle(.secondary)
                .lineLimit(3)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        #else
        emptyState
        #endif
    }

    @ViewBuilder
    private var debugDecodeError: some View {
        #if DEBUG
        VStack(alignment: .leading, spacing: 3) {
            Text("DEBUG: contact decode failed")
                .font(.caption2.weight(.semibold))

            Text(entry.decodeErrorDescription ?? "")
                .font(.system(size: 8, weight: .regular, design: .monospaced))
                .foregroundStyle(.secondary)
                .lineLimit(3)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        #else
        emptyState
        #endif
    }

    @ViewBuilder
    private var debugDataExistsButEntryEmpty: some View {
        #if DEBUG
        VStack(alignment: .leading, spacing: 3) {
            Text("DEBUG: data exists but entry contacts empty")
                .font(.caption2.weight(.semibold))

            if let decodeErrorDescription = entry.decodeErrorDescription {
                Text(decodeErrorDescription)
                    .font(.system(size: 8, weight: .regular, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        #else
        emptyState
        #endif
    }

    private func contactRow(_ contact: Contact) -> some View {
        let localTime = timeZoneService.formatTime(
            entry.date,
            in: contact.timeZoneIdentifier,
            format: entry.settings.timeFormat
        )
        let status = timeZoneService.timeStatus(for: entry.date, in: contact.timeZoneIdentifier)
        let difference = timeZoneService.timeDifferenceDescription(
            from: entry.settings.defaultTimeZoneIdentifier,
            to: contact.timeZoneIdentifier
        )

        return HStack(alignment: .firstTextBaseline, spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                Text(contact.name)
                    .font(.caption.weight(.semibold))
                    .lineLimit(1)

                Text(locationText(for: contact))
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)

                if widgetFamily == .systemLarge {
                    Text(difference)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer(minLength: 4)

            VStack(alignment: .trailing, spacing: 2) {
                Text(localTime)
                    .font(.caption.weight(.semibold))
                    .monospacedDigit()

                Text(status.displayName)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
    }

    private var rowSpacing: CGFloat {
        widgetFamily == .systemLarge ? 7 : 5
    }

    private var widgetFamilyName: String {
        switch widgetFamily {
        case .systemSmall:
            return "small"
        case .systemMedium:
            return "medium"
        case .systemLarge:
            return "large"
        default:
            return "other"
        }
    }

    private var providerTimeText: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        formatter.timeZone = TimeZone.current
        return formatter.string(from: entry.date)
    }

    private var probeStatusText: String {
        entry.probeFileExists && entry.probeFileReadable && entry.probeFileContents == SharedContactFileStore.probeContents
            ? "yes"
            : "no"
    }

    private func locationText(for contact: Contact) -> String {
        if widgetFamily == .systemSmall {
            return contact.cityName
        }

        return "\(contact.cityName), \(contact.countryName)"
    }
}

private extension View {
    @ViewBuilder
    func widgetContainerBackground() -> some View {
        if #available(macOS 14.0, *) {
            containerBackground(for: .widget) {
                Color(nsColor: .windowBackgroundColor)
            }
        } else {
            background(Color(nsColor: .windowBackgroundColor))
        }
    }
}
