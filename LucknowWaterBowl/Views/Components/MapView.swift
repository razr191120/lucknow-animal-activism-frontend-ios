import SwiftUI
import MapKit

struct LocationMapView: View {
    let coordinate: CLLocationCoordinate2D
    var annotations: [MapPoint] = []
    var height: CGFloat = 200

    var body: some View {
        Map(coordinateRegion: .constant(region), annotationItems: allAnnotations) { item in
            MapAnnotation(coordinate: item.coordinate) {
                Image(systemName: "drop.fill")
                    .foregroundColor(Color.theme.primary)
                    .font(.title3)
                    .background(
                        Circle()
                            .fill(Color.white)
                            .frame(width: 28, height: 28)
                            .shadow(color: .black.opacity(0.15), radius: 3)
                    )
            }
        }
        .frame(height: height)
        .cornerRadius(12)
    }

    private var region: MKCoordinateRegion {
        MKCoordinateRegion(
            center: coordinate,
            span: MKCoordinateSpan(latitudeDelta: 0.01, longitudeDelta: 0.01)
        )
    }

    private var allAnnotations: [MapPoint] {
        if annotations.isEmpty {
            return [MapPoint(id: 0, coordinate: coordinate)]
        }
        return annotations
    }
}

struct MultiLocationMapView: View {
    let coordinates: [CLLocationCoordinate2D]
    var height: CGFloat = 300

    var body: some View {
        Map(coordinateRegion: .constant(region), annotationItems: annotations) { item in
            MapAnnotation(coordinate: item.coordinate) {
                ZStack {
                    Circle()
                        .fill(Color.theme.primary)
                        .frame(width: 26, height: 26)
                        .shadow(radius: 2)

                    Text("\(item.id + 1)")
                        .font(.caption2.bold())
                        .foregroundColor(.white)
                }
            }
        }
        .frame(height: height)
        .cornerRadius(12)
    }

    private var annotations: [IndexedAnnotation] {
        coordinates.enumerated().map { index, coord in
            IndexedAnnotation(id: index, coordinate: coord)
        }
    }

    private var region: MKCoordinateRegion {
        guard !coordinates.isEmpty else {
            return MKCoordinateRegion(
                center: LocationService.lucknowCenter,
                span: MKCoordinateSpan(latitudeDelta: 0.1, longitudeDelta: 0.1)
            )
        }

        let lats = coordinates.map(\.latitude)
        let lngs = coordinates.map(\.longitude)

        return MKCoordinateRegion(
            center: CLLocationCoordinate2D(
                latitude: (lats.min()! + lats.max()!) / 2,
                longitude: (lngs.min()! + lngs.max()!) / 2
            ),
            span: MKCoordinateSpan(
                latitudeDelta: max((lats.max()! - lats.min()!) * 1.5, 0.02),
                longitudeDelta: max((lngs.max()! - lngs.min()!) * 1.5, 0.02)
            )
        )
    }
}

struct IndexedAnnotation: Identifiable {
    let id: Int
    let coordinate: CLLocationCoordinate2D
}
