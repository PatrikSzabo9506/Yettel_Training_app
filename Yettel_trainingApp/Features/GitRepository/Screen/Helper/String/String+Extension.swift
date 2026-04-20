//
//  File.swift
//  Yettel_trainingApp
//
//  Created by Szabó Patrik on 2026. 04. 19..
//

import Foundation

extension String {
    func formattedDate(input: String = "yyyy-MM-dd'T'HH:mm:ssZ", output: String = "yyyy.MM.dd HH:mm") -> String {
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = input

        let outputFormatter = DateFormatter()
        outputFormatter.dateFormat = output

        guard let date = inputFormatter.date(from: self) else { return self }
        return outputFormatter.string(from: date)
    }
}
