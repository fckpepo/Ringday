import SwiftUI
import WidgetKit

@main
struct RingdayWidgetsBundle: WidgetBundle {
    var body: some Widget {
        CountdownWidget()
        UpcomingWidget()
        CountdownLiveActivityWidget()
    }
}
