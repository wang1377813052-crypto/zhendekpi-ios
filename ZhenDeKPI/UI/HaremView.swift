import SwiftUI

/// 后宫面板：妃子互动、侍寝、子嗣培养。
struct HaremView: View {
    @ObservedObject var game: GameState

    var body: some View {
        ZStack {
            panelBackground
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    PanelHeader(
                        sealText: "宫",
                        title: "后宫 · 椒房殿",
                        subtitle: "圣眷 · 子嗣 · 掌事姑姑的账本",
                        onClose: { game.closePanel() }
                    )

                    staminaCard

                    sectionLabel("妃嫔")
                    ForEach(game.harem) { consort in
                        consortCard(consort)
                    }

                    sectionLabel("皇嗣")
                    if game.children.isEmpty {
                        emptyChildrenCard
                    } else {
                        ForEach(game.children) { child in
                            childCard(child)
                        }
                    }
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 16)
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

    // MARK: - 精力

    private var staminaCard: some View {
        HStack(spacing: 10) {
            Text("圣体")
                .font(Fonts.sans(11, weight: .bold))
                .foregroundColor(Palette.ink)
            Text(game.ailment.title)
                .font(Fonts.sans(11, weight: .bold))
                .foregroundColor(Palette.paperLight)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Capsule().fill(game.ailment == .healthy ? Palette.jade : Palette.crimson))
            Spacer(minLength: 0)
            Text("精力")
                .font(Fonts.sans(11, weight: .semibold))
                .foregroundColor(Palette.inkSoft)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Palette.ink.opacity(0.12))
                    Capsule()
                        .fill(game.stamina >= 30 ? Palette.gold : Palette.crimson)
                        .frame(width: max(6, geo.size.width * CGFloat(game.stamina) / 100.0))
                }
            }
            .frame(width: 110, height: 8)
            Text("\(game.stamina)/100")
                .font(Fonts.rounded(11))
                .monospacedDigit()
                .foregroundColor(Palette.ink)
        }
        .padding(12)
        .background(cardBG)
    }

    // MARK: - 妃子

    private func favorTint(_ favor: Int) -> Color {
        favor >= 60 ? Palette.crimson : Palette.inkSoft
    }

    private func consortCard(_ c: Consort) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                bundleImage(c.faceName)
                    .interpolation(.none)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 44, height: 44)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .strokeBorder(Palette.crimson.opacity(0.6), lineWidth: 1.5)
                    )

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text("\(c.title) · \(c.name)")
                            .font(Fonts.song(15))
                            .foregroundColor(Palette.ink)
                        Text(c.favorTitle)
                            .font(Fonts.sans(9, weight: .bold))
                            .foregroundColor(Palette.paperLight)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Capsule().fill(favorTint(c.favor)))
                    }
                    HStack(spacing: 6) {
                        Text("圣眷")
                            .font(Fonts.sans(10, weight: .semibold))
                            .foregroundColor(Palette.inkSoft)
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule().fill(Palette.ink.opacity(0.12))
                                Capsule().fill(Palette.crimson)
                                    .frame(width: max(4, geo.size.width * CGFloat(c.favor) / 100.0))
                            }
                        }
                        .frame(height: 6)
                        Text("\(c.favor)")
                            .font(Fonts.rounded(11))
                            .monospacedDigit()
                            .foregroundColor(Palette.ink)
                    }
                }
                Spacer(minLength: 0)
                if let months = c.pregnantMonths {
                    Text("有喜 · 余\(months)月")
                        .font(Fonts.sans(10, weight: .bold))
                        .foregroundColor(Palette.paperLight)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(Palette.jade))
                }
            }

            HStack(spacing: 8) {
                PanelActionButton(title: "聊天", cost: "精力 4", tint: Palette.jade) {
                    game.chatWithConsort(c.id)
                }
                PanelActionButton(title: "赏赐", cost: "银 4", tint: Palette.gold) {
                    game.giftConsort(c.id)
                }
                PanelActionButton(title: c.pregnantMonths == nil ? "侍寝" : "安置", cost: "精力 12", tint: Palette.crimson) {
                    game.summonConsort(c.id)
                }
            }
        }
        .padding(12)
        .background(cardBG)
    }

    // MARK: - 子嗣

    private var emptyChildrenCard: some View {
        HStack(spacing: 8) {
            SealTag(text: "嗣", size: 22)
            Text("后宫尚无皇嗣。多去椒房殿走动走动，自然瓜瓞绵绵。")
                .font(Fonts.body(13))
                .foregroundColor(Palette.inkSoft)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(12)
        .background(cardBG)
    }

    private func childCard(_ child: PrinceChild) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Text(child.gender == .prince ? "皇" : "公")
                    .font(Fonts.song(13))
                    .foregroundColor(Palette.paperLight)
                    .frame(width: 26, height: 26)
                    .background(
                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                            .fill(child.gender == .prince ? Palette.crimson : Palette.jade)
                    )
                VStack(alignment: .leading, spacing: 1) {
                    Text("\(child.name) · \(child.gender.rawValue)")
                        .font(Fonts.song(14))
                        .foregroundColor(Palette.ink)
                    Text("\(child.ageText) · 天资 \(child.talent)")
                        .font(Fonts.sans(10, weight: .medium))
                        .foregroundColor(Palette.inkSoft)
                }
                Spacer(minLength: 0)
                if child.trainedThisMonth {
                    Text("本月已教导")
                        .font(Fonts.sans(9, weight: .bold))
                        .foregroundColor(Palette.inkSoft)
                }
            }

            attributeRow("学识", child.learning)
            attributeRow("武艺", child.valor)
            attributeRow("仁德", child.virtue)

            HStack(spacing: 8) {
                PanelActionButton(title: "开蒙", cost: "精力 5", tint: Palette.jade) {
                    game.trainChild(child.id, aspect: .learning)
                }
                PanelActionButton(title: "习武", cost: "精力 5", tint: Palette.gold) {
                    game.trainChild(child.id, aspect: .valor)
                }
                PanelActionButton(title: "育德", cost: "精力 5", tint: Palette.crimson) {
                    game.trainChild(child.id, aspect: .virtue)
                }
            }
        }
        .padding(12)
        .background(cardBG)
    }

    private func attributeRow(_ name: String, _ value: Int) -> some View {
        HStack(spacing: 8) {
            Text(name)
                .font(Fonts.sans(10, weight: .semibold))
                .foregroundColor(Palette.inkSoft)
                .frame(width: 26, alignment: .leading)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Palette.ink.opacity(0.12))
                    Capsule().fill(Palette.gold)
                        .frame(width: max(4, geo.size.width * CGFloat(min(max(value, 0), 100)) / 100.0))
                }
            }
            .frame(height: 5)
            Text("\(value)")
                .font(Fonts.rounded(10))
                .monospacedDigit()
                .foregroundColor(Palette.ink)
                .frame(width: 24, alignment: .trailing)
        }
    }
}
