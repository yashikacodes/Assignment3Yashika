//
//  MyMapContentView.swift
//  Assignment3Yashika
//
//  Created by Default User on 11/4/25.


import SwiftUI
import MapKit
import CoreLocation

struct Location: Identifiable {
    let id = UUID()
    let name: String
    let coordinate: CLLocationCoordinate2D
}

struct RouteSteps: Identifiable {
    let id = UUID()
    let step: String
}

struct MyMapContentView: View {
    
    @ObservedObject var fetch: GetData
    
    @StateObject private var locationManager = LocationManager()
    
    @State private var position = MapCameraPosition.automatic
    
    @State var annotations: [Location] = []
    

    @State private var finalDestination = ""
    @State private var firstStop = ""
    @State private var secondStop = ""
    

    @State private var finalCoord: CLLocationCoordinate2D?
    
    @State private var firstCoord: CLLocationCoordinate2D?
    
    @State private var secondCoord: CLLocationCoordinate2D?

    @State private var routeSteps: [RouteSteps] = [RouteSteps(step: "Enter locations to see the steps")]
    
    @State private var routeResult: [CLLocationCoordinate2D] = []
    

    @State private var selectedRoute = 0
    
    let routeOptions = ["Start - Destination", "Start - Stop1", "Stop1 - Stop2"]
    
    
    var body: some View {
        
        ZStack {
            Color(.systemGreen)
                .opacity(0.3)
                .ignoresSafeArea()
            
            VStack(spacing: 10) {
                
                
                VStack {
                    
                    TextField("First Stop", text: $firstStop)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .foregroundStyle(.purple)
                    
                    TextField("Second Stop", text: $secondStop)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .foregroundStyle(.purple)
                    
                    TextField("Final Destination", text: $finalDestination)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .foregroundStyle(.purple)
                    
                    HStack{
                        Button("Go!") {
                            
                            
                            findAllLocations()
                            
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(Color.teal)
                        
                        Button("Save Locations") {
                            saveLocationsToMySQL()
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(Color.teal)
                    }
                }
                .padding()
                
                
                Map(position: $position) {
                    
                    UserAnnotation()
                    
                    MapPolyline(coordinates: routeResult)
                    
                        .stroke(.blue, lineWidth: 5)
                    
                    ForEach(annotations) { loc in
                        
                        Marker(loc.name, coordinate: loc.coordinate)
                        
                        Annotation(loc.name, coordinate: loc.coordinate) {
                            
                            ZStack {
                                
                                RoundedRectangle(cornerRadius: 5)
                                    .fill(Color.teal)
                                Image(systemName: "car")
                                    .padding(5)
                                
                                
                            }
                        }
                    }
                }
                .frame(width: 400, height: 300)
                .cornerRadius(12)
                .shadow(radius: 5)
                
                .onAppear {
                    
                    
                    if let coord = locationManager.userCoordinate {
                        position = .region(
                            
                            MKCoordinateRegion(
                                center: coord,
                                
                                span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
                                
                            )
                        )
                        annotations = [Location(name: "You are here", coordinate: coord)]
                    }
                }
                .onReceive(locationManager.$userCoordinate.compactMap { $0 }) { coord in
                    position = .region(
                        MKCoordinateRegion(
                            
                            center: coord,
                            
                            span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
                            
                            
                        )
                    )
                    if annotations.isEmpty {
                        
                        annotations.append(Location(name: "You are here", coordinate: coord))
                        
                        
                    } else {
                        
                        annotations[0] = Location(name: "You are here", coordinate: coord)
                        
                        
                    }
                }
                
                Picker("Select Route", selection: $selectedRoute) {
                    ForEach(0..<routeOptions.count, id: \.self) { i in
                        Text(routeOptions[i])
                            .foregroundStyle(.orange)
                        
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding()
                .onChange(of: selectedRoute) { _ in
                    updateRouteSteps()
                    
                }
                
                
                List(routeSteps) { r in
                    
                    Text(r.step)
                        .foregroundStyle(.orange)
                    
                    
                }
            }
        }
    }
    
    func saveLocationsToMySQL() {
        func save(name: String, coord: CLLocationCoordinate2D, type: String) {
            
            let urlString = "https://sainiyas.dev.fast.sheridanc.on.ca/assignment3ios/saveLocation.php?name=\(name)&type=\(type)&latitude=\(coord.latitude)&longitude=\(coord.longitude)"
            
            if let url = URL(string: urlString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed)!) {
                    URLSession.shared.dataTask(with: url) { data, response, error in
                        if let error = error {
                            print("Error saving location:", error)
                        } else {
                            print("Saved location:", name)
                            
                            DispatchQueue.main.async{
                                fetch.loadData()
                            }
                        }
                    }.resume()
                }
            }
        
        if let first = firstCoord {
            save(name: firstStop, coord: first, type: "Stop1")
        }
        if let second = secondCoord {
            save(name: secondStop, coord: second, type: "Stop2")
        }
        if let final = finalCoord {
            save(name: finalDestination, coord: final, type: "Destination")
        }
    }

    func findAllLocations() {
        if !firstStop.isEmpty {
            
            findNewLocation(for: firstStop, type: "first")
            
        }
        if !secondStop.isEmpty {
            findNewLocation(for: secondStop, type: "second")
            
        }
        if !finalDestination.isEmpty {
            
            
            findNewLocation(for: finalDestination, type: "final")
            
        }
    }
    
    
    func findNewLocation(for locName: String, type: String) {
        let geocoder = CLGeocoder()
        
        geocoder.geocodeAddressString(locName) { placemarks, error in
            if let error = error {
                
                print("Error: \(error.localizedDescription)")
                return
            }
            
            if let placemark = placemarks?.first, let coord = placemark.location?.coordinate {
                
                switch type {
                case "first":
                    firstCoord = coord
                    
                    annotations.append(Location(name: placemark.name ?? "First Stop", coordinate: coord))
                case "second":
                    secondCoord = coord
                    
                    annotations.append(Location(name: placemark.name ?? "Second Stop", coordinate: coord))
                    
                case "final":
                    finalCoord = coord
                    annotations.append(Location(name: placemark.name ?? "Destination", coordinate: coord))
                    
                default: break
                    
                }
                updateRouteSteps()
            }
        }
    }
    
    func updateRouteSteps() {
        
        
        routeSteps = []
        routeResult = []
        
        if selectedRoute == 0 {
            if let user = locationManager.userCoordinate,
                let first = firstCoord,
                let second = secondCoord,
                let final = finalCoord {
                calculateRoute(from: user, to: first)
                
                calculateRoute(from: first, to: second)
                calculateRoute(from: second, to: final)
                
            }
        } else if selectedRoute == 1 {
            
            if let user = locationManager.userCoordinate, let first = firstCoord {
                calculateRoute(from: user, to: first)
            }
        } else if selectedRoute == 2 {
            
            if let first = firstCoord, let second = secondCoord {
                
                calculateRoute(from: first, to: second)
            }
        }
    }
    
    func calculateRoute(from start: CLLocationCoordinate2D, to end: CLLocationCoordinate2D) {
        let request = MKDirections.Request()
        
        request.source = MKMapItem(placemark: MKPlacemark(coordinate: start))
        
        
        request.destination = MKMapItem(placemark: MKPlacemark(coordinate: end))
        
        
        request.transportType = .automobile
        
        request.requestsAlternateRoutes = false

        let directions = MKDirections(request: request)
        directions.calculate { response, error in
            if let routes = response?.routes, let route = routes.first {
                routeResult.append(contentsOf: [start, end])

        
                for step in route.steps {
                    if !step.instructions.isEmpty {
                        routeSteps.append(RouteSteps(step: step.instructions))
                    }
                }


                let middleLat = (start.latitude + end.latitude) / 2
                let middleLon = (start.longitude + end.longitude) / 2
                position = .region(
                    MKCoordinateRegion(
                        
                        center: CLLocationCoordinate2D(latitude: middleLat, longitude: middleLon),
                        
                        span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
                    )
                )
            }
        }
    }
}



final class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    
    private let manager = CLLocationManager()
    
    @Published var userCoordinate: CLLocationCoordinate2D?
    
    override init() {
        
        super.init()
        manager.delegate = self
        
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.requestWhenInUseAuthorization()
        
        manager.startUpdatingLocation()
    }
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        
        switch manager.authorizationStatus {
            
        case .authorizedWhenInUse, .authorizedAlways:
            manager.startUpdatingLocation()
            
        default:
            break
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        if let loc = locations.last {
            
            DispatchQueue.main.async {
                
                self.userCoordinate = loc.coordinate
            }
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        
        print("Location manager error: \(error)")
    }
}
