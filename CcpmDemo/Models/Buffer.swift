//
//  Buffer.swift
//  CcpmDemo
//
//  CCPM 缓冲区模型
//

import Foundation

/// 缓冲区类型
enum BufferType: String, Codable {
    case project = "项目缓冲区"      // Project Buffer
    case feeding = "接驳缓冲区"      // Feeding Buffer
    case resource = "资源缓冲区"     // Resource Buffer
}

/// 缓冲区状态（基于消耗百分比）
enum BufferStatus: String {
    case green = "安全"      // 0-33%
    case yellow = "警告"     // 34-66%
    case red = "危险"        // 67-100%

    static func from(consumptionPercentage: Double) -> BufferStatus {
        switch consumptionPercentage {
        case 0..<34:
            return .green
        case 34..<67:
            return .yellow
        default:
            return .red
        }
    }
}

/// CCPM 缓冲区模型
struct Buffer: Identifiable, Codable {
    let id: UUID
    var type: BufferType
    var name: String

    /// 缓冲区大小（天）- 通常是关键链长度的50%
    var size: Double

    /// 已消耗的缓冲区（天）
    var consumed: Double

    /// 关联的任务ID（用于接驳缓冲区）
    var relatedTaskIds: [UUID]

    /// 创建日期
    var createdDate: Date

    init(
        id: UUID = UUID(),
        type: BufferType,
        name: String,
        size: Double,
        consumed: Double = 0,
        relatedTaskIds: [UUID] = [],
        createdDate: Date = Date()
    ) {
        self.id = id
        self.type = type
        self.name = name
        self.size = size
        self.consumed = consumed
        self.relatedTaskIds = relatedTaskIds
        self.createdDate = createdDate
    }
}

// MARK: - 缓冲区扩展方法
extension Buffer {
    /// 缓冲区消耗百分比
    var consumptionPercentage: Double {
        guard size > 0 else { return 0 }
        return (consumed / size) * 100
    }

    /// 剩余缓冲区
    var remaining: Double {
        max(0, size - consumed)
    }

    /// 缓冲区状态
    var status: BufferStatus {
        BufferStatus.from(consumptionPercentage: consumptionPercentage)
    }

    /// 缓冲区是否告警
    var isWarning: Bool {
        status == .yellow || status == .red
    }
}
