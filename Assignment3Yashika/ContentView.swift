//
//  ContentView.swift
//  Assignment3Yashika
//
//  Created by Default User on 11/22/25.
//

import SwiftUI
import CoreData

struct ContentView: View {
    @ObservedObject var fetch: GetData
    
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGreen)
                    .opacity(0.4) 
                    .ignoresSafeArea()
                
                VStack(spacing: 20) {
                    
                    Image("maps-logo-assign3")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 300, height: 300)
                        .clipShape(Circle())
                        .shadow(radius: 5)
                    
                    Text("Maps App")
                        .font(.title)
                        .bold()
                    
                    NavigationLink("Open Map") {
                        MyMapContentView(fetch:fetch)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Color.teal)
                    
                    NavigationLink("View Saved Locations") {
                        SavedLocationsView(fetch:fetch)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(Color.teal)
                }
                .padding()
            }
        }
    }
    
}
