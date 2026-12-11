import Foundation

enum MockData {
    struct Snapshot {
        let courses: [Course]
        let continueLearning: ContinueLearning
        let nextClass: UpcomingClass
        let activities: [RecentActivity]
        let classFlows: [ClassFlowSnapshot]
        let profile: UserProfile
    }

    static func snapshot(now: Date = .now) -> Snapshot {
        let twoHoursAgo = now.addingTimeInterval(-2 * 3_600)
        let fiveHoursAgo = now.addingTimeInterval(-5 * 3_600)
        let oneDayAgo = now.addingTimeInterval(-26 * 3_600)
        let twoDaysAgo = now.addingTimeInterval(-2 * 86_400)
        let threeDaysAgo = now.addingTimeInterval(-3 * 86_400)
        let fourDaysAgo = now.addingTimeInterval(-4 * 86_400)
        let fiveDaysAgo = now.addingTimeInterval(-5 * 86_400)
        let sixDaysAgo = now.addingTimeInterval(-6 * 86_400)
        let eightDaysAgo = now.addingTimeInterval(-8 * 86_400)
        let nineDaysAgo = now.addingTimeInterval(-9 * 86_400)

        let chemistryID = "course-chemistry"
        let mathID = "course-math"
        let physicsID = "course-physics"
        let englishID = "course-english"

        let chemistryResources = [
            CourseResource(
                id: "chem-orbital",
                title: "第 8 章 · 分子轨道理论",
                kind: .notebook,
                updatedAt: twoHoursAgo,
                pageCount: 8,
                courseID: chemistryID
            ),
            CourseResource(
                id: "chem-slides",
                title: "无机化学 B 课件 P45–P60",
                kind: .document,
                updatedAt: fiveHoursAgo,
                pageCount: 60,
                courseID: chemistryID
            ),
            CourseResource(
                id: "chem-ligand",
                title: "配位化学手写推导",
                kind: .notebook,
                updatedAt: oneDayAgo,
                pageCount: 12,
                courseID: chemistryID
            ),
            CourseResource(
                id: "chem-report",
                title: "实验报告模板",
                kind: .document,
                updatedAt: twoDaysAgo,
                pageCount: 6,
                courseID: chemistryID
            ),
            CourseResource(
                id: "chem-lattice",
                title: "晶格能白板推演",
                kind: .whiteboard,
                updatedAt: threeDaysAgo,
                pageCount: 3,
                courseID: chemistryID
            ),
            CourseResource(
                id: "chem-review",
                title: "期末复习清单",
                kind: .notebook,
                updatedAt: fourDaysAgo,
                pageCount: 4,
                courseID: chemistryID
            )
        ]

        let mathResources = [
            CourseResource(
                id: "math-limits",
                title: "极限与连续 · 错题本",
                kind: .notebook,
                updatedAt: threeDaysAgo,
                pageCount: 14,
                courseID: mathID
            ),
            CourseResource(
                id: "math-multivariable",
                title: "第七章 多元函数",
                kind: .document,
                updatedAt: fiveHoursAgo,
                pageCount: 42,
                courseID: mathID
            ),
            CourseResource(
                id: "math-taylor",
                title: "泰勒展开白板",
                kind: .whiteboard,
                updatedAt: twoDaysAgo,
                pageCount: 2,
                courseID: mathID
            ),
            CourseResource(
                id: "math-midterm",
                title: "期中模拟卷",
                kind: .document,
                updatedAt: sixDaysAgo,
                pageCount: 8,
                courseID: mathID
            )
        ]

        let physicsResources = [
            CourseResource(
                id: "physics-rotation",
                title: "刚体转动 · 课堂笔记",
                kind: .notebook,
                updatedAt: oneDayAgo,
                pageCount: 9,
                courseID: physicsID
            ),
            CourseResource(
                id: "physics-electromagnetism",
                title: "电磁学讲义",
                kind: .document,
                updatedAt: threeDaysAgo,
                pageCount: 38,
                courseID: physicsID
            ),
            CourseResource(
                id: "physics-interference",
                title: "光的干涉白板",
                kind: .whiteboard,
                updatedAt: fiveDaysAgo,
                pageCount: 4,
                courseID: physicsID
            ),
            CourseResource(
                id: "physics-lab",
                title: "实验数据记录",
                kind: .document,
                updatedAt: eightDaysAgo,
                pageCount: 5,
                courseID: physicsID
            )
        ]

        let englishResources = [
            CourseResource(
                id: "english-writing",
                title: "Academic Writing 笔记",
                kind: .notebook,
                updatedAt: twoDaysAgo,
                pageCount: 11,
                courseID: englishID
            ),
            CourseResource(
                id: "english-reading",
                title: "Reading Pack 03",
                kind: .document,
                updatedAt: fourDaysAgo,
                pageCount: 24,
                courseID: englishID
            ),
            CourseResource(
                id: "english-essay",
                title: "Essay Structure 白板",
                kind: .whiteboard,
                updatedAt: sixDaysAgo,
                pageCount: 3,
                courseID: englishID
            ),
            CourseResource(
                id: "english-citation",
                title: "参考文献格式",
                kind: .document,
                updatedAt: nineDaysAgo,
                pageCount: 7,
                courseID: englishID
            )
        ]

        let chemistry = Course(
            id: chemistryID,
            name: "无机化学 B",
            teacher: "陈明远 教授",
            symbol: "atom",
            colorHex: "#3E7CB1",
            noteCount: 3,
            fileCount: 12,
            resources: chemistryResources
        )

        let math = Course(
            id: mathID,
            name: "高等数学 A",
            teacher: "李若彤 老师",
            symbol: "function",
            colorHex: "#B06A3B",
            noteCount: 2,
            fileCount: 8,
            resources: mathResources
        )

        let physics = Course(
            id: physicsID,
            name: "大学物理",
            teacher: "王启航 老师",
            symbol: "gyroscope",
            colorHex: "#557A63",
            noteCount: 2,
            fileCount: 9,
            resources: physicsResources
        )

        let english = Course(
            id: englishID,
            name: "学术英语",
            teacher: "周以宁 老师",
            symbol: "text.book.closed",
            colorHex: "#9B6076",
            noteCount: 2,
            fileCount: 6,
            resources: englishResources
        )

        let nextClass = UpcomingClass(
            id: "class-chemistry-next",
            courseName: chemistry.name,
            teacher: "陈明远",
            room: "理科楼 302",
            startDate: now.addingTimeInterval(2 * 3_600 + 18 * 60 + 10),
            symbol: chemistry.symbol,
            colorHex: chemistry.colorHex
        )

        let continueLearning = ContinueLearning(
            course: chemistry,
            resource: chemistryResources[0],
            lastStudiedAt: twoHoursAgo,
            pdfPage: 52,
            notePage: 8
        )

        let activities = [
            RecentActivity(
                id: "activity-orbital",
                title: "第 8 章 · 分子轨道理论",
                courseName: chemistry.name,
                kind: .note,
                date: twoHoursAgo
            ),
            RecentActivity(
                id: "activity-multivariable",
                title: "第七章 多元函数",
                courseName: math.name,
                kind: .document,
                date: fiveHoursAgo
            ),
            RecentActivity(
                id: "activity-rotation",
                title: "刚体转动 · 课堂回放",
                courseName: physics.name,
                kind: .classFlow,
                date: oneDayAgo
            ),
            RecentActivity(
                id: "activity-writing",
                title: "Academic Writing 论证结构",
                courseName: english.name,
                kind: .note,
                date: twoDaysAgo
            ),
            RecentActivity(
                id: "activity-lattice",
                title: "配位场分裂能",
                courseName: chemistry.name,
                kind: .whiteboard,
                date: threeDaysAgo
            )
        ]

        let classFlows = [
            ClassFlowSnapshot(
                id: "flow-ligand",
                courseName: chemistry.name,
                title: "配位化学 · 课堂推演",
                date: twoDaysAgo,
                durationMinutes: 46,
                symbol: chemistry.symbol,
                colorHex: chemistry.colorHex
            ),
            ClassFlowSnapshot(
                id: "flow-rotation",
                courseName: physics.name,
                title: "刚体转动 · 角动量守恒",
                date: fourDaysAgo,
                durationMinutes: 52,
                symbol: physics.symbol,
                colorHex: physics.colorHex
            ),
            ClassFlowSnapshot(
                id: "flow-taylor",
                courseName: math.name,
                title: "泰勒展开 · 例题精讲",
                date: sixDaysAgo,
                durationMinutes: 38,
                symbol: math.symbol,
                colorHex: math.colorHex
            ),
            ClassFlowSnapshot(
                id: "flow-writing",
                courseName: english.name,
                title: "Academic Writing · 论证结构",
                date: eightDaysAgo,
                durationMinutes: 44,
                symbol: english.symbol,
                colorHex: english.colorHex
            )
        ]

        let profile = UserProfile(
            name: "周予安",
            email: "yuan.zhou@example.com",
            plan: "个人版"
        )

        return Snapshot(
            courses: [chemistry, math, physics, english],
            continueLearning: continueLearning,
            nextClass: nextClass,
            activities: activities,
            classFlows: classFlows,
            profile: profile
        )
    }
}
