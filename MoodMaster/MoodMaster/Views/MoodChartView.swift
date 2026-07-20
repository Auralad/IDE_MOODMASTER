//
//  MoodChartView.swift
//  MoodMaster
//
//  Created by Marius Sand / PBD2H24A on 20.07.26.
//

import SwiftUI
import Charts

private struct MonthlyMoodData: Identifiable {
    let id = UUID()
    let date: Date
    let averageScore: Double
}

struct MoodChartView: View {
    let entries: [MoodEntry] // Erwartet ein normales Array von Einträgen
    
    // 🧮 Gruppierung nach Monat
    private var monthlyTimelineData: [MonthlyMoodData] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: entries) { item -> DateComponents in
            guard let date = item.date else { return DateComponents() }
            return calendar.dateComponents([.year, .month], from: date)
        }
        
        var result: [MonthlyMoodData] = []
        for (components, entriesInMonth) in grouped {
            guard components.year != nil, components.month != nil, !entriesInMonth.isEmpty else { continue }
            guard let monthDate = calendar.date(from: components) else { continue }
            
            let totalScore = entriesInMonth.reduce(0.0) { $0 + Double($1.moodscore) }
            let average = totalScore / Double(entriesInMonth.count)
            
            result.append(MonthlyMoodData(date: monthDate, averageScore: average))
        }
        return result.sorted { $0.date < $1.date }
    }
    
    // 🧮 Gesamtdurchschnitt
    private var overallAverageScore: Double {
        guard !entries.isEmpty else { return 3.0 }
        let totalScore = entries.reduce(0.0) { $0 + Double($1.moodscore) }
        return totalScore / Double(entries.count)
    }
    
    // Zeitachse berechnen
    private var chartXScaleDomain: ClosedRange<Date> {
        let calendar = Calendar.current
        let now = Date()
        let sixMonthsAgo = calendar.date(byAdding: .month, value: -5, to: now) ?? now
        
        guard let firstDataDate = monthlyTimelineData.first?.date else {
            return sixMonthsAgo...now
        }
        let startDate = min(firstDataDate, sixMonthsAgo)
        return startDate...now
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Dein monatlicher Stimmungsverlauf")
                .font(.headline)
                .padding(.horizontal, 5)
            
            Chart {
                ForEach(monthlyTimelineData) { item in
                    LineMark(
                        x: .value("Monat", item.date, unit: .month),
                        y: .value("Stimmung", item.averageScore)
                    )
                    .interpolationMethod(.catmullRom)
                    .lineStyle(StrokeStyle(lineWidth: 3.5))
                    .foregroundStyle(Color.blue)
                    
                    PointMark(
                        x: .value("Monat", item.date, unit: .month),
                        y: .value("Stimmung", item.averageScore)
                    )
                    .symbolSize(60)
                    .foregroundStyle(Color.blue)
                }
                
                RuleMark(y: .value("Gesamtdurchschnitt", overallAverageScore))
                    .lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round, dash: [6, 4]))
                    .foregroundStyle(.gray.opacity(0.7))
                    .annotation(position: .top, alignment: .trailing) {
                        Text("Ø \(overallAverageScore, specifier: "%.1f")")
                            .font(.caption2)
                            .fontWeight(.bold)
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color(.systemBackground).opacity(0.8))
                            .cornerRadius(4)
                    }
            }
            .frame(height: 180)
            .chartXScale(domain: chartXScaleDomain)
            .chartYScale(domain: 1...5)
            .chartYAxis {
                AxisMarks(values: [1, 2, 3, 4, 5]) { value in
                    if let score = value.as(Int.self) {
                        AxisValueLabel(score.moodText)
                    }
                }
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .month)) { value in
                    AxisGridLine()
                    AxisValueLabel(format: .dateTime.month(.abbreviated))
                }
            }
            .animation(.spring(response: 0.5, dampingFraction: 0.7), value: monthlyTimelineData.count)
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(20)
        .padding(.horizontal, 20)
        .padding(.bottom, 10)
    }
}
