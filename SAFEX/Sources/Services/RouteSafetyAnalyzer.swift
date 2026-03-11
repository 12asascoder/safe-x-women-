// SAFEX Route Safety Analyzer
// Evaluates MKRoute segments to provide a composite safety score based on simulated global risk data

import Foundation
import MapKit
import CoreLocation

struct RouteSafetyScore {
    let overallScore: Int // 0-100
    let highRiskSegments: [MKRoute.Step]
    let estimatedTravelTimeAdaptive: TimeInterval
}

class RouteSafetyAnalyzer {
    
    /// Analyzes a route and assigns a composite safety score
    func analyzeRouteSafety(route: MKRoute) -> RouteSafetyScore {
        var riskDeductions = 0
        var dangerousSteps: [MKRoute.Step] = []
        
        // Break route into segments and evaluate risk
        for step in route.steps {
            // In a real backend implementation, we would pass `step.polyline` coordinates
            // to our predictive risk engine to query local crime/lighting data.
            // For the iOS client architecture, we simulate evaluating the step heuristics.
            
            let segmentRisk = evaluateSegmentHeuristics(step: step)
            
            if segmentRisk > 15 {
                dangerousSteps.append(step)
                riskDeductions += segmentRisk
            }
        }
        
        // Base score is 100, reduced by cumulative risk
        let finalScore = max(10, 100 - riskDeductions)
        
        // Apply adaptive ETA adjustment (e.g. slowing down through high-risk zones)
        let adaptiveETA = route.expectedTravelTime * (1.0 + (Double(riskDeductions) * 0.005))
        
        return RouteSafetyScore(
            overallScore: finalScore,
            highRiskSegments: dangerousSteps,
            estimatedTravelTimeAdaptive: adaptiveETA
        )
    }
    
    private func evaluateSegmentHeuristics(step: MKRoute.Step) -> Int {
        var risk = 0
        
        // Example mock heuristics:
        let description = step.instructions.lowercased()
        
        // Alleys/walkways at night are inherently higher risk
        if description.contains("alley") || description.contains("walkway") {
            risk += 20
        }
        
        // Long stretches without turns might be isolated
        if step.distance > 2000 {
            risk += 5
        }
        
        return risk
    }
}
