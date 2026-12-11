//
//  MenuItem.swift
//  CodeBuilder
//
//  Created by aaron perkel on 10/27/24.
//

import SwiftUI

struct MenuItem: Identifiable {
    enum Destination: Hashable {
        case account
        case general
    }

    let title: String
    let subtitle: String?
    let iconName: String
    let color: Color
    let destination: Destination

    var id: Destination { destination }
}
