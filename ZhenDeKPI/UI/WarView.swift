import SwiftUI

/// 征战面板：天下舆图、敌国势力、出征结算、募兵犒赏。
struct WarView: View {
    @ObservedObject var game: GameState
    @State private var selectedEnemyId = "beidi"
    @State private var troops: Double = 30
    @State private var supply: Double = 8

    var body: some View {
        ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    PanelHeader(
                        sealText: "兵",
                        title: "兵部 · 征战",
                        subtitle: "天下舆图 · 出征 · 犒赏",
                        onClose: { game.closePanel() }
                    )

                    mapCard

                    sectionLabel("四方势力")
                    ForEach(game.enemies) { enemy in
                        enemyCard(enemy)
                    }

                    if let report = game.lastBattle {
                        battleReportCard(report)
                    }

                    campaignCard

                    HStack(spacing: 8) {
                        PanelActionButton(title: "招兵募勇", cost: "银 8 · 兵力+10", tint: Palette.jade) {
                            game.recruitTroops()
                        }
                        PanelActionButton(title: "犒赏三军", cost: "银 6 · 兵力+5", tint: Palette.gold) {
                            game.rewardTroops()
                        }
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 16)
            }
            .background(panelBackground)
            .onAppear {
                if let first = game.enemies.first(where: { !$0.defeated })?.id {
                    selectedEnemyId = first
                }
            }
        }

    // MARK: - 底材

    private var panelBackground: some View {
        bundleImage("ui_paper")
            .resizable()
            .scaledToFill()
            .ignoresSafeArea()
    }

    private var cardBG: some View {
        RoundedRectangle(cornerRadius: 14, style: .continuous)
            .fill(Palette.paperLight.opacity(0.92))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(Palette.ink.opacity(0.14), lineWidth: 1)
            )
    }

    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(Fonts.sans(11, weight: .bold))
            .foregroundColor(Palette.inkSoft)
            .tracking(3)
    }

    // MARK: - 舆图

    private var enemySummary: String {
        var parts: [String] = []
        for enemy in game.enemies {
            let state = enemy.defeated ? "已灭" : String(enemy.states) + "州"
            parts.append(enemy.name + " " + state)
        }
        return parts.joined(separator: " · ")
    }

    private var mapCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            GeometryReader { geo in
                ZStack {
                    bundleImage("map_campaign")
                        .resizable()
                        .scaledToFit()
                    ForEach(WorldMapData.campaignDots) { dot in
                        CampaignDotView(dot: dot, game: game)
                            .position(x: dot.x * geo.size.width, y: dot.y * geo.size.height)
                    }
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }
            .aspectRatio(4 / 3, contentMode: .fit)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(Palette.ink.opacity(0.3), lineWidth: 2)
            )

            Text("我朝 \(game.ownedStates) 州 · \(enemySummary)")
                .font(Fonts.sans(11, weight: .semibold))
                .foregroundColor(Palette.inkSoft)
        }
    }

    // MARK: - 势力卡

    private func enemyCard(_ enemy: EnemyPower) -> some View {
        let selected = enemy.id == selectedEnemyId
        return Button {
            selectedEnemyId = enemy.id
        } label: {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text(enemy.name)
                            .font(Fonts.song(15))
                            .foregroundColor(Palette.ink)
                        if enemy.defeated {
                            Text("已灭国")
                                .font(Fonts.sans(9, weight: .bold))
                                .foregroundColor(Palette.paperLight)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Capsule().fill(Palette.jade))
                        } else {
                            Text(enemy.statesTitle)
                                .font(Fonts.sans(9, weight: .bold))
                                .foregroundColor(Palette.paperLight)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Capsule().fill(Palette.ink.opacity(0.7)))
                        }
                    }
                    Text(enemy.style)
                        .font(Fonts.sans(11, weight: .medium))
                        .foregroundColor(Palette.inkSoft)
                    HStack(spacing: 6) {
                        Text("军力")
                            .font(Fonts.sans(10, weight: .semibold))
                            .foregroundColor(Palette.inkSoft)
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule().fill(Palette.ink.opacity(0.12))
                                Capsule()
                                    .fill(Color(red: 0.42, green: 0.50, blue: 0.64))
                                    .frame(width: max(4, geo.size.width * CGFloat(min(max(enemy.strength, 0), 100)) / 100.0))
                            }
                        }
                        .frame(height: 6)
                        Text("\(enemy.strength)")
                            .font(Fonts.rounded(11))
                            .monospacedDigit()
                            .foregroundColor(Palette.ink)
                    }
                }
                Spacer(minLength: 0)
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 18))
                    .foregroundColor(selected ? Palette.crimson : Palette.inkSoft.opacity(0.5))
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(selected ? Palette.paperLight : Palette.cardButton.opacity(0.7))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(
                                selected ? Palette.crimson.opacity(0.7) : Palette.ink.opacity(0.15),
                                lineWidth: selected ? 2 : 1
                            )
                    )
            )
        }
        .buttonStyle(.plain)
        .disabled(enemy.defeated)
        .opacity(enemy.defeated ? 0.75 : 1.0)
    }

    // MARK: - 出征

    private var selectedEnemy: EnemyPower? {
        game.enemies.first { $0.id == selectedEnemyId && !$0.defeated }
    }

    private var campaignCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("出征")
                    .font(Fonts.song(16))
                    .foregroundColor(Palette.ink)
                Spacer()
                Text("耗 1 日 · 精力 15")
                    .font(Fonts.sans(10, weight: .medium))
                    .foregroundColor(Palette.inkSoft)
            }

            if let enemy = selectedEnemy {
                HStack(spacing: 8) {
                    Text("兵力")
                        .font(Fonts.sans(11, weight: .semibold))
                        .foregroundColor(Palette.ink)
                        .frame(width: 34, alignment: .leading)
                    Slider(
                        value: $troops,
                        in: 10...Double(max(10, min(50, game.stats.troops))),
                        step: 5
                    )
                    Text("\(Int(troops)) 营")
                        .font(Fonts.rounded(12))
                        .monospacedDigit()
                        .foregroundColor(Palette.ink)
                        .frame(width: 44, alignment: .trailing)
                }
                HStack(spacing: 8) {
                    Text("粮草")
                        .font(Fonts.sans(11, weight: .semibold))
                        .foregroundColor(Palette.ink)
                        .frame(width: 34, alignment: .leading)
                    Slider(
                        value: $supply,
                        in: 5...Double(max(5, min(20, game.stats.treasury))),
                        step: 1
                    )
                    Text("\(Int(supply)) 万石")
                        .font(Fonts.rounded(12))
                        .monospacedDigit()
                        .foregroundColor(Palette.ink)
                        .frame(width: 56, alignment: .trailing)
                }
                Button {
                    game.launchCampaign(
                        enemyId: enemy.id,
                        troopsCommitted: Int(troops),
                        supply: Int(supply)
                    )
                } label: {
                    Text("征讨\(enemy.name)")
                        .font(Fonts.song(17))
                        .foregroundColor(Palette.paperLight)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(Palette.crimson)
                        )
                }
                .buttonStyle(.plain)
            } else {
                Text("四方敌国皆已宾服，天下一统！")
                    .font(Fonts.body(14))
                    .foregroundColor(Palette.inkSoft)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 8)
            }
        }
        .padding(12)
        .background(cardBG)
    }

    // MARK: - 战报

    private func battleReportCard(_ report: BattleReport) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                SealTag(text: report.win ? "捷" : "败", size: 26)
                Text("\(report.enemyName)战报")
                    .font(Fonts.song(15))
                    .foregroundColor(Palette.ink)
            }
            ForEach(report.lines, id: \.self) { line in
                Text(line)
                    .font(Fonts.body(14))
                    .foregroundColor(Palette.ink)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Palette.paperLight.opacity(0.95))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(
                            report.win ? Palette.gold.opacity(0.6) : Palette.crimson.opacity(0.4),
                            lineWidth: 1.5
                        )
                )
        )
    }
}

/// 舆图州点：颜色随占领状态变化
struct CampaignDotView: View {
    let dot: CampaignDotSpec
    let game: GameState

    private var isOwned: Bool {
        dot.power == "mine" || (game.conqueredCounts[dot.power] ?? 0) > dot.order
    }

    private var color: Color {
        if isOwned { return Palette.crimson }
        switch dot.power {
        case "beidi": return Color(red: 0.42, green: 0.50, blue: 0.64)
        case "nanzhao": return Palette.jade
        case "haikou": return Color(red: 0.30, green: 0.40, blue: 0.62)
        default: return Palette.ink
        }
    }

    var body: some View {
        ZStack {
            Circle()
                .fill(color)
                .frame(width: 13, height: 13)
            Circle()
                .strokeBorder(Palette.paper, lineWidth: 2)
                .frame(width: 13, height: 13)
        }
        .shadow(color: Color.black.opacity(0.35), radius: 2, x: 0, y: 1)
    }
}
