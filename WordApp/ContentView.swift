//
//  ContentView.swift
//  WordApp
//
//  Created by Agent_SwiftDeveloper_UI on 2024-01-15.
//  主内容视图
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack(spacing: 20) {
            Text("MBA 考研英语背单词 App")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("Hello, World!")
                .font(.title)
                .foregroundColor(.secondary)
                .padding()
            
            Text("项目基础架构已创建")
                .font(.body)
                .foregroundColor(.blue)
        }
        .frame(width: 400, height: 300)
        .padding()
    }
}

#Preview {
    ContentView()
}

