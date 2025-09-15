//
//  Data.swift
//  StepApp
//
//  Created by AhmadALshafei on 9/13/25.
//

import Foundation
import RealmSwift

class Item: Object {
    @objc dynamic var title: String = ""
    @objc dynamic var itemStatuse: Bool = false
    @objc dynamic var time: Date?
    
    let parentCategory = LinkingObjects(fromType: Category.self, property: "items")
    
    
}
