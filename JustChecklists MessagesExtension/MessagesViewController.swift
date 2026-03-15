import UIKit
import SwiftUI
import Messages

class MessagesViewController: MSMessagesAppViewController {

    private var currentChecklist: Checklist?
    private var activeSession: MSSession?

    // MARK: - Conversation Handling

    override func willBecomeActive(with conversation: MSConversation) {
        super.willBecomeActive(with: conversation)
        if let selectedMessage = conversation.selectedMessage,
           let url = selectedMessage.url {
            currentChecklist = ChecklistCoder.decode(from: url)
            activeSession = selectedMessage.session
        }
        // Pre-load the view immediately so it's ready when expansion animates
        presentExpandedView()
        requestPresentationStyle(.expanded)
    }

    override func didResignActive(with conversation: MSConversation) {
        super.didResignActive(with: conversation)
    }

    override func didSelect(_ message: MSMessage, conversation: MSConversation) {
        guard let url = message.url else { return }
        currentChecklist = ChecklistCoder.decode(from: url)
        activeSession = message.session
        presentExpandedView()
        requestPresentationStyle(.expanded)
    }

    override func didStartSending(_ message: MSMessage, conversation: MSConversation) {
        currentChecklist = nil
        activeSession = nil
    }

    override func didCancelSending(_ message: MSMessage, conversation: MSConversation) {
        currentChecklist = nil
        activeSession = nil
    }

    // MARK: - View Presentation

    private func presentExpandedView() {
        removeAllChildren()

        let isNew = currentChecklist == nil
        let checklist = currentChecklist ?? Checklist(title: "", items: [])
        let expandedView = ExpandedView(checklist: checklist, isNew: isNew) { [weak self] updated in
            self?.sendChecklist(updated)
        }
        embedSwiftUIView(expandedView)
    }

    // MARK: - Message Composition

    private func sendChecklist(_ checklist: Checklist) {
        guard let conversation = activeConversation,
              let url = ChecklistCoder.encode(checklist) else { return }

        let session = activeSession ?? MSSession()
        let message = MSMessage(session: session)
        message.url = url

        let layout = MSMessageTemplateLayout()
        layout.caption = checklist.title

        let unchecked = checklist.items.filter { !$0.isCompleted }
        if unchecked.isEmpty {
            layout.subcaption = "All done!"
        } else {
            let preview = unchecked.prefix(3).map { "☐ \($0.text)" }.joined(separator: "\n")
            let remaining = unchecked.count - min(unchecked.count, 3)
            layout.subcaption = remaining > 0 ? "\(preview)\n+\(remaining) more" : preview
        }

        message.layout = layout
        message.summaryText = "\(checklist.title) checklist"

        conversation.insert(message) { [weak self] error in
            if error == nil {
                self?.dismiss()
            }
        }
    }

    // MARK: - Helpers

    private func embedSwiftUIView<V: View>(_ swiftUIView: V) {
        let hostingController = UIHostingController(rootView: swiftUIView)
        addChild(hostingController)
        hostingController.view.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(hostingController.view)
        NSLayoutConstraint.activate([
            hostingController.view.topAnchor.constraint(equalTo: view.topAnchor),
            hostingController.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            hostingController.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            hostingController.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
        ])
        hostingController.didMove(toParent: self)
    }

    private func removeAllChildren() {
        children.forEach {
            $0.willMove(toParent: nil)
            $0.view.removeFromSuperview()
            $0.removeFromParent()
        }
    }
}
