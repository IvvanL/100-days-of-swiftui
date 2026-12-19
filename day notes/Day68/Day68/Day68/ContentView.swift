//
//  ContentView.swift
//  Day68
//
//  Created by Ivan Lara on 11/28/26.
//

import SwiftUI

struct LoadingView: View {
    var body: some View {
        Text("Loading..")
    }
}

struct SuccessView: View {
    var body: some View {
        Text("Success!")
    }
}

struct FailedView: View {
    var body: some View {
        Text("Failed!")
    }
}

struct ContentView: View {
    enum LoadingState {
        case loading, success, failed
    }
    
    @State private var loadingState = LoadingState.loading
    
    var body: some View {
        switch loadingState {
        case .loading:
            return LoadingView()
        case .success:
            return SuccessView()
        case .failed:
            return FailedView()
        }
    }
}

#Preview {
    ContentView()
}
