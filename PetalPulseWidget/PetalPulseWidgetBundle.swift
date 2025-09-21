import WidgetKit
import SwiftUI

@main
struct PetalPulseWidgetBundle: WidgetBundle {
    var body: some Widget {
        PetalPulseWidget()
        PetalPulseLockScreenWidget()
    }
}