import SwiftUI

/// 征战面板：血月战场插画底 + 天下舆图、敌国势力、出征结算、募兵犒赏。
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
        IllustrationBg(name: "bg_war", dim: 0.42)
    }

    private var cardBG: some View {
        RoundedRectangle(cornerRadius: 14, style: .continuous)
            .fill(Palette.paperLight.opacity(0.95))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(Palette.gold.opacity(0.8), lineWidth: 1.5)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .strokeBorder(Palette.ink.opacity(0.10), lineWidth: 1)
                    .padding(4)
            )
            .shadow(color: Color.black.opacity(0.28), radius: 8, x: 0, y: 4)
    }

    private func sectionLabel(_ text: String) -> some View {
        SectionTitle(text: text, light: true)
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
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(Palette.gold, lineWidth: 2.5)
            )
            .shadow(color: Color.black.opacity(0.35), radius: 8, x: 0, y: 4)

            Text("我朝 \(game.ownedStates) 州 · \(enemySummary)")
                .font(Fonts.sans(12))
                .foregroundColor(Palette.paperLight)
                .shadow(color: Color.black.opacity(0.7), radius: 2, x: 0, y: 1)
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
                            .font(Fonts.title(19))
                            .foregroundColor(Palette.ink)
                        if enemy.defeated {
                            Text("已灭国")
                                .font(Fonts.sans(10))
                                .foregroundColor(Palette.paperLight)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Capsule().fill(Palette.jadeDark))
                        } else {
                            Text(enemy.statesTitle)
                                .font(Fonts.sans(10))
                                .foregroundColor(Palette.paperLight)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Capsule().fill(Palette.navy.opacity(0.9)))
                        }
                    }
                    Text(enemy.style)
                        .font(Fonts.sans(12))
                        .foregroundColor(Palette.inkSoft)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    HStack(spacing: 6) {
                        Text("军力")
                            .font(Fonts.sans(11))
                            .foregroundColor(Palette.inkSoft)
                        InkBar(value: enemy.strength, tint: Color(red: 0.34, green: 0.42, blue: 0.62), height: 7)
                        Text("\(enemy.strength)")
                            .font(Fonts.rounded(15))
                            .monospacedDigit()
                            .foregroundColor(Palette.ink)
                    }
                }
                Spacer(minLength: 0)
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20))
                    .foregroundColor(selected ? Palette.crimson : Palette.inkSoft.opacity(0.5))
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(selected ? Palette.paperLight.opacity(0.97) : Palette.paperDark.opacity(0.88))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(
                                selected ? Palette.crimson.opacity(0.75) : Palette.gold.opacity(0.7),
                                lineWidth: selected ? 2 : 1.2
                            )
                    )
                    .shadow(color: Color.black.opacity(0.25), radius: 6, x: 0, y: 3)
            )
        }
        .buttonStyle(.plain)
        .disabled(enemy.defeated)
        .opacity(enemy.defeated ? 0.78 : 1.0)
    }

    // MARK: - 出征

    private var selectedEnemy: EnemyPower? {
        game.enemies.first { $0.id == selectedEnemyId && !$0.defeated }
    }

    private var campaignCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("御驾出征")
                    .font(Fonts.title(21))
                    .foregroundColor(Palette.crimsonDark)
                Spacer()
                Text("耗 1 日 · 精力 15")
                    .font(Fonts.sans(11))
                    .foregroundColor(Palette.inkSoft)
            }

            if let enemy = selectedEnemy {
                HStack(spacing: 8) {
                    Text("兵力")
                        .font(Fonts.sans(12))
                        .foregroundColor(Palette.ink)
                        .frame(width: 36, alignment: .leading)
                    Slider(
                        value: $troops,
                        in: 10...Double(max(10, min(50, game.stats.troops))),
                        step: 5
                    )
                    .tint(Palette.crimson)
                    Text("\(Int(troops)) 营")
                        .font(Fonts.rounded(15))
                        .monospacedDigit()
                        .foregroundColor(Palette.ink)
                        .frame(width: 46, alignment: .trailing)
                }
                HStack(spacing: 8) {
                    Text("粮草")
                        .font(Fonts.sans(12))
                        .foregroundColor(Palette.ink)
                        .frame(width: 36, alignment: .leading)
                    Slider(
                        value: $supply,
                        in: 5...Double(max(5, min(20, game.stats.treasury))),
                        step: 1
                    )
                    .tint(Palette.gold)
                    Text("\(Int(supply)) 万石")
                        .font(Fonts.rounded(15))
                        .monospacedDigit()
                        .foregroundColor(Palette.ink)
                        .frame(width: 58, alignment: .trailing)
                }
                Button {
                    game.launchCampaign(
                        enemyId: enemy.id,
                        troopsCommitted: Int(troops),
                        supply: Int(supply)
                    )
                } label: {
                    Text("征讨\(enemy.name)")
                }
                .buttonStyle(CrimsonButtonStyle())
            } else {
                Text("四方敌国皆已宾服，天下一统！")
                    .font(Fonts.body(15))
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
                SealTag(text: report.win ? "捷" : "败", size: 28)
                Text("\(report.enemyName)战报")
                    .font(Fonts.title(20))
                    .foregroundColor(Palette.ink)
            }
            ForEach(report.lines, id: \.self) { line in
                Text(line)
                    .font(Fonts.body(15))
                    .foregroundColor(Palette.ink)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Palette.paperLight.opacity(0.96))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(
                            report.win ? Palette.gold : Palette.crimson.opacity(0.7),
                            lineWidth: 2
                        )
                )
                .shadow(color: Color.black.opacity(0.28), radius: 8, x: 0, y: 4)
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
                .frame(width: 14, height: 14)
            Circle()
                .strokeBorder(Palette.goldBright, lineWidth: 2)
                .frame(width: 14, height: 14)
        }
        .shadow(color: Color.black.opacity(0.4), radius: 2, x: 0, y: 1)
    }
}
