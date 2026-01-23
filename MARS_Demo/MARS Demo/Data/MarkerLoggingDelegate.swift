//
//  MarkerLoggingDelegate.swift
//  MARS Demo
//
//  Created by Danil Lugli on 1/8/26.
//

import Foundation
import ARKit
import SceneKit

final class MarkerLoggingDelegate: NSObject, ARSCNViewDelegate {

    func renderer(_ renderer: SCNSceneRenderer, didAdd node: SCNNode, for anchor: ARAnchor) {
        if let imageAnchor = anchor as? ARImageAnchor {
            print("Marker detected: \(imageAnchor.referenceImage.name ?? "unknown")")
        }
    }

    func renderer(_ renderer: SCNSceneRenderer, didUpdate node: SCNNode, for anchor: ARAnchor) {
        if let imageAnchor = anchor as? ARImageAnchor {
            print("Marker updated: \(imageAnchor.referenceImage.name ?? "unknown")")
        }
    }

    func renderer(_ renderer: SCNSceneRenderer, didRemove node: SCNNode, for anchor: ARAnchor) {
        if let imageAnchor = anchor as? ARImageAnchor {
            print("Marker removed: \(imageAnchor.referenceImage.name ?? "unknown")")
        }
    }
}
