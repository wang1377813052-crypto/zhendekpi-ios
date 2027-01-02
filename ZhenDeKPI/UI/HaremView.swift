import SwiftUI

/// 后宫面板：桃花溪畔插画底 + 妃子互动、侍寝、子嗣培养。
struct HaremView: View {
    @ObservedObject var game: GameState

    var body: some View {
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
        .background(panelBackground)
    }

    // MARK: - 底材

    private var panelBackground: some View {
        IllustrationBg(name: "bg_harem", dim: 0.36)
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

    // MARK: - 精力

    private var staminaCard: some View {
        HStack(spacing: 10) {
            Text("圣体")
                .font(Fonts.song(14))
                .foregroundColor(Palette.ink)
            Text(game.ailment.title)
                .font(Fonts.sans(11))
                .foregroundColor(Palette.paperLight)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Capsule().fill(game.ailment == .healthy ? Palette.jadeDark : Palette.crimsonDark))
            Spacer(minLength: 0)
            Text("精力")
                .font(Fonts.sans(11))
                .foregroundColor(Palette.inkSoft)
            InkBar(value: game.stamina, tint: game.stamina >= 30 ? Palette.gold : Palette.crimson, height: 8)
                .frame(width: 100)
            Text("\(game.stamina)/100")
                .font(Fonts.rounded(15))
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
                FaceFrame(name: c.faceName, size: 48)

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text("\(c.title) · \(c.name)")
                            .font(Fonts.title(19))
                            .foregroundColor(Palette.ink)
                        Text(c.favorTitle)
                            .font(Fonts.sans(10))
                            .foregroundColor(Palette.paperLight)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Capsule().fill(favorTint(c.favor)))
                    }
                    HStack(spacing: 6) {
                        Text("圣眷")
                            .font(Fonts.sans(11))
                            .foregroundColor(Palette.inkSoft)
                        InkBar(value: c.favor, tint: Palette.crimson, height: 6)
                        Text("\(c.favor)")
                            .font(Fonts.rounded(15))
                            .monospacedDigit()
                            .foregroundColor(Palette.ink)
                    }
                }
                Spacer(minLength: 0)
                if let months = c.pregnantMonths {
                    Text("有喜 · 余\(months)月")
                        .font(Fonts.sans(11))
                        .foregroundColor(Palette.paperLight)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(Palette.jadeDark))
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
            SealTag(text: "嗣", size: 24)
            Text("后宫尚无皇嗣。多去椒房殿走动走动，自然瓜瓞绵绵。")
                .font(Fonts.body(14))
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
                    .font(Fonts.title(17))
                    .foregroundColor(Palette.paperLight)
                    .frame(width: 28, height: 28)
                    .background(
                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                            .fill(child.gender == .prince ? Palette.crimson : Palette.jade)
                    )
                VStack(alignment: .leading, spacing: 1) {
                    Text("\(child.name) · \(child.gender.rawValue)")
                        .font(Fonts.song(15))
                        .foregroundColor(Palette.ink)
                    Text("\(child.ageText) · 天资 \(child.talent)")
                        .font(Fonts.sans(11))
                        .foregroundColor(Palette.inkSoft)
                }
                Spacer(minLength: 0)
                if child.trainedThisMonth {
                    Text("本月已教导")
                        .font(Fonts.sans(10))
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
                .font(Fonts.sans(11))
                .foregroundColor(Palette.inkSoft)
                .frame(width: 28, alignment: .leading)
            InkBar(value: value, tint: Palette.gold, height: 6)
            Text("\(value)")
                .font(Fonts.rounded(14))
                .monospacedDigit()
                .foregroundColor(Palette.ink)
                .frame(width: 26, alignment: .trailing)
        }
    }
}
