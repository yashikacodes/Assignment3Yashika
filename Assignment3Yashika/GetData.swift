//
//  GetData.swift
//  Assignment3Yashika
//
//  Created by Default User on 11/29/25.
//

import UIKit
import SwiftUI

public struct SavedLocationRemote: Codable, Hashable {
    
    public var name: String
    public var type: String
    public var latitude: Double
    public var longitude: Double
    
    public func hash(into hasher: inout Hasher) {
        hasher.combine(name)
        hasher.combine(type)
    }
}


public class GetData: ObservableObject {
    
    @Published var locations = [SavedLocationRemote]()
    
    init() { loadData() }
    
    func loadData(){
        let url = URL(string: "https://sainiyas.dev.fast.sheridanc.on.ca/assignment3ios/sqlToJson.php")!
        
        URLSession.shared.dataTask(with: url) { (data, response, error) in
            do {
                if let locData = data {
                    let decodedData = try JSONDecoder().decode([SavedLocationRemote].self, from: locData)
                    
                    DispatchQueue.main.async {
                        print(decodedData)
                        self.locations = decodedData
                    }
                } else {
                    print("No data returned")
                }
            } catch {
                print("Error decoding:", error)
            }
        }.resume()
    }
}
