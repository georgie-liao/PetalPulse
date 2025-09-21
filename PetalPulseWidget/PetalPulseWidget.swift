import WidgetKit
import SwiftUI

struct PetalPulseWidget: Widget {
    let kind: String = "PetalPulseWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: AffirmationProvider()) { entry in
            switch entry.widgetFamily {
            case .systemSmall:
                SmallWidgetView(entry: entry)
            case .systemMedium:
                MediumWidgetView(entry: entry)
            default:
                SmallWidgetView(entry: entry)
            }
        }
        .configurationDisplayName("PetalPulse")
        .description("Your daily affirmation right on your Home Screen.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct PetalPulseLockScreenWidget: Widget {
    let kind: String = "PetalPulseLockScreenWidget"
    
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: AffirmationProvider()) { entry in
            LockScreenWidgetView(entry: entry)
        }
        .configurationDisplayName("PetalPulse Lock Screen")
        .description("Quick access to your daily affirmation from the Lock Screen.")
        .supportedFamilies([.accessoryCircular, .accessoryRectangular, .accessoryInline])
    }
}

extension TimelineEntry {
    var widgetFamily: WidgetFamily {
        return .systemSmall
    }
}

extension AffirmationEntry {
    var widgetFamily: WidgetFamily {
        return .systemSmall
    }
}