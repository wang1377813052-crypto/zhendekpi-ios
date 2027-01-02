import SpriteKit
import UIKit

// MARK: - 角色精灵（四方向行走动画 + 脚下影子）

final class CharacterSprite: SKSpriteNode {
    enum Facing: String, CaseIterable {
        case down, up, left, right
    }

    private var frames: [String: [SKTexture]] = [:]
    private var facing: Facing = .down
    private var frameIndex: Int = 0
    private var walkClock: CGFloat = 0
    private var isWalking: Bool = false

    init(key: String) {
        var table: [String: [SKTexture]] = [:]
        for dir in Facing.allCases {
            var arr: [SKTexture] = []
            for i in 0..<4 {
                let t = SKTexture(imageNamed: "\(key)_\(dir.rawValue)_\(i)")
                t.filteringMode = .nearest
                arr.append(t)
            }
            table[dir.rawValue] = arr
        }
        let firstTexture = table[Facing.down.rawValue]?[0]
        super.init(texture: firstTexture, color: .clear, size: CGSize(width: 32, height: 32))
        frames = table
        anchorPoint = CGPoint(x: 0.5, y: 0)

        let shadow = SKSpriteNode(texture: GameScene.nearestTexture("shadow"))
        shadow.size = CGSize(width: 22, height: 10)
        shadow.position = CGPoint(x: 0, y: 2)
        shadow.zPosition = -1
        addChild(shadow)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func setFacing(_ newFacing: Facing) {
        guard newFacing != facing else { return }
        facing = newFacing
        texture = frames[facing.rawValue]?[isWalking ? frameIndex : 0]
    }

    func updateWalking(dt: CGFloat, moving: Bool) {
        if moving {
            if !isWalking {
                isWalking = true
                frameIndex = 0
                walkClock = 0
                texture = frames[facing.rawValue]?[frameIndex]
            }
            walkClock += dt
            let step: CGFloat = 0.11
            while walkClock >= step {
                walkClock -= step
                frameIndex = (frameIndex + 1) % 4
                texture = frames[facing.rawValue]?[frameIndex]
            }
        } else if isWalking {
            isWalking = false
            frameIndex = 0
            walkClock = 0
            texture = frames[facing.rawValue]?[0]
        }
    }

    func resetPose() {
        facing = .down
        isWalking = false
        frameIndex = 0
        walkClock = 0
        texture = frames[facing.rawValue]?[0]
    }
}

// MARK: - 大臣节点（角色 + 头顶「奏」字气泡）

final class NPCNode: SKNode {
    let npcId: String
    private let bubble: SKNode

    init(npcId: String, bubbleText: String = "奏") {
        self.npcId = npcId

        let shape = SKShapeNode(rectOf: CGSize(width: 25, height: 21), cornerRadius: 7)
        shape.fillColor = UIColor(red: 0.99, green: 0.96, blue: 0.89, alpha: 0.97)
        shape.strokeColor = UIColor(red: 0.81, green: 0.63, blue: 0.30, alpha: 1)
        shape.lineWidth = 1.6

        let label = SKLabelNode(fontNamed: "MaShanZheng-Regular")
        label.text = bubbleText
        label.fontSize = 14
        label.fontColor = UIColor(red: 0.62, green: 0.14, blue: 0.11, alpha: 1)
        label.verticalAlignmentMode = .center
        label.horizontalAlignmentMode = .center
        shape.addChild(label)

        let holder = SKNode()
        holder.position = CGPoint(x: 0, y: 40)
        holder.zPosition = 60
        holder.addChild(shape)
        holder.run(SKAction.repeatForever(SKAction.sequence([
            SKAction.moveBy(x: 0, y: 1.2, duration: 0.55),
            SKAction.moveBy(x: 0, y: -1.2, duration: 0.55)
        ])))
        bubble = holder

        super.init()

        let sprite = CharacterSprite(key: npcId)
        addChild(sprite)
        addChild(holder)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func setBubbleVisible(_ visible: Bool) {
        bubble.isHidden = !visible
    }
}

// MARK: - 皇城场景

final class GameScene: SKScene {
    weak var game: GameState?

