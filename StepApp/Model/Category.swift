//
//  Category.swift
//  StepApp
//
//  Created by AhmadALshafei on 9/13/25.
//

import Foundation
import RealmSwift

class Category: Object {
    @objc dynamic var title: String = ""
    @objc dynamic var itemStatuse: Bool = false
    @objc dynamic var order: Int = 0
    
    
    let items = List<Item>()
    
}
