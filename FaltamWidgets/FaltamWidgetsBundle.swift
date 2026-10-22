import SwiftUI
import WidgetKit

@main
struct FaltamWidgetsBundle: WidgetBundle {
    var body: some Widget {
        CountdownWidget()
        UpcomingWidget()
        CountdownLiveActivityWidget()
    }
}