    private let worldNode = SKNode()
    private let cameraNode = SKCameraNode()
    private var player: CharacterSprite?
    private var npcNodes: [String: NPCNode] = [:]
    private var pixelScale: CGFloat = 2.4
    private var inputEnabled = false
    private var lastUpdateTime: TimeInterval = 0

    private let playerSpeed: CGFloat = 104
    private let triggerRadius: CGFloat = 30

    static func nearestTexture(_ name: String) -> SKTexture {
        let t = SKTexture(imageNamed: name)
        t.filteringMode = .nearest
        return t
    }

    init(game: GameState) {
        self.game = game
        super.init(size: CGSize(width: 390, height: 844))
        self.anchorPoint = .zero
        self.scaleMode = .resizeFill
        self.backgroundColor = UIColor(red: 0.33, green: 0.48, blue: 0.34, alpha: 1)
        buildWorld()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - 搭建世界

    private func buildWorld() {
        worldNode.removeAllChildren()
        worldNode.removeFromParent()
        npcNodes.removeAll()

        // 俯视角深度排序：越靠南（y 越小）越靠近镜头，zPosition = -y
        let ground = SKSpriteNode(texture: GameScene.nearestTexture(WorldMapData.groundTexture))
        ground.anchorPoint = CGPoint(x: 0, y: 0)
        ground.position = .zero
        ground.zPosition = -5000
        worldNode.addChild(ground)

        for obj in WorldMapData.objects {
            let node = SKSpriteNode(texture: GameScene.nearestTexture(obj.texture))
            node.anchorPoint = CGPoint(x: 0.5, y: 0)
            node.position = CGPoint(x: obj.centerX, y: obj.bottomY)
            node.zPosition = -obj.bottomY
            worldNode.addChild(node)
        }

        for spawn in WorldMapData.npcSpawns {
            let npc = NPCNode(npcId: spawn.id, bubbleText: spawn.bubble)
            npc.position = CGPoint(x: spawn.x, y: spawn.y)
            npc.zPosition = -spawn.y
            worldNode.addChild(npc)
            npcNodes[spawn.id] = npc
        }

        let hero = CharacterSprite(key: "player")
        hero.position = WorldMapData.playerStart
        hero.zPosition = -WorldMapData.playerStart.y
        worldNode.addChild(hero)
        player = hero

        addChild(worldNode)
        addChild(cameraNode)
        camera = cameraNode
        cameraNode.position = hero.position
        updateCameraScale()
    }

    // MARK: - 场景生命周期

    override func didMove(to view: SKView) {
        super.didMove(to: view)
        updateCameraScale()
        centerCamera()
    }

    override func didChangeSize(_ oldSize: CGSize) {
        super.didChangeSize(oldSize)
        guard size.width > 0, size.height > 0 else { return }
        updateCameraScale()
        centerCamera()
    }

    private func updateCameraScale() {
        guard size.width > 0, size.height > 0 else { return }
        // 32px 国风像素：iPhone 上约显示 8 格宽，人物约占屏高 1/16，描金匾额与人物都看得清
        let s = max(1.6, min(size.width / 250.0, size.height / 380.0))
        pixelScale = s
        cameraNode.setScale(1.0 / s)
    }

    private func centerCamera() {
        guard let hero = player else {
            cameraNode.position = CGPoint(x: WorldMapData.width * 0.5, y: WorldMapData.height * 0.5)
            return
        }
        cameraNode.position = clampedCameraPosition(for: hero.position)
    }

    private func clampedCameraPosition(for target: CGPoint) -> CGPoint {
        let halfW = size.width * 0.5 / pixelScale
        let halfH = size.height * 0.5 / pixelScale
        let x: CGFloat
        if WorldMapData.width - halfW * 2 <= 0 {
            x = WorldMapData.width * 0.5
        } else {
            x = min(max(target.x, halfW), WorldMapData.width - halfW)
        }
        let y: CGFloat
        if WorldMapData.height - halfH * 2 <= 0 {
            y = WorldMapData.height * 0.5
        } else {
            y = min(max(target.y, halfH), WorldMapData.height - halfH)
        }
        return CGPoint(x: x, y: y)
    }

    // MARK: - 对外控制

    func setInputEnabled(_ enabled: Bool) {
        inputEnabled = enabled
    }

    func prepareForNewGame() {
        inputEnabled = false
        if let hero = player {
            hero.position = WorldMapData.playerStart
            hero.resetPose()
            hero.zPosition = -hero.position.y
        }
        centerCamera()
        setAllBubbles(visible: true)
        lastUpdateTime = 0
    }

    func setBubble(npcId: String, visible: Bool) {
        npcNodes[npcId]?.setBubbleVisible(visible)
    }

    func setAllBubbles(visible: Bool) {
        for (_, node) in npcNodes {
            node.setBubbleVisible(visible)
        }
    }

    // MARK: - 每帧更新

    override func update(_ currentTime: TimeInterval) {
        let dt: CGFloat
        if lastUpdateTime > 0 {
            dt = CGFloat(min(max(currentTime - lastUpdateTime, 0), 1.0 / 20.0))
        } else {
            dt = 0
        }
        lastUpdateTime = currentTime

        guard let hero = player else { return }

        var moving = false
        if inputEnabled, let vector = game?.input.moveVector {
            let len = sqrt(vector.dx * vector.dx + vector.dy * vector.dy)
            if len > 0.14 {
                let nx = vector.dx / max(len, 1.0)
                let ny = vector.dy / max(len, 1.0)
                moveHero(hero, dx: nx * playerSpeed * dt, dy: ny * playerSpeed * dt)
                if abs(nx) > abs(ny) {
                    hero.setFacing(nx > 0 ? .right : .left)
                } else {
                    hero.setFacing(ny > 0 ? .up : .down)
                }
                moving = true
            }
        }
        hero.updateWalking(dt: dt, moving: moving)
        hero.zPosition = -hero.position.y
        cameraNode.position = clampedCameraPosition(for: hero.position)

        if dt > 0 {
            var nearestId: String?
            var bestDist = triggerRadius
            for (id, node) in npcNodes {
                let dx = node.position.x - hero.position.x
                let dy = node.position.y - hero.position.y
                let dist = sqrt(dx * dx + dy * dy)
                if dist < bestDist {
                    bestDist = dist
                    nearestId = id
                }
            }
            if let game = self.game {
                let moved: CGFloat = moving ? playerSpeed * dt : 0
                game.updateTravelProgress(moved, x: hero.position.x, y: hero.position.y)
                game.updateLocation(x: hero.position.x, y: hero.position.y)
                game.updateNearbyNPC(nearestId)
            }
        }
    }

    // MARK: - 移动与碰撞

    private func moveHero(_ hero: CharacterSprite, dx: CGFloat, dy: CGFloat) {
        var p = hero.position
        let halfW: CGFloat = 8.0
        let halfH: CGFloat = 5.5
        if dx != 0 {
            let candidateX = min(max(p.x + dx, WorldMapData.walkableMin.x), WorldMapData.walkableMax.x)
            if !isBlocked(x: candidateX, y: p.y, halfW: halfW, halfH: halfH) {
                p.x = candidateX
            }
        }
        if dy != 0 {
            let candidateY = min(max(p.y + dy, WorldMapData.walkableMin.y), WorldMapData.walkableMax.y)
            if !isBlocked(x: p.x, y: candidateY, halfW: halfW, halfH: halfH) {
                p.y = candidateY
            }
        }
        hero.position = p
    }

    private func isBlocked(x: CGFloat, y: CGFloat, halfW: CGFloat, halfH: CGFloat) -> Bool {
        let foot = CGRect(x: x - halfW, y: y - halfH, width: halfW * 2, height: halfH * 2)
        for rect in WorldMapData.blockers where rect.intersects(foot) {
            return true
        }
        for (_, npc) in npcNodes {
            let npcFoot = CGRect(x: npc.position.x - 11, y: npc.position.y - 5.5, width: 22, height: 11)
            if npcFoot.intersects(foot) {
                return true
            }
        }
        return false
    }
}
