//
//  SavedLocationsView.swift
//  Assignment3Yashika
//
//  Created by Default User on 11/22/25.
//

import SwiftUI
import MapKit

struct SavedLocationsView: View {
    
    @ObservedObject var fetch : GetData
    
    @State private var selectedType = "Stop1"
    let types = ["Stop1", "Stop2", "Destination"]
    @State private var position = MapCameraPosition.automatic
    
    var filteredLocations: [SavedLocationRemote] {
        fetch.locations.filter { $0.type == selectedType }
    }
    
    var body: some View {
        
        ZStack {
            Color(.systemGreen)
                .opacity(0.3)
                .ignoresSafeArea()
            
            VStack {
                Map(position: $position) {
                    ForEach(filteredLocations, id: \.self)
                    { loc in
                        
                        Marker(loc.name ?? "", coordinate: CLLocationCoordinate2D(latitude: loc.latitude, longitude: loc.longitude))
                        
                    }
                    
                }
                
                .frame(width: 400, height: 300)
                .cornerRadius(12)
                .shadow(radius: 5)
                
                Picker("Select Type", selection: $selectedType) {
                    
                    ForEach(types, id: \.self)
                    { type in
                        
                        Text(type)
                            .font(.headline)
                            .foregroundStyle(.primary)
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
                
                .padding()
                
                List(filteredLocations, id: \.self) { loc in
                    
                    Button(loc.name ?? "") {
                        
                        position = .region(
                            MKCoordinateRegion(
                                center: CLLocationCoordinate2D(latitude: loc.latitude, longitude: loc.longitude),
                                span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02)
                            )
                        )
                    }
                    .foregroundStyle(.orange)
                }
            }
        }
    }
}
