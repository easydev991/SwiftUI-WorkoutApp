import SWDesignSystem
import SWModels
import SWUtils

@MainActor
extension ItemListScreen.Mode {
    /// Открывает mailto «Написать нам»: тема и тело письма зависят от режима списка (город/страна)
    func sendFeedback() {
        let (subject, body) = switch self {
        case .city: (LocationFeedback.city.subject, LocationFeedback.city.body)
        case .country: (LocationFeedback.country.subject, LocationFeedback.country.body)
        }
        FeedbackSender.sendFeedback(
            subject: subject,
            messageBody: body,
            recipients: Constants.feedbackRecipient
        )
    }
}
