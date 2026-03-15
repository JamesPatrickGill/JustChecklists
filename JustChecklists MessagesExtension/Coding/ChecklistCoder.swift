import Foundation

enum ChecklistCoder {

    static func encode(_ checklist: Checklist) -> URL? {
        var components = URLComponents()
        components.scheme = "data"
        components.host = "checklist"
        var queryItems = [URLQueryItem(name: "title", value: checklist.title)]
        for item in checklist.items {
            let flag = item.isCompleted ? "1" : "0"
            let value = "\(item.id.uuidString)|\(flag)|\(item.text)"
            queryItems.append(URLQueryItem(name: "item", value: value))
        }
        components.queryItems = queryItems
        return components.url
    }

    static func decode(from url: URL) -> Checklist? {
        guard let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
              let queryItems = components.queryItems else { return nil }

        guard let title = queryItems.first(where: { $0.name == "title" })?.value else {
            return nil
        }

        let items: [ChecklistItem] = queryItems
            .filter { $0.name == "item" }
            .compactMap { queryItem in
                guard let value = queryItem.value else { return nil }
                let parts = value.split(separator: "|", maxSplits: 2)
                guard parts.count == 3,
                      let uuid = UUID(uuidString: String(parts[0])),
                      let flag = Int(parts[1]) else { return nil }
                return ChecklistItem(
                    id: uuid,
                    text: String(parts[2]),
                    isCompleted: flag == 1
                )
            }

        return Checklist(title: title, items: items)
    }
}
